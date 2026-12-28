-- Run with: lune run tests/rules
local process = require("@lune/process")
local RoundRules = require("../src/shared/RoundRules")
local TimeFormat = require("../src/shared/TimeFormat")
local RoundMachine = require("../src/server/Logic/RoundMachine")
local WeaponRules = require("../src/server/Logic/WeaponRules")
local ScanRules = require("../src/server/Logic/ScanRules")
local ProximityRules = require("../src/server/Logic/ProximityRules")
local ProfileRules = require("../src/server/Logic/ProfileRules")
local SpectatorRules = require("../src/server/Logic/SpectatorRules")
local RoomRules = require("../src/shared/RoomRules")
local MapLayout = require("../src/shared/MapLayout")
local Config = require("../src/shared/Config")
local RateLimiter = require("../src/server/Logic/RateLimiter")

local passed, failed = 0, 0
local function test(name, body)
	local ok, err = pcall(body)
	if ok then
		passed += 1
	else
		failed += 1
		print("FAIL " .. name .. ": " .. tostring(err))
	end
end
local function eq(actual, expected, label)
	if actual ~= expected then
		error(`{label or "value"}: expected {expected}, got {actual}`, 2)
	end
end

local function world(seekerIndex)
	local w = { time = 100, ready = {}, log = {}, awards = {}, prepareOk = true, releaseOk = true, ids = 0 }
	w.machine = RoundMachine.new({
		config = Config,
		rules = RoundRules,
		now = function()
			return w.time
		end,
		pick = function(n)
			eq(n, math.min(#w.ready, 5), "pick range")
			return seekerIndex or 1
		end,
		newId = function()
			w.ids += 1
			return "guid-" .. w.ids
		end,
		readyIds = function()
			return table.clone(w.ready)
		end,
		hooks = {
			prepare = function()
				table.insert(w.log, "prepare")
				return w.prepareOk
			end,
			huntStarted = function()
				table.insert(w.log, "hunt")
				return w.releaseOk
			end,
			participantOut = function(id, status)
				table.insert(w.log, `out:{id}:{status}`)
			end,
			roundEnded = function()
				table.insert(w.log, "ended")
			end,
			award = function(roundId, awards)
				table.insert(w.awards, { roundId = roundId, list = awards })
			end,
			cleanup = function()
				table.insert(w.log, "cleanup")
			end,
			changed = function() end,
		},
	})
	function w.advance(seconds)
		w.time += seconds
		w.machine:step()
	end
	function w.toHide(n)
		w.ready = {}
		for id = 1, n or 5 do
			w.ready[id] = id
		end
		w.machine:step()
		w.advance(Config.IntermissionSeconds)
	end
	function w.toHunt(n)
		w.toHide(n)
		w.advance(Config.HideSeconds)
	end
	function w.count(entry)
		local c = 0
		for _, e in w.log do
			if e == entry then
				c += 1
			end
		end
		return c
	end
	function w.winners()
		local ids = {}
		for _, batch in w.awards do
			for _, award in batch.list do
				table.insert(ids, award.userId)
			end
		end
		table.sort(ids)
		return table.concat(ids, ",")
	end
	function w.tag(target)
		return w.machine:tag(w.machine.roundId, w.machine.seekerId, target)
	end
	return w
end

test("one or two players never start", function()
	for n = 1, 2 do
		local w = world()
		for i = 1, n do
			w.ready[i] = i
		end
		for _ = 1, 50 do
			w.advance(10)
		end
		eq(w.machine.phase, "WaitingForPlayers")
	end
end)
test("third player starts the intermission, dropping to two cancels it", function()
	local w = world()
	w.ready = { 1, 2, 3 }
	w.machine:step()
	eq(w.machine.phase, "Intermission")
	w.ready = { 1, 2 }
	w.advance(20)
	eq(w.machine.phase, "WaitingForPlayers")
	eq(w.count("prepare"), 0)
end)
test("three, four and five players: one seeker, everyone else hides, for every pick", function()
	for size = 3, 5 do
		for index = 1, size do
			local w = world(index)
			for id = 1, size do
				w.ready[id] = id
			end
			w.machine:step()
			w.advance(15)
			eq(w.machine.phase, "HidePhase")
			eq(#w.machine.roster, size)
			eq(w.machine.seekerId, index)
			eq(#w.machine:activeHiders(), size - 1)
			eq(w.machine:hiderTotal(), size - 1)
		end
	end
end)
test("players who join during the intermission are in the round", function()
	local w = world()
	w.ready = { 1, 2, 3 }
	w.machine:step()
	w.advance(5)
	w.ready = { 1, 2, 3, 4, 5 }
	w.advance(10)
	eq(w.machine.phase, "HidePhase")
	eq(#w.machine.roster, 5)
end)
test("someone leaving a full intermission does not cancel it", function()
	local w = world()
	w.ready = { 1, 2, 3, 4, 5 }
	w.machine:step()
	w.advance(5)
	w.ready = { 1, 3, 4, 5 }
	w.advance(10)
	eq(w.machine.phase, "HidePhase")
	eq(#w.machine.roster, 4)
	eq(w.machine.participants[2], nil)
end)
test("two tags win a three-player round", function()
	local w = world()
	w.ready = { 1, 2, 3 }
	w.machine:step()
	w.advance(15)
	w.advance(20)
	eq(w.machine:tag(w.machine.roundId, 1, 2), true)
	eq(w.machine.phase, "HuntPhase")
	eq(w.machine:tag(w.machine.roundId, 1, 3), true)
	eq(w.machine.summary.outcome, "SeekerWins")
	eq(w.machine.summary.tags, 2)
end)
test("a sixth ready player is not in the roster", function()
	local w = world()
	w.ready = { 1, 2, 3, 4, 5, 6 }
	w.machine:step()
	w.advance(15)
	eq(#w.machine.roster, 5)
	eq(w.machine.participants[6], nil)
end)
test("hide phase lasts 20s and rejects tags", function()
	local w = world()
	w.toHide()
	eq(w.machine:tag(w.machine.roundId, 1, 2), false)
	w.advance(19.9)
	eq(w.machine.phase, "HidePhase")
	w.advance(0.1)
	eq(w.machine.phase, "HuntPhase")
	eq(w.count("hunt"), 1)
end)
test("balance numbers match the V2 specification", function()
	for key, value in
		{
			MinPlayers = 3,
			MaxPlayers = 5,
			IntermissionSeconds = 15,
			HideSeconds = 20,
			HuntSeconds = 180,
			ResultsSeconds = 8,
			ScanCooldownSeconds = 20,
			ScanRevealSeconds = 3,
			ProximityRadius = 20,
			ScytheUnlockWins = 3,
			SweepCooldownSeconds = 40,
		}
	do
		eq((Config :: any)[key], value, key)
	end
end)
test("map variant follows the locked roster size", function()
	eq(RoundRules.variantFor(3), "Compact")
	eq(RoundRules.variantFor(4), "Medium")
	eq(RoundRules.variantFor(5), "LargerMedium")
end)
test("the hunt is 180 seconds", function()
	local w = world()
	w.toHunt()
	eq(w.machine.deadline - w.time, 180)
end)
test("four tags win once for the Hunter only", function()
	local w = world()
	w.toHunt()
	local id = w.machine.roundId
	eq(w.tag(2), true)
	eq(w.tag(2), false, "duplicate")
	eq(w.machine:tag(id, 3, 4), false, "hider as hunter")
	eq(w.machine:tag(id, 1, 1), false, "self")
	eq(w.machine:tag("old", 1, 3), false, "stale round")
	eq(w.tag(99), false, "outsider")
	w.tag(3)
	w.tag(4)
	w.tag(5)
	eq(w.machine.summary.outcome, "SeekerWins")
	eq(w.machine.summary.tags, 4)
	eq(w.winners(), "1")
	eq(w.awards[1].roundId, id)
	eq(w.count("ended"), 1)
	w.machine:step()
	eq(#w.awards, 1, "awarded once")
end)
test("a sweep tags several at once and awards after the whole batch", function()
	local w = world()
	w.toHunt()
	local tagged = w.machine:tagMany(w.machine.roundId, 1, { 2, 3, 2, 99, 4, 5 })
	eq(#tagged, 4)
	eq(w.machine.summary.tags, 4)
	eq(#w.awards, 1)
end)
test("time out: only active survivors win, and a tag at the deadline is late", function()
	local w = world()
	w.toHunt()
	w.tag(2)
	w.machine:playerLeft(3)
	w.time = w.machine.deadline
	eq(w.tag(4), false, "late")
	w.machine:step()
	eq(w.machine.summary.outcome, "HidersSurvive")
	eq(w.winners(), "4,5")
end)
test("a tag just before the deadline can win", function()
	local w = world()
	w.toHunt()
	for id = 2, 4 do
		w.tag(id)
	end
	w.time = w.machine.deadline - 0.001
	eq(w.tag(5), true)
	eq(w.machine.summary.outcome, "SeekerWins")
end)
test("forfeits never make a Hunter win", function()
	local w = world()
	w.toHunt()
	w.tag(2)
	for id = 3, 5 do
		w.machine:playerLeft(id)
	end
	eq(w.machine.summary.outcome, "NoContest")
	eq(w.machine.summary.forfeits, 3)
	eq(w.winners(), "")
end)
test("one forfeit plus tags of the rest is still not all tagged", function()
	local w = world()
	w.toHunt(3)
	w.machine:playerDied(2)
	w.tag(3)
	eq(w.machine.summary.outcome, "NoContest")
	eq(w.winners(), "")
end)
test("a Hider leaving exactly at the deadline has survived", function()
	local w = world()
	w.toHunt(3)
	w.time = w.machine.deadline
	w.machine:playerLeft(2)
	eq(w.machine.summary.outcome, "HidersSurvive")
	eq(w.winners(), "2,3")
end)
test("the Hunter leaving or dying aborts with no wins", function()
	for _, method in { "playerLeft", "playerDied" } do
		local w = world()
		w.toHunt()
		w.machine[method](w.machine, 1)
		eq(w.machine.summary.outcome, "Aborted")
		eq(w.winners(), "")
	end
end)
test("any loss before the hunt cancels the match", function()
	for _, method in { "playerLeft", "playerDied" } do
		local w = world()
		w.toHide()
		w.machine[method](w.machine, 3)
		eq(w.machine.summary.outcome, "Aborted")
		eq(w.winners(), "")
	end
end)
test("failed setup and failed release both abort", function()
	local w = world()
	w.prepareOk = false
	w.toHide()
	eq(w.machine.summary.outcome, "Aborted")
	w = world()
	w.releaseOk = false
	w.toHunt()
	eq(w.machine.summary.outcome, "Aborted")
	eq(w.winners(), "")
end)
test("ten rounds in a row leave no stale state", function()
	local w = world()
	local seen = {}
	for _ = 1, 10 do
		w.toHunt()
		eq(w.machine.phase, "HuntPhase")
		eq(seen[w.machine.roundId], nil, "round id reuse")
		seen[w.machine.roundId] = true
		w.advance(180)
		w.advance(8)
		eq(w.machine.phase, "WaitingForPlayers")
		eq(#w.machine.roster, 0)
		eq(w.machine.seekerId, nil)
	end
	eq(w.count("cleanup"), 10)
	eq(#w.awards, 10)
end)
test("aim validation", function()
	local nan = 0 / 0
	for _, bad in
		{ { nan, 0, 0 }, { math.huge, 0, 0 }, { 0, 0, 0 }, { 2, 0, 0 }, { 0.5, 0, 0 }, { 1e200, 1e200, 0 } }
	do
		eq(WeaponRules.normalizeAim(bad[1], bad[2], bad[3]), nil)
	end
	eq(WeaponRules.normalizeAim(1.02, 0, 0), 1)
end)
test("cooldown and deadline", function()
	eq(WeaponRules.ready(10, 10.01, 99), false)
	eq(WeaponRules.ready(10.01, 10.01, 99), true)
	eq(WeaponRules.ready(99, 0, 99), false)
end)
test("forgiving hit volume: near miss hits, wide miss does not, and it stays capped", function()
	local hx, hy, hz = WeaponRules.hitHalfExtents(0.75, 2.5)
	eq(WeaponRules.rayBox(1.6, 0, -10, 0, 0, 1, hx, hy, hz) ~= nil, true, "just outside the body")
	eq(WeaponRules.rayBox(3, 0, -10, 0, 0, 1, hx, hy, hz), nil, "wide miss")
	eq(WeaponRules.rayBox(0, 0, 10, 0, 0, 1, hx, hy, hz), nil, "behind the muzzle")
	local big = WeaponRules.hitHalfExtents(9, 2.5)
	eq(big, 2.5, "capped")
	eq(WeaponRules.lateral(3, 0, 10, 0, 0, 1) > Config.AimAssistLateral, true, "too far from the aim line")
end)
test("Scythe arc: front and in range only", function()
	local arc = function(x, y, z)
		return WeaponRules.inArc(0, -1, x, y, z, 8, 100)
	end
	eq(arc(0, 0, -7), true)
	eq(arc(0, 0, -8.1), false, "too far")
	eq(arc(0, 0, 5), false, "behind")
	eq(arc(6, 0, -3), false, "off to the side")
	eq(arc(0, 9, -3), false, "another floor")
end)
test("circle: boundary, hysteresis and floors", function()
	local tier = function(previous, x, y)
		return ProximityRules.tier(Config, previous, x, y or 0, 0)
	end
	eq(tier(0, 20), 1)
	eq(tier(0, 20.1), 0)
	eq(tier(1, 21.9), 1, "stays until past the margin")
	eq(tier(1, 22.1), 0)
	eq(tier(0, 8), 2)
	eq(tier(2, 11.9), 2)
	eq(tier(0, 0, 9), 0, "floor above")
end)
test("scan: 20s cooldown, 3s reveal, never past the deadline", function()
	eq(ScanRules.canScan(69.9, 70, 999), false)
	eq(ScanRules.canScan(70, 70, 999), true)
	eq(ScanRules.canScan(999, 70, 999), false)
	eq(ScanRules.expiresAt(50, 3, 999), 53)
	eq(ScanRules.expiresAt(998, 3, 999), 999)
end)
test("profile: a win counts once per round, however often it is retried", function()
	local profile = ProfileRules.fresh()
	profile = ProfileRules.award(profile, "r1", 100, 100)
	profile = ProfileRules.award(profile, "r1", 100, 110)
	eq(profile.wins, 1)
	profile = ProfileRules.award(profile, "r2", 200, 200)
	eq(profile.wins, 2)
	profile = ProfileRules.award(
		profile,
		"r3",
		100 + ProfileRules.RECEIPT_KEEP_SECONDS,
		100 + ProfileRules.RECEIPT_KEEP_SECONDS
	)
	eq(profile.receipts.r1, nil, "old receipt pruned")
	eq(ProfileRules.RETRY_LIMIT_SECONDS < ProfileRules.RECEIPT_KEEP_SECONDS, true)
end)
test("profile: the Scythe needs three wins and bad data is never overwritten", function()
	local profile = ProfileRules.fresh()
	eq(ProfileRules.prefer(profile, "Scythe", 3), nil)
	eq(ProfileRules.prefer(profile, "Bazooka", 3), nil)
	profile.wins = 3
	local chosen = ProfileRules.prefer(profile, "Scythe", 3)
	eq(chosen.preferredWeapon, "Scythe")
	eq(ProfileRules.weaponFor(chosen, 3), "Scythe")
	chosen.wins = 2
	eq(ProfileRules.weaponFor(chosen, 3), "Gun", "locked preference falls back")
	eq(ProfileRules.read(nil).wins, 0)
	eq(ProfileRules.read("junk"), nil)
	eq(ProfileRules.read({ schemaVersion = 3, wins = 1 }), nil)
	eq(ProfileRules.read({ schemaVersion = 2, wins = 0 / 0 }), nil)
	eq(ProfileRules.read({ schemaVersion = 2, wins = 4, preferredWeapon = "Laser" }).preferredWeapon, "Gun")
end)
test("spectating: who may, and the order of targets", function()
	eq(SpectatorRules.eligible("HuntPhase", "Active"), false)
	eq(SpectatorRules.eligible("HuntPhase", "Eliminated"), true)
	eq(SpectatorRules.eligible("HidePhase", nil), true)
	eq(SpectatorRules.eligible("Intermission", nil), false)
	local targets = { 1, 2, 3 }
	eq(SpectatorRules.pick(targets, nil, 0), 1, "Hunter first")
	eq(SpectatorRules.pick(targets, 3, 1), 1)
	eq(SpectatorRules.pick(targets, 1, -1), 3)
	eq(SpectatorRules.pick(targets, 2, 0), 2)
	eq(SpectatorRules.pick(targets, 9, 1), 1, "target gone")
	eq(SpectatorRules.pick({}, 1, 1), nil)
end)
test("rooms: interiors count, doorways and halls cannot be swept", function()
	local layout = MapLayout.build("Compact")
	eq(RoomRules.roomFor(layout, 0, 3, 18).id, "foyer")
	eq(RoomRules.roomFor(layout, -14, 3, 18), nil, "in the parlor doorway")
	eq(RoomRules.roomFor(layout, 0, 3, 90), nil, "outside")
	eq(RoomRules.roomFor(layout, 0, 20, 18), nil, "above")
	eq(RoomRules.sweepable(RoomRules.roomFor(layout, 20, 3, -1)), false, "hall")
	eq(RoomRules.sweepable(RoomRules.roomFor(layout, 0, 3, 18)), true)
end)
test("rate limiter", function()
	local now = 0
	local limiter = RateLimiter.new(5, 3, function()
		return now
	end)
	for _ = 1, 3 do
		eq(limiter:allow("a"), true)
	end
	eq(limiter:allow("a"), false)
	eq(limiter:allow("b"), true)
	now = 0.2
	eq(limiter:allow("a"), true)
end)
test("clock format", function()
	eq(TimeFormat.clock(180), "3:00")
	eq(TimeFormat.clock(59.2), "1:00")
	eq(TimeFormat.clock(-3), "0:00")
end)

print(`rules: {passed} passed, {failed} failed`)
if failed > 0 then
	process.exit(1)
end
