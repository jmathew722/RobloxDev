-- Run with: lune run tests/rules
local process = require("@lune/process")
local RoundRules = require("../src/shared/RoundRules")
local TimeFormat = require("../src/shared/TimeFormat")
local RoundMachine = require("../src/server/Logic/RoundMachine")
local WeaponRules = require("../src/server/Logic/WeaponRules")
local ScanRules = require("../src/server/Logic/ScanRules")
local ProximityRules = require("../src/server/Logic/ProximityRules")
local ProfileRules = require("../src/shared/ProfileRules")
local Catalog = require("../src/shared/Catalog")
local WheelRules = require("../src/shared/WheelRules")
local ActorRules = require("../src/shared/ActorRules")
local MovementRules = require("../src/server/Logic/MovementRules")
local CircleRules = require("../src/server/Logic/CircleRules")
local ContactRules = require("../src/server/Logic/ContactRules")
local BotRules = require("../src/server/Logic/BotRules")
local SpectatorRules = require("../src/server/Logic/SpectatorRules")
local RoomRules = require("../src/shared/RoomRules")
local MapLayout = require("../src/shared/MapLayout")
local Config = require("../src/shared/Config")
local RewardRules = require("../src/shared/RewardRules")
local StatsRules = require("../src/shared/StatsRules")
local FlameRules = require("../src/server/Logic/FlameRules")
local AdminRules = require("../src/server/Logic/AdminRules")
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
	local w = {
		time = 100,
		ready = {},
		log = {},
		awards = {},
		prepareOk = true,
		releaseOk = true,
		ids = 0,
		draws = 0,
		drawn = 1,
		rareDraws = 0,
		rare = 200,
		mode = "Qualifying",
	}
	w.machine = RoundMachine.new({
		config = Config,
		rules = {
			canStart = RoundRules.canStart,
			isExpired = RoundRules.isExpired,
			outcome = RoundRules.outcome,
			isWheelRound = WheelRules.isWheelRound,
			multiplier = WheelRules.multiplier,
			candidate = RewardRules.candidate,
			isHuman = function(id) -- here people are numbers and bots are strings
				return type(id) == "number"
			end,
		},
		draw = function()
			w.draws += 1
			return w.drawn
		end,
		rareDraw = function()
			w.rareDraws += 1
			return w.rare
		end,
		mode = function()
			return w.mode
		end,
		now = function()
			return w.time
		end,
		pick = function(roster)
			eq(#roster, math.min(#w.ready, 5), "pick range")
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
				table.insert(ids, award.id)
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
test("balance numbers match the specification", function()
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
			CircleSpeed = 1.25,
			FreezeSeconds = 2,
			WallbreakerSpeed = 2,
			WheelEvery = 3,
			IcePassPrice = 10,
			SweepCooldownSeconds = 40,
			GunCooldownSeconds = 1 / 3,
			DashCooldownSeconds = 2,
			FlameChargeSeconds = 3,
			FlameFireSeconds = 3,
			FlameRechargeSeconds = 5,
			FlameMaxBreaks = 6,
			ElectricPassPrice = 100,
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
local function award(profile, id, amount, candidate, passes, now)
	return ProfileRules.award(
		profile,
		{ roundId = id, amount = amount, candidate = candidate or "Trophies", completedAt = now or 100 },
		passes or {},
		now or 100
	)
end
test("profile: a round pays out once, by the amount drawn, however often it is retried", function()
	local profile = ProfileRules.fresh()
	profile = award(profile, "r1", 5)
	profile = award(profile, "r1", 5, nil, nil, 110)
	eq(profile.lifetimeWins, 5)
	eq(profile.trophies, 5)
	profile = award(profile, "r2", 1, nil, nil, 200)
	eq(profile.lifetimeWins, 6)
	local late = 100 + ProfileRules.RECEIPT_KEEP_SECONDS
	profile = award(profile, "r3", 1, nil, nil, late)
	eq(profile.awardReceipts.r1, nil, "old receipt pruned")
	eq(ProfileRules.RETRY_LIMIT_SECONDS < ProfileRules.RECEIPT_KEEP_SECONDS, true)
	for _, bad in { 0, 6, 1.5, -1 } do
		eq(pcall(award, profile, "bad", bad), false, `award of {bad}`)
	end
end)
test("rare drop: exactly 2 Ice, 1 Electric and 197 trophies in 200", function()
	local counts = { Ice = 0, Electric = 0, Trophies = 0 }
	for draw = 1, RewardRules.DRAWS do
		counts[RewardRules.candidate(draw)] += 1
	end
	eq(counts.Ice, 2)
	eq(counts.Electric, 1)
	eq(counts.Trophies, 197)
	for _, bad in { 0, 201, 1.5 } do
		eq(pcall(RewardRules.candidate, bad), false, `draw of {bad}`)
	end
end)
test("rare drop: a new skin replaces trophies, a known one does not, and a replay changes nothing", function()
	local won = award(ProfileRules.fresh(), "r1", 3, "Electric")
	eq(won.lifetimeWins, 3)
	eq(won.trophies, 0)
	eq(won.ownedEarnedSkins.Electric, true)
	eq(won.awardReceipts.r1.skin, "Electric")
	local replay = award(ProfileRules.read(won), "r1", 3, "Electric", { Electric = true })
	eq(replay.lifetimeWins, 3)
	eq(replay.trophies, 0)
	eq(replay.awardReceipts.r1.skin, "Electric")
	local again = award(won, "r2", 2, "Electric")
	eq(again.lifetimeWins, 5)
	eq(again.trophies, 2)
	eq(again.awardReceipts.r2.skin, nil)
	eq(again.awardReceipts.r2.candidate, "Electric")
	local passed4 = award(ProfileRules.fresh(), "r1", 4, "Ice", { Ice = true })
	eq(passed4.trophies, 4, "a pass owner gets trophies")
	eq(passed4.ownedEarnedSkins.Ice, nil, "a pass is never saved")
	eq(ProfileRules.fresh().ownedEarnedSkins.Electric, nil, "nothing shared between profiles")
end)
test("rare drop: one draw per human winner of a qualifying round, and none otherwise", function()
	local w = world()
	w.rare = 3
	w.toHunt(4)
	w.tag(2)
	w.time = w.machine.deadline
	w.machine:step()
	eq(w.rareDraws, 2, "two survivors")
	for _, item in w.awards[1].list do
		eq(item.candidate, "Electric")
	end
	w = world()
	w.mode = "Practice"
	w.toHunt(3)
	w.time = w.machine.deadline
	w.machine:step()
	eq(w.rareDraws, 0, "practice")
	w = world()
	w.toHunt(3)
	w.machine:playerLeft(1)
	eq(w.rareDraws, 0, "aborted")
end)
test("profile: V2 saves migrate once and keep their history", function()
	local old = { schemaVersion = 2, wins = 8, preferredWeapon = "Scythe", receipts = { r1 = 100 } }
	local profile = ProfileRules.read(old)
	eq(profile.schemaVersion, 4)
	eq(profile.lifetimeWins, 8)
	eq(profile.trophies, 8)
	eq(profile.preferences.weapon, "Scythe")
	eq(profile.preferences.circle, "Boost")
	eq(award(profile, "r1", 1, nil, nil, 200).lifetimeWins, 8, "an old receipt is not paid again")
	eq(old.wins, 8, "the stored value is not touched")
	-- Spending everything and loading again must not hand the trophies back.
	profile.lifetimeWins, profile.trophies = 10, 10
	local bought = ProfileRules.buy(profile, "Fire", "op", 1)
	local again = ProfileRules.read(ProfileRules.read(bought))
	eq(again.trophies, 0)
	eq(again.lifetimeWins, 10)
	eq(again.ownedEarnedSkins.Fire, true)
	eq(again.awardReceipts.r1.completedAt, 100)
end)
test("profile: V3 saves become V4 with the same balance and nothing granted", function()
	local old = {
		schemaVersion = 3,
		lifetimeWins = 23,
		winCredits = 13,
		ownedSkins = { Fire = true, Electric = true },
		preferences = { weapon = "Fist", circle = "Freeze", ability = "Wallbreaker", skin = "Fire" },
		awardReceipts = { r9 = { amount = 5, completedAt = 100 } },
		purchaseReceipts = { op = { item = "Fire" } },
	}
	local profile = ProfileRules.read(old)
	eq(profile.schemaVersion, 4)
	eq(profile.lifetimeWins, 23)
	eq(profile.trophies, 13)
	eq(profile.ownedEarnedSkins.Fire, true)
	eq(profile.ownedEarnedSkins.Electric, nil, "V3 never had it")
	eq(StatsRules.remaining(profile.hunterStats), 75)
	eq(next(profile.ownedWeapons), nil)
	eq(profile.preferences.weapon, "Fist")
	eq(profile.purchaseReceipts.op.item, "Fire")
	eq(award(profile, "r9", 5, nil, nil, 200).trophies, 13, "a V3 receipt still counts")
	local twice = ProfileRules.read(profile)
	eq(twice.trophies, 13)
	eq(twice.lifetimeWins, 23)
	eq(twice.migratedFromVersion, 3)
	eq(old.winCredits, 13, "the stored value is not touched")
end)
test("profile: unreadable data is refused, never replaced", function()
	eq(ProfileRules.read(nil).lifetimeWins, 0)
	eq(ProfileRules.read("junk"), nil)
	eq(ProfileRules.read({ schemaVersion = 5, lifetimeWins = 1, trophies = 1 }), nil)
	eq(ProfileRules.read({ schemaVersion = 4, lifetimeWins = 1, winCredits = 1 }), nil, "trophies missing")
	eq(ProfileRules.read({ schemaVersion = 2, wins = 0 / 0 }), nil)
	eq(ProfileRules.read({ schemaVersion = 2, wins = -1 }), nil)
	eq(ProfileRules.read({ schemaVersion = 3, lifetimeWins = 5 }), nil, "credits missing")
	eq(
		ProfileRules.read({ schemaVersion = 2, wins = 4, preferredWeapon = "Laser" }).preferences.weapon,
		"Gun"
	)
	local odd = ProfileRules.read({
		schemaVersion = 4,
		lifetimeWins = 1,
		trophies = 1,
		hunterStats = { speed = 99, visibility = -2, hitbox = "x" },
	})
	eq(odd.hunterStats.speed, 5)
	eq(odd.hunterStats.visibility, 0)
	eq(odd.hunterStats.hitbox, 0)
end)
test("shop: Flamethrower 35 and Fire 10, once each, and never lifetime wins", function()
	for id, price in { Flamethrower = 35, Fire = 10 } do
		for _, extra in { -1, 0, 1 } do
			local profile = ProfileRules.fresh()
			profile.lifetimeWins, profile.trophies = 50, price + extra
			local bought, status = ProfileRules.buy(profile, id, "op1", 1)
			if extra < 0 then
				eq(bought, nil)
				eq(status, "Insufficient")
			else
				eq(status, "Bought")
				eq(bought.trophies, extra)
				eq(bought.lifetimeWins, 50)
				eq(profile.trophies, price + extra, "pure")
				eq(ProfileRules.owned(bought, {}, false).items[id], true)
				eq(ProfileRules.read(bought).trophies, extra, "survives a reload")
				eq(ProfileRules.buy(bought, id, "op1", 2).trophies, extra, "same operation, no second charge")
				local twice, second = ProfileRules.buy(bought, id, "op2", 2)
				eq(twice, nil)
				eq(second, "Owned")
			end
		end
	end
	for _, id in { "Ice", "Electric", "Fist", "Gun", "trophies", 5 } do
		local none, why = ProfileRules.buy(ProfileRules.fresh(), id, "op", 1)
		eq(none, nil)
		eq(why, "Invalid", tostring(id))
	end
	-- A win saved between the click and the write is kept.
	local rich = ProfileRules.fresh()
	rich.lifetimeWins, rich.trophies = 12, 12
	local merged = ProfileRules.buy(award(rich, "r", 3), "Fire", "op2", 1)
	eq(merged.trophies, 5)
	eq(merged.lifetimeWins, 15)
end)
test("stats: five trophies a point, 75 for everything, and a stale click spends nothing", function()
	local profile = ProfileRules.fresh()
	profile.lifetimeWins, profile.trophies = 80, 76
	local spent = 0
	for _, kind in StatsRules.kinds do
		for level = 0, 4 do
			local stale, why = ProfileRules.upgrade(profile, kind, level + 1, "stale", 1)
			eq(stale, nil)
			eq(why, "Stale")
			local op = `{kind}{level}`
			local after, status = ProfileRules.upgrade(profile, kind, level, op, 1)
			eq(status, "Upgraded")
			eq(after.trophies, profile.trophies - 5)
			eq(profile.hunterStats[kind], level, "pure")
			eq(ProfileRules.upgrade(after, kind, level, op, 1).trophies, after.trophies, "replayed write")
			profile = after
			spent += 5
		end
		local none, why = ProfileRules.upgrade(profile, kind, 5, "more", 1)
		eq(none, nil)
		eq(why, "Maxed")
	end
	eq(spent, 75)
	eq(profile.trophies, 1)
	eq(profile.lifetimeWins, 80)
	eq(StatsRules.remaining(ProfileRules.read(profile).hunterStats), 0)
	local poor, why = ProfileRules.upgrade(ProfileRules.fresh(), "speed", 0, "op", 1)
	eq(poor, nil)
	eq(why, "Insufficient")
	eq(select(2, ProfileRules.upgrade(profile, "damage", 0, "op", 1)), "Invalid")
end)
test("stats: what each level is worth, and the caps", function()
	local none, all = StatsRules.fresh(), StatsRules.max()
	eq(StatsRules.walkSpeed(Config, none), 17)
	eq(math.abs(StatsRules.walkSpeed(Config, all) - 19.125) < 1e-6, true)
	eq(StatsRules.visionRange(Config, none), 65)
	eq(StatsRules.visionRange(Config, all), 90)
	eq(StatsRules.gunInflation(Config, all), 1.5)
	eq(math.abs(StatsRules.fistTolerance(Config, all) - 0.25) < 1e-6, true)
	eq(StatsRules.flameHalfAngle(Config, all), 35)
	eq(StatsRules.walkSpeed(Config, StatsRules.read({ speed = 1e9 })) < 19.2, true, "never past level 5")
end)
local function flame()
	local f, press = FlameRules.new(), 0
	local h = { f = f }
	function h.pull(now, allowed)
		press += 1
		FlameRules.input(Config, f, now, press, true, allowed ~= false)
	end
	function h.hold(now)
		FlameRules.input(Config, f, now, press, true, true)
	end
	function h.drop(now)
		FlameRules.input(Config, f, now, press, false, true)
	end
	-- Holds from one moment to another, stepping like the server does.
	function h.run(from, to)
		for tick = 0, math.floor((to - from) * 20 + 0.5) do
			h.hold(from + tick / 20)
			FlameRules.step(Config, f, from + tick / 20)
		end
	end
	return h
end
test("flame: three seconds to charge, three of flame, five to recharge", function()
	local h = flame()
	h.pull(10)
	eq(h.f.state, "Charging")
	h.run(10, 12.95)
	eq(h.f.state, "Charging")
	h.run(13, 13.05)
	eq(h.f.state, "Firing")
	eq(h.f.fireEndsAt, 16)
	h.run(13.1, 15.95)
	eq(h.f.state, "Firing")
	h.run(16, 16.05)
	eq(h.f.state, "Recharging")
	eq(h.f.readyAt, 21)
	h.run(16.1, 20.95)
	eq(h.f.state, "Recharging")
	h.run(21, 25)
	eq(h.f.state, "Ready", "still holding the old press does not charge again")
	h.drop(25)
	h.pull(25.1)
	eq(h.f.state, "Charging")
end)
test("flame: letting go early, and no saving up charge", function()
	local h = flame()
	h.pull(0)
	h.run(0, 2.9)
	h.drop(2.9)
	eq(h.f.state, "Ready", "costs nothing")
	h.pull(3)
	eq(h.f.chargeEndsAt, 6, "starts from nothing")
	h.run(3, 6.5)
	eq(h.f.state, "Firing")
	h.drop(6.5)
	eq(h.f.state, "Recharging", "a short burst still costs the whole tank")
	eq(h.f.readyAt, 11.5)
	h.pull(8)
	h.run(8, 13)
	eq(h.f.state, "Ready", "a press during the recharge is used up")
end)
test("flame: silence counts as letting go, old messages do nothing, Wallbreaker blocks", function()
	local h = flame()
	h.pull(0, false)
	eq(h.f.state, "Ready", "blocked")
	h.pull(1)
	FlameRules.step(Config, h.f, 2.1)
	eq(h.f.state, "Ready", "no word for a second")
	h.hold(2.2)
	eq(h.f.state, "Ready")
	FlameRules.input(Config, h.f, 3, 1, true, true)
	eq(h.f.state, "Ready", "an older press")
end)
test("flame: cone, range and unbroken exposure", function()
	local inside = function(x, y, z)
		return FlameRules.inCone(x, y, z, 0, 0, -1, Config.FlameRange, Config.FlameHalfAngle)
	end
	eq(inside(0, 0, -12), true)
	eq(inside(0, 0, -12.1), false, "too far")
	eq(inside(5.7, 0, -10), true, "just inside thirty degrees")
	eq(inside(5.9, 0, -10), false, "just outside")
	eq(inside(0, 0, 5), false, "behind")
	eq(FlameRules.expose(nil, 0.05, 0.13), 0.05)
	eq(FlameRules.expose(0.2, 9, 0.13), 0.33, "a frozen server cannot tag in one step")
end)
test("admin room: the code alone never lets anyone in", function()
	local function judge(changes)
		local attempt = {
			tokenMatches = true,
			expired = false,
			near = true,
			free = true,
			withinLimit = true,
			authorized = true,
			code = "admin",
		}
		for key, value in changes do
			attempt[key] = value
		end
		return AdminRules.judge(attempt)
	end
	eq(judge({}), "Granted")
	eq(judge({ authorized = false }), "Denied", "right code, ordinary player")
	eq(judge({ authorized = false, code = "nope" }), "Denied")
	eq(judge({ code = "Admin" }), "WrongCode")
	eq(judge({ code = " admin" }), "WrongCode")
	eq(judge({ code = 5 }), "Denied")
	eq(judge({ code = string.rep("a", 33) }), "Denied")
	eq(judge({ expired = true }), "Expired")
	eq(judge({ tokenMatches = false }), "Expired")
	eq(judge({ near = false }), "Expired")
	eq(judge({ free = false }), "Expired")
	eq(judge({ withinLimit = false }), "TooMany")
	local gate, room = AdminRules.gate, AdminRules.room
	eq(AdminRules.gateDistance(gate.x - 4, gate.z), 4)
	eq(AdminRules.inRoom(gate.x - 4, 3, gate.z), false, "in the lobby")
	eq(AdminRules.inRoom((room.x0 + room.x1) / 2, 3, gate.z), true)
end)
test("free unlocks at 3, 5, 7 and 10 lifetime wins", function()
	local function has(wins)
		local owned = { wins = wins, items = {}, preview = false }
		local list = {}
		for _, spec in
			{
				{ "weapon", "Scythe" },
				{ "circle", "Freeze" },
				{ "ability", "Wallbreaker" },
				{ "weapon", "Fist" },
			}
		do
			table.insert(list, if Catalog.isOwned(spec[1], spec[2], owned) then "1" else "0")
		end
		return table.concat(list)
	end
	for wins, expected in
		{
			[0] = "0000",
			[2] = "0000",
			[3] = "1000",
			[4] = "1000",
			[5] = "1100",
			[6] = "1100",
			[7] = "1110",
			[9] = "1110",
			[10] = "1111",
		}
	do
		eq(has(wins), expected, `{wins} wins`)
	end
	local names = {}
	for _, item in Catalog.unlockedBetween(2, 7) do
		table.insert(names, item.id)
	end
	eq(table.concat(names, " "), "Scythe Freeze Wallbreaker")
	eq(#Catalog.unlockedBetween(7, 7), 0)
end)
test("loadout: one item per slot, only what is owned, wrong slots refused", function()
	local profile = ProfileRules.fresh()
	profile.lifetimeWins = 7
	local owned = ProfileRules.owned(profile, {}, false)
	eq(ProfileRules.prefer(profile, "weapon", "Fist", owned), nil)
	eq(ProfileRules.prefer(profile, "weapon", "Freeze", owned), nil, "wrong slot")
	eq(ProfileRules.prefer(profile, "lifetimeWins", 99, owned), nil, "not a slot")
	eq(ProfileRules.prefer(profile, "skin", "Ice", owned), nil)
	eq(ProfileRules.prefer(profile, "skin", "Fire", owned), nil)
	eq(ProfileRules.prefer(profile, "weapon", "Flamethrower", owned), nil)
	local chosen = ProfileRules.prefer(profile, "circle", "Freeze", owned)
	eq(chosen.preferences.circle, "Freeze")
	eq(profile.preferences.circle, "Boost", "pure")
	-- A saved Ice choice survives a failed ownership check but is not worn.
	chosen.preferences.skin = "Ice"
	eq(Catalog.resolve(chosen.preferences, owned).skin, "Default")
	eq(chosen.preferences.skin, "Ice")
	eq(Catalog.resolve(chosen.preferences, ProfileRules.owned(profile, { Ice = true }, false)).skin, "Ice")
	-- A developer preview opens everything without changing the profile.
	eq(Catalog.isOwned("weapon", "Fist", ProfileRules.owned(profile, {}, true)), true)
end)
test("wheel: exact odds and boundaries", function()
	local counts = { 0, 0, 0, 0, 0 }
	for draw = 1, 100 do
		counts[WheelRules.multiplier(draw)] += 1
	end
	eq(table.concat(counts, " "), "60 25 9 5 1")
	for draw, multiplier in
		{ [60] = 1, [61] = 2, [85] = 2, [86] = 3, [94] = 3, [95] = 4, [99] = 4, [100] = 5 }
	do
		eq(WheelRules.multiplier(draw), multiplier, `draw {draw}`)
	end
end)
test("wheel: rounds 3 and 6 spin; aborted and practice rounds do not count", function()
	local w = world()
	w.drawn = 100
	local spins = {}
	local function play(mode, abort)
		w.mode = mode
		w.toHunt(3)
		if abort then
			w.machine:playerLeft(w.machine.seekerId)
		else
			w.time = w.machine.deadline
			w.machine:step()
		end
		table.insert(spins, if w.machine.summary.wheel then tostring(w.machine.summary.multiplier) else "-")
		w.advance(Config.ResultsSeconds)
	end
	play("Qualifying")
	play("Practice")
	play("Qualifying")
	play("Qualifying", true)
	play("Practice")
	play("Qualifying") -- the third that counts
	play("Practice") -- the third practice
	play("Qualifying")
	play("Qualifying")
	play("Qualifying") -- the sixth
	eq(table.concat(spins, " "), "- - - - - 5 5 - - 5")
	eq(w.draws, 3, "one draw per spin")
	local amounts = {}
	for _, batch in w.awards do
		for _, award in batch.list do
			table.insert(amounts, award.amount)
		end
	end
	eq(table.concat(amounts, " "), "1 1 1 1 5 5 1 1 1 1 5 5", "both survivors each time, practice never")
end)
test("practice: bots win and lose like anyone, and nobody is paid", function()
	local w = world(3)
	w.mode = "Practice"
	w.ready = { 1, "B:1", "B:2" }
	w.machine:step()
	w.advance(15)
	w.advance(20)
	eq(w.machine.seekerId, "B:2")
	eq(w.machine:tag(w.machine.roundId, "B:2", 1), true)
	eq(w.machine:tag(w.machine.roundId, "B:2", "B:1"), true)
	eq(w.machine.summary.outcome, "SeekerWins")
	eq(w.machine.summary.winners["B:2"], 1)
	eq(#w.awards, 0)
end)
test("bot slots: people first, never more than five, never without a person", function()
	eq(ActorRules.trimBots(4, 1, 5), 4)
	eq(ActorRules.trimBots(4, 2, 5), 3)
	eq(ActorRules.trimBots(2, 5, 5), 0)
	eq(ActorRules.trimBots(2, 6, 5), 0)
	eq(ActorRules.canAddBot("WaitingForPlayers", 0, 1, 5), true)
	eq(ActorRules.canAddBot("Intermission", 3, 1, 5), true)
	eq(ActorRules.canAddBot("Intermission", 4, 1, 5), false, "full")
	eq(ActorRules.canAddBot("HuntPhase", 0, 1, 5), false, "running")
	eq(ActorRules.canAddBot("WaitingForPlayers", 0, 0, 5), false, "nobody here")
	eq(ActorRules.userId(ActorRules.humanKey(-3)), -3)
	eq(ActorRules.userId(ActorRules.botKey(1)), nil)
	eq(ActorRules.isHuman(ActorRules.botKey(1)), false)
end)
test("speed: the strongest state wins and nothing stacks", function()
	local speed = function(...)
		return MovementRules.speed(Config, 17, ...)
	end
	eq(speed(false, false, false), 17)
	eq(speed(false, false, true), 21.25)
	eq(speed(false, true, true), 34, "not 42.5")
	eq(speed(false, true, false), 34)
	eq(speed(true, true, true), 0)
end)
test("freeze: two seconds, then six of immunity, and only on a new entry", function()
	local hold = CircleRules.enter(nil, 100, 2, 6)
	eq(hold.frozenUntil, 102)
	eq(CircleRules.enter(hold, 101, 2, 6), nil, "already frozen")
	eq(CircleRules.enter(hold, 107.9, 2, 6), nil, "immune")
	eq(CircleRules.enter(hold, 108, 2, 6).frozenUntil, 110)
end)
test("Fist: bodies must really touch", function()
	local body = function(x, z, yaw, y)
		return { x = x, y = y or 0, z = z, yaw = yaw or 0 }
	end
	local touch = function(a, b)
		return ContactRules.touching(a, b, Config.ContactTolerance)
	end
	eq(touch(body(0, 0), body(0, 1.1)), true, "face to face")
	eq(touch(body(0, 0), body(0, 1.2)), false, "a gap between them")
	eq(touch(body(0, 0), body(4.1, 0)), true, "shoulder to shoulder")
	eq(touch(body(0, 0), body(4.2, 0)), false)
	eq(touch(body(0, 0), body(0, 2.4, math.pi / 2)), true, "side on")
	eq(touch(body(0, 0), body(0, 2.8, math.pi / 2)), false)
	eq(touch(body(0, 0), body(0, 0, 0, 16)), false, "the floor above")
	-- Running past at full Wallbreaker speed between two samples.
	local step = ContactRules.swept(body(0, -3), body(0, 3), body(0, 0), body(0, 0), 0.15, 8)
	eq(step ~= nil, true, "not tunnelled")
	eq(
		ContactRules.swept(body(0, -30), body(0, 30), body(0, 0), body(0, 0), 0.15, 8),
		nil,
		"a teleport does not count"
	)
end)
test("bots: a Hider flees danger it can sense and stays put otherwise", function()
	local think = BotRules.hider
	eq(
		think({ frozen = true, sees = true, tier = 2, hidden = true, waited = 0, patience = 30, roll = 0 }),
		"Wait"
	)
	eq(
		think({ frozen = false, sees = true, tier = 0, hidden = true, waited = 0, patience = 30, roll = 0.9 }),
		"Flee"
	)
	eq(
		think({ frozen = false, sees = false, tier = 2, hidden = true, waited = 0, patience = 30, roll = 0.1 }),
		"Flee"
	)
	eq(
		think({ frozen = false, sees = false, tier = 1, hidden = true, waited = 0, patience = 30, roll = 0.9 }),
		"Wait"
	)
	eq(
		think({ frozen = false, sees = false, tier = 0, hidden = false, waited = 0, patience = 30, roll = 0 }),
		"Hide"
	)
	eq(
		think({ frozen = false, sees = false, tier = 0, hidden = true, waited = 31, patience = 30, roll = 0 }),
		"Move"
	)
end)
test("bots: the Beast only chases what a scan showed it", function()
	eq(BotRules.beast({ revealed = true, memory = true, near = true }), "Chase")
	eq(BotRules.beast({ revealed = false, memory = true, near = false }), "Recall")
	eq(BotRules.beast({ revealed = false, memory = false, near = true }), "Search")
	eq(BotRules.beast({ revealed = false, memory = false, near = false }), "Patrol")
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
