-- Run with: lune run tests/rules
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local RoundRules = require("../src/shared/RoundRules")
local TimeFormat = require("../src/shared/TimeFormat")
local RoundMachine = require("../src/server/Logic/RoundMachine")
local WeaponRules = require("../src/shared/WeaponRules")
local ScanRules = require("../src/server/Logic/ScanRules")
local ProximityRules = require("../src/server/Logic/ProximityRules")
local ProfileRules = require("../src/shared/ProfileRules")
local Catalog = require("../src/shared/Catalog")
local WheelRules = require("../src/shared/WheelRules")
local ActorRules = require("../src/shared/ActorRules")
local MovementRules = require("../src/server/Logic/MovementRules")
local CircleRules = require("../src/server/Logic/CircleRules")
local Collection = require("../src/shared/Collection")
local Settlement = require("../src/shared/Settlement")
local TradeSession = require("../src/server/Logic/TradeSession")
local BulletRules = require("../src/shared/BulletRules")
local EntryRules = require("../src/shared/EntryRules")
local ContactRules = require("../src/shared/ContactRules")
local BotRules = require("../src/server/Logic/BotRules")
local SpectatorRules = require("../src/server/Logic/SpectatorRules")
local RoomRules = require("../src/shared/RoomRules")
local MapLayout = require("../src/shared/MapLayout")
local Config = require("../src/shared/Config")
local RewardRules = require("../src/shared/RewardRules")
local StatsRules = require("../src/shared/StatsRules")
local FlameRules = require("../src/server/Logic/FlameRules")
local BotSkill = require("../src/server/Logic/BotSkill")
local BurnRules = require("../src/shared/BurnRules")
local ChargeRules = require("../src/shared/ChargeRules")
local AdminRules = require("../src/server/Logic/AdminRules")
local RateLimiter = require("../src/server/Logic/RateLimiter")
local ChallengeRules = require("../src/shared/ChallengeRules")
local TauntRules = require("../src/shared/TauntRules")
local SeatRules = require("../src/server/Logic/SeatRules")
local DuelRules = require("../src/server/Logic/DuelRules")
local FieldRules = require("../src/shared/FieldRules")
local HoldRules = require("../src/shared/HoldRules")
local Gait = require("../src/shared/Gait")
local FlightRules = require("../src/shared/FlightRules")
local FloorRules = require("../src/shared/FloorRules")
local GeometryRules = require("../src/shared/GeometryRules")
local SamuraiRules = require("../src/shared/SamuraiRules")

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
		perks = {}, -- by id
		verdicts = {}, -- by id
		quits = {},
		closing = false,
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
		perks = function(id)
			return w.perks[id] or {}
		end,
		verdict = function(id, at, attack)
			if w.judge then
				return w.judge(id, at, attack)
			end
			return w.verdicts[id] or "Eliminated"
		end,
		closing = function()
			return w.closing
		end,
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
			participantOut = function(id, status, cause)
				table.insert(w.log, `out:{id}:{status}`)
				table.insert(w.log, `cause:{id}:{cause}`)
			end,
			due = function()
				if w.due then
					w.due()
				end
			end,
			roleChanged = function(id, role)
				table.insert(w.log, `role:{id}:{role}`)
			end,
			quit = function(_roundId, id, attempt)
				table.insert(w.quits, `{id}:{attempt}`)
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
test("hide phase lasts 10s and rejects tags", function()
	local w = world()
	w.toHide()
	eq(w.machine:tag(w.machine.roundId, 1, 2), false)
	w.advance(9.9)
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
			HideSeconds = 10,
			HuntSeconds = 180,
			ResultsSeconds = 8,
			ScanCooldownSeconds = 10,
			ScanRevealSeconds = 3,
			ProximityRadius = 20,
			CircleSpeed = 1.25,
			FreezeSeconds = 2,
			WallbreakerSpeed = 2,
			WheelEvery = 3,
			IcePassPrice = 10,
			SweepCooldownSeconds = 15,
			GunCooldownSeconds = 1,
			GunBulletSpeed = 120,
			EntrySeconds = 3,
			DashCooldownSeconds = 2,
			FlameChargeSeconds = 2,
			FlameFireSeconds = 7,
			FlameRange = 20,
			FlameBurnSeconds = 2.5,
			DashDistance = 22, -- twice V8's 11
			BurstDistance = 36, -- 1.8 times V8's 20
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
test("a sweep is back after fifteen seconds, not a moment before", function()
	eq(Config.SweepCooldownSeconds, 15)
	local again = 100 + Config.SweepCooldownSeconds
	eq(WeaponRules.ready(114.99, again, 200), false)
	eq(WeaponRules.ready(115, again, 200), true)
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
		return ProximityRules.tier(Config, previous, x, y or 0, 0, true)
	end
	eq(tier(0, 20), 1)
	eq(tier(0, 20.1), 0)
	eq(tier(1, 20.9), 1, "stays until past the margin")
	eq(tier(1, 21.1), 0)
	eq(tier(0, 8), 2)
	eq(tier(2, 10.9), 2)
	eq(tier(0, 0, 9), 0, "floor above")
end)
test("scan: 10s cooldown, 3s reveal, never past the deadline", function()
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
	for _, bad in { 6, 1.5, -1 } do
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
	eq(won.grants.Electric, "Earned")
	eq(Collection.count(won.copies, "Electric"), 1)
	eq(Collection.count(won.copies, "GemPlasma"), 1, "with its gemstone")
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
	eq(next(passed4.copies), nil, "nothing given")
	eq(next(ProfileRules.fresh().copies), nil, "nothing shared between profiles")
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
	eq(profile.schemaVersion, 6)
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
	eq(Collection.count(again.copies, "Fire"), 1)
	eq(Collection.count(again.copies, "GemFire"), 1)
	eq(again.awardReceipts.r1.completedAt, 100)
end)
test("profile: V3 saves become V6 with the same balance and nothing granted", function()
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
	eq(profile.schemaVersion, 6)
	eq(profile.lifetimeWins, 23)
	eq(profile.trophies, 13)
	eq(Collection.count(profile.copies, "Fire"), 1)
	eq(profile.grants.Electric, nil, "V3 never had it")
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
	eq(ProfileRules.read({ schemaVersion = 7, lifetimeWins = 1, trophies = 1 }), nil)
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
	eq(StatsRules.walkSpeed(Config, none), 20.4)
	eq(math.abs(StatsRules.walkSpeed(Config, all) - 22.95) < 1e-6, true)
	eq(StatsRules.visionRange(Config, none), 65)
	eq(StatsRules.visionRange(Config, all), 90)
	eq(math.abs(StatsRules.gunInflation(Config, all) - 1.37) < 1e-9, true)
	eq(math.abs(StatsRules.fistTolerance(Config, all) - 0.25) < 1e-6, true)
	eq(StatsRules.flameHalfAngle(Config, all), 35)
	eq(StatsRules.walkSpeed(Config, StatsRules.read({ speed = 1e9 })) < 23, true, "never past level 5")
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
test("flame: two seconds to charge, seven of fire, then the trigger has to be let go", function()
	local h = flame()
	h.pull(10)
	eq(h.f.state, "Charging")
	h.run(10, 11.95)
	eq(h.f.state, "Charging")
	h.run(12, 12.05)
	eq(h.f.state, "Firing")
	eq(h.f.fireEndsAt, 19)
	h.run(12.1, 18.95)
	eq(h.f.state, "Firing")
	h.run(19, 19.05)
	eq(h.f.state, "Spent")
	h.run(19.1, 40)
	eq(h.f.state, "Spent", "holding on never lights it again")
	eq(h.f.burst, 1)
	h.drop(40)
	eq(h.f.state, "Ready")
	h.pull(40.1)
	eq(h.f.state, "Charging", "at once, with a whole new charge")
	eq(h.f.chargeEndsAt, 42.1)
end)
test("flame: letting go early, and no saving up charge", function()
	local h = flame()
	h.pull(0)
	h.run(0, 1.9)
	h.drop(1.9)
	eq(h.f.state, "Ready")
	h.pull(2)
	eq(h.f.chargeEndsAt, 4, "starts from nothing")
	h.run(2, 5)
	eq(h.f.state, "Firing")
	h.drop(5)
	eq(h.f.state, "Ready", "goes out at once")
	h.pull(5.05)
	eq(h.f.state, "Charging", "the next one still needs its two seconds")
	eq(h.f.fireEndsAt, 5.05 + 9)
end)
test("flame: a slow server makes neither the charge nor the fire longer", function()
	local h = flame()
	h.pull(0)
	h.f.heardAt = 100
	FlameRules.step(Config, h.f, 2.4)
	eq(h.f.state, "Firing")
	eq(h.f.fireEndsAt, 9)
	FlameRules.step(Config, h.f, 9.3)
	eq(h.f.state, "Spent")
	local g = flame()
	g.pull(0)
	g.f.heardAt = 100
	FlameRules.step(Config, g.f, 30)
	eq(g.f.state, "Spent", "straight past the end")
end)
test("flame: a lost release still counts when the trigger is pulled again", function()
	local h = flame()
	h.pull(0)
	h.run(0, 9.05)
	eq(h.f.state, "Spent")
	h.pull(9.1)
	eq(h.f.state, "Charging")
	eq(h.f.chargeEndsAt, 11.1)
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
	eq(inside(0, 0, -20), true)
	eq(inside(0, 0, -20.1), false, "too far")
	eq(inside(5.7, 0, -10), true, "just inside thirty degrees")
	eq(inside(5.9, 0, -10), false, "just outside")
	eq(inside(0, 0, 5), false, "behind")
	eq(FlameRules.expose(nil, 0.05, 0.13), 0.05)
	eq(FlameRules.expose(0.2, 9, 0.13), 0.33, "a frozen server cannot tag in one step")
end)
test("the flame's bar says one thing at a time, from the server's own times", function()
	local function look(state, now)
		return ChargeRules.look(Config, state, 12, 19, now)
	end
	eq(look(nil, 0).text, "HOLD TO CHARGE")
	eq(look("Ready", 11).text, "HOLD TO CHARGE")
	eq(look("Charging", 11).text, "CHARGING")
	eq(look("Charging", 11).fill, 0.5)
	eq(look("Charging", 12.5).state, "Firing", "does not wait for a late message")
	eq(look("Firing", 12).fill, 1)
	eq(look("Firing", 15.5).text, "FIRE  3.5s")
	eq(look("Firing", 15.5).fill, 0.5)
	eq(look("Firing", 19.2).text, "RELEASE TO RECHARGE")
	eq(look("Spent", 25).text, "RELEASE TO RECHARGE")
end)
test("only furniture on the list burns, once, and is gone on time", function()
	eq(BurnRules.allowed("sofa", "P12"), true)
	for _, case in
		{
			{ "sofa", nil },
			{ "sofa", "W12" },
			{ "sofa", "P" },
			{ "pillar", "P3" },
			{ "fireplace", "P3" },
			{ "boiler", "P3" },
			{ "bathtub", "P3" },
			{ "Wall", "P3" },
			{ nil, "P3" },
		}
	do
		eq(BurnRules.allowed(case[1], case[2]), false, tostring(case[1]))
	end
	local burns = {}
	eq(BurnRules.ignite(burns, "P1", 10, 2.5), true)
	eq(BurnRules.ignite(burns, "P1", 11, 2.5), false, "already alight")
	eq(burns.P1, 12.5, "and not started over")
	eq(#BurnRules.due(burns, 12.4), 0)
	eq(#BurnRules.due(burns, 12.5), 1)
	eq(#BurnRules.due(burns, 99), 0, "once")
end)
test("in every house, what may burn is furniture and nothing the house stands on", function()
	for players = 3, 5 do
		local layout = MapLayout.build(RoundRules.variantFor(players))
		local burnable, groups = 0, {}
		for _, box in layout.boxes do
			if BurnRules.allowed(box.prefab, box.group) then
				burnable += 1
				groups[box.group] = true
			end
		end
		for _, box in layout.boxes do
			if box.group and groups[box.group] then
				eq(BurnRules.allowed(box.prefab, box.group), true, "every part of a piece agrees")
			end
		end
		eq(burnable > 20, true)
	end
end)
test("bots: a ProBot is better on every count, and still human", function()
	local n, p = BotSkill.Normal, BotSkill.Pro
	for _, key in { "react", "decide", "cone" } do
		eq(p[key][1] < n[key][1] and p[key][2] < n[key][2], true, key)
	end
	eq(n.react[1] >= 0.5, true)
	eq(p.react[1] >= 0.2, true)
	eq(p.cone[1] > 0, true)
end)
test("bots: aim stays in its cone and differs every time", function()
	local seen, count = {}, 0
	for size = 0, 10 do
		for side = 0, 9 do
			local x, y, z = BotSkill.aim(0, 0, -5, 12, size / 10, side / 10)
			eq(math.abs(math.sqrt(x * x + y * y + z * z) - 1) < 1e-6, true)
			eq(-z >= math.cos(math.rad(12)) - 1e-6, true)
			local key = string.format("%.4f %.4f", x, y)
			if not seen[key] then
				seen[key] = true
				count += 1
			end
		end
	end
	eq(count > 50, true, count)
end)
test("bots: turning takes the short way and never more than allowed", function()
	eq(math.abs(BotSkill.turn(3, -3, 0.1) - 3.1) < 1e-9, true, "across the seam")
	eq(math.abs(BotSkill.turn(0, 1, 0.25) - 0.25) < 1e-9, true)
	eq(math.abs(BotSkill.turn(0, 0.1, 0.25) - 0.1) < 1e-9, true)
end)
test("bots: every preset and ability is a real one that fits together", function()
	local names = {}
	for _, preset in BotSkill.PRESETS do
		names[preset.name] = true
		eq(Catalog.find("weapon", preset.weapon) ~= nil, true, preset.weapon)
		eq(Catalog.find("circle", preset.circle) ~= nil, true, preset.circle)
		eq(Catalog.find("ability", preset.ability) ~= nil, true, preset.ability)
	end
	eq(names.Pressure and names.Pursuit and names.Balanced, true)
	for _, taunt in BotSkill.TAUNTS do
		eq(Catalog.find("taunt", taunt) ~= nil, true, taunt)
	end
	for roll = 0, 1, 0.05 do
		eq(BotSkill.preset(roll) ~= nil and BotSkill.taunt(roll) ~= nil, true)
	end
end)
test("bots: an ability is for getting away, not for its own sake", function()
	local function act(changes)
		local facts = {
			taunt = "Dash",
			ready = true,
			sees = true,
			distance = 10,
			away = 1,
			blocked = false,
			punches = 0,
			roll = 0.9,
		}
		for key, value in changes do
			facts[key] = value
		end
		return BotSkill.escape(facts)
	end
	eq(act({}), "Burst")
	eq(act({ sees = false }), nil)
	eq(act({ away = -1 }), nil, "not into its arms")
	eq(act({ ready = false }), nil)
	eq(act({ distance = 40 }), nil)
	eq(act({ taunt = "Flashbang" }), "Flash")
	eq(act({ taunt = "ShoutSlap", punches = 1, distance = 3 }), "Punch")
	eq(act({ taunt = "ShoutSlap" }), nil)
	eq(act({ taunt = "ShoutSlap", blocked = true }), "Scream")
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

-- ---------------------------------------------------------------- V5

test("V5 numbers match the specification", function()
	for key, value in
		{
			BeastHealth = 10,
			PunchesEach = 5,
			ScreamSpeed = 2,
			ScreamSeconds = 4,
			ScreamRevealSeconds = 3,
			ScreamCooldownSeconds = 20,
			InjectorHits = 3,
			AlertRevealSeconds = 3,
			AlertCooldownSeconds = 5,
			ArmSeconds = 15,
			AngelSpeed = 23,
			ProtectSeconds = 5,
			ProtectCooldownSeconds = 35,
			SkullWidth = 1.1,
			DuelSeconds = 180,
		}
	do
		eq((Config :: any)[key], value, key)
	end
	eq(Config.AngelSpeed * Config.AngelWalk, 368)
end)
test("knockout: 5+4+1 wins at once, and nobody lands a sixth", function()
	local w = world()
	w.toHunt(5)
	local id = w.machine.roundId
	for hider, lands in { [2] = 5, [3] = 4 } do
		for _ = 1, lands do
			eq(w.machine:punch(id, hider), true)
		end
	end
	eq(w.machine:punch(id, 2), false, "a sixth")
	eq(w.machine.participants[2].punches, 5, "and it is not counted")
	eq(w.machine.beastHealth, 1)
	eq(w.machine.phase, "HuntPhase")
	eq(w.machine:punch(id, 5), true)
	eq(w.machine.summary.outcome, "HidersSurvive")
	eq(w.machine.summary.knockout, true)
	eq(w.winners(), "2,3,4,5")
	eq(w.machine:punch(id, 5), false, "after the end")
	eq(w.tag(2), false, "a tag after the knockout")
	eq(w.count("ended"), 1)
	eq(#w.awards, 1)
end)
test("knockout: one puncher stops at 5, and the clock decides", function()
	local w = world()
	w.toHunt(5)
	for _ = 1, 9 do
		w.machine:punch(w.machine.roundId, 2)
	end
	eq(w.machine.beastHealth, 5)
	w.advance(180)
	eq(w.machine.summary.outcome, "HidersSurvive")
	eq(w.machine.summary.knockout, false)
end)
test("punch: late, stale, tagged or wrong role does nothing; a new round starts at full health", function()
	local w = world()
	w.toHide(3)
	eq(w.machine:punch(w.machine.roundId, 2), false, "hide phase")
	w.advance(20)
	local id = w.machine.roundId
	eq(w.machine:punch("old", 2), false, "stale round")
	eq(w.machine:punch(id, 1), false, "the Beast itself")
	eq(w.machine:punch(id, 99), false, "outsider")
	eq(w.machine:punch(id, 2), true)
	w.tag(2)
	eq(w.machine:punch(id, 2), false, "tagged")
	w.time = w.machine.deadline
	eq(w.machine:punch(id, 3), false, "at the deadline")
	eq(w.machine.beastHealth, 9)
	w.machine:step()
	w.advance(8)
	w.toHunt(3)
	eq(w.machine.beastHealth, 10)
	eq(w.machine.participants[2].punches, 0)
end)
test("Mini: one seat for the whole round, even after its holder leaves", function()
	local w = world()
	w.toHunt(5)
	local id = w.machine.roundId
	eq(w.machine:convert(id, 2), true)
	eq(w.machine.participants[2].role, "Mini")
	eq(w.machine.participants[2].cause, "Conversion")
	eq(w.machine.participants[2].revision, 2)
	eq(w.count("role:2:Mini"), 1)
	eq(w.machine:convert(id, 3), false, "seat taken")
	eq(w.tag(2), false, "the Beast cannot tag its Mini")
	eq(w.machine:punch(id, 2), false)
	w.machine:playerLeft(2)
	eq(w.machine:convert(id, 3), false, "seat still used up")
	eq(w.machine.phase, "HuntPhase")
	w.tag(3)
	w.tag(4)
	w.tag(5)
	eq(w.machine.summary.outcome, "SeekerWins", "the conversion still counts for the sweep")
	eq(w.machine.summary.tags, 3)
	eq(w.machine.summary.conversions, 1)
	eq(w.winners(), "1", "a Mini who left wins nothing")
end)
test("Mini: wins with the Beast, loses to time and to a knockout", function()
	local w = world()
	w.toHunt(3)
	w.machine:convert(w.machine.roundId, 2)
	w.tag(3)
	eq(w.winners(), "1,2")
	w = world()
	w.toHunt(3)
	w.machine:convert(w.machine.roundId, 2)
	w.advance(180)
	eq(w.winners(), "3")
	w = world()
	w.toHunt(5)
	w.machine.beastHealth = 1
	w.machine:convert(w.machine.roundId, 2)
	w.machine:punch(w.machine.roundId, 3)
	eq(w.winners(), "3,4,5")
end)
test("Mini: converting the last Hider ends it, but never as a clean sweep after a forfeit", function()
	local w = world()
	w.toHunt(3)
	w.tag(2)
	w.machine:convert(w.machine.roundId, 3)
	eq(w.machine.summary.outcome, "SeekerWins")
	eq(w.winners(), "1,3")
	w = world()
	w.toHunt(3)
	w.machine:playerLeft(2)
	w.machine:convert(w.machine.roundId, 3)
	eq(w.machine.summary.outcome, "NoContest")
	eq(w.winners(), "")
end)
test("Angel: a tag in the window transforms, counts as a tag and shares the Hiders' result", function()
	local w = world()
	w.toHunt(4)
	w.verdicts[2] = "Angel"
	eq(w.tag(2), true)
	eq(w.machine.participants[2].role, "Angel")
	eq(w.machine.participants[2].status, "Active")
	eq(w.count("role:2:Angel"), 1)
	eq(w.count("out:2:Eliminated"), 0)
	eq(w.tag(2), false, "once only")
	eq(#w.machine:activeHiders(), 2)
	w.advance(180)
	eq(w.machine.summary.tags, 1)
	eq(w.winners(), "2,3,4")
end)
test("Angel: the last Hider becoming one ends the round for the Beast", function()
	local w = world()
	w.toHunt(3)
	w.verdicts = { [2] = "Angel", [3] = "Angel" }
	eq(#w.machine:tagMany(w.machine.roundId, 1, { 2, 3 }), 2)
	eq(w.machine.summary.outcome, "SeekerWins")
	eq(w.winners(), "1")
end)
test("Angel: leaving, resetting or falling never makes one", function()
	for _, method in { "playerLeft", "playerDied" } do
		local w = world()
		w.toHunt(4)
		w.verdicts[2] = "Angel"
		w.machine[method](w.machine, 2)
		eq(w.machine.participants[2].role, "Hider")
		eq(w.machine.participants[2].status, "Forfeited")
	end
end)
test("shield: a sweep takes everyone but the protected one, who can be hit afterwards", function()
	local w = world()
	w.toHunt(4)
	w.verdicts[3] = "Protected"
	eq(table.concat(w.machine:tagMany(w.machine.roundId, 1, { 2, 3, 4 }), ","), "2,4")
	eq(w.machine.phase, "HuntPhase")
	eq(w.machine.participants[3].status, "Active")
	w.verdicts[3] = nil
	eq(w.tag(3), true)
end)
test("verdict: windows are open at the start and shut exactly at the end", function()
	eq(TauntRules.verdict(14.999, nil, 15), "Angel")
	eq(TauntRules.verdict(15, nil, 15), "Eliminated")
	eq(TauntRules.verdict(4.999, 5, 15), "Protected", "the shield comes first")
	eq(TauntRules.verdict(5, 5, 15), "Angel")
	eq(TauntRules.verdict(5, 5, nil), "Eliminated")
	eq(TauntRules.verdict(5, nil, nil), "Eliminated")
end)

-- Everything one person takes home from a round, as a saved profile.
local function settle(w, id, profile)
	for _, batch in w.awards do
		for _, item in batch.list do
			if item.id == id then
				return ProfileRules.award(profile, {
					roundId = batch.roundId,
					amount = item.amount,
					candidate = item.candidate,
					bonus = item.bonus,
					wild = item.wild,
					completedAt = 100,
				}, {}, 100)
			end
		end
	end
	return profile
end
local function streak(profile)
	return `{profile.challenges.wild.state} {profile.challenges.wild.streak}`
end
test("settlement: every line of the worked ledger", function()
	local function play(options)
		local w = world(if options.beast then 2 else 1)
		w.perks[2] = { king = options.king ~= false, wild = 1 }
		w.drawn = ({ 1, 61, 86, 95, 100 })[options.wheel or 1]
		w.rare = if options.skin == "Ice" then 1 elseif options.skin == "Electric" then 3 else 200
		w.mode = options.mode or "Qualifying"
		w.machine.completed.Qualifying = if options.wheel then 2 else 0
		w.toHunt(4)
		if options.setup then
			options.setup(w)
		end
		if options.hidersWin then
			w.time = w.machine.deadline
			w.machine:step()
		elseif not options.abort then
			for id = 1, 4 do
				w.verdicts[id] = nil
				w.tag(id)
			end
		else
			w.machine:playerLeft(1)
		end
		local before = ProfileRules.activateWild(ProfileRules.fresh())
		return settle(w, 2, before)
	end
	local function row(label, options, lifetime, trophies, wild)
		local p = play(options)
		eq(p.lifetimeWins, lifetime, `{label}: lifetime`)
		eq(p.trophies, trophies, `{label}: trophies`)
		eq(streak(p), wild, `{label}: wild`)
		if options.skin then
			eq(Collection.count(p.copies, options.skin), 1, `{label}: skin`)
		end
	end
	local function mini(w)
		w.machine:convert(w.machine.roundId, 2)
	end
	local function angel(w)
		w.verdicts[2] = "Angel"
		w.tag(2)
	end
	local function found(w)
		w.tag(2)
	end
	row("living, 1x", { hidersWin = true }, 1, 2, "Active 1")
	row("living, 5x, Ice", { hidersWin = true, wheel = 5, skin = "Ice" }, 5, 1, "Active 1")
	row("living, 5x", { hidersWin = true, wheel = 5 }, 5, 6, "Active 1")
	row("found, stays, 3x", { hidersWin = true, wheel = 3, setup = found }, 0, 1, "Failed 0")
	row("Mini, Beast wins, 2x", { wheel = 2, setup = mini }, 2, 3, "Active 1")
	row("Mini, Hiders win, 4x", { hidersWin = true, wheel = 4, setup = mini }, 0, 1, "Failed 0")
	row(
		"Angel, Hiders win, 3x, Electric",
		{ hidersWin = true, wheel = 3, skin = "Electric", setup = angel },
		3,
		1,
		"Active 1"
	)
	row("Angel, Beast wins", { setup = angel }, 0, 1, "Failed 0")
	row("Beast, wins, 4x", { beast = true, wheel = 4 }, 4, 4, "Active 1")
	row(
		"no perk, 5x, Electric",
		{ king = false, hidersWin = true, wheel = 5, skin = "Electric" },
		5,
		0,
		"Active 1"
	)
	row("practice", { mode = "Practice", hidersWin = true }, 0, 0, "Active 0")
	row("abort", { abort = true }, 0, 0, "Active 0")
end)
test("settlement: losers draw nothing, and a known skin is not lost to the bonus", function()
	local w = world()
	w.perks = { [2] = { king = true }, [3] = { king = true } }
	w.toHunt(3)
	w.tag(2)
	w.advance(180)
	eq(w.rareDraws, 1)
	eq(#w.awards[1].list, 2, "the winner and one bonus")
	w = world()
	w.toHunt(3)
	w.tag(2)
	w.advance(180)
	eq(#w.awards[1].list, 1, "a loser without perks is not written at all")
end)
test("settlement: a replayed round pays, counts and resets once", function()
	local p = ProfileRules.activateWild(ProfileRules.fresh())
	local item = {
		roundId = "r1",
		amount = 1,
		candidate = "Trophies",
		bonus = 1,
		wild = { attempt = 1, decision = "Win" },
		completedAt = 100,
	}
	for _ = 1, 4 do
		p = ProfileRules.award(p, item, {}, 100)
	end
	eq(p.trophies, 2)
	eq(p.lifetimeWins, 1)
	eq(streak(p), "Active 1")
	eq(p.awardReceipts.r1.bonus, 1)
	p = ProfileRules.read(p)
	eq(streak(ProfileRules.award(p, item, {}, 100)), "Active 1", "after a reload")
end)
test("quit: fails Call of the Wild once, but not for a shutdown, practice or someone else", function()
	local function quitting(change)
		local w = world()
		w.perks[2] = { wild = 4, king = true }
		if change then
			change(w)
		end
		w.toHunt(4)
		return w
	end
	local w = quitting()
	w.machine:playerLeft(2)
	w.machine:playerLeft(2)
	eq(table.concat(w.quits, " "), "2:4")
	w.advance(180)
	for _, item in w.awards[1].list do
		eq(item.id ~= 2, true, "no bonus for a quitter")
	end
	w = quitting()
	w.tag(2)
	w.machine:playerDied(2)
	eq(#w.quits, 0, "resetting in the lobby after being found")
	w.machine:playerLeft(2)
	eq(#w.quits, 1, "leaving the game before the end")
	w = quitting()
	w.verdicts[2] = "Angel"
	w.tag(2)
	w.machine:playerDied(2)
	eq(#w.quits, 1, "an Angel who resets")
	eq(w.machine.participants[2].cause, "Tag")
	w = quitting(function(it)
		it.closing = true
	end)
	w.machine:playerLeft(2)
	eq(#w.quits, 0, "shutdown")
	w = quitting(function(it)
		it.mode = "Practice"
	end)
	w.machine:playerLeft(2)
	eq(#w.quits, 0, "practice")
	w = quitting()
	w.machine:playerLeft(3)
	eq(#w.quits, 0, "someone else")
	w = world(2)
	w.perks[2] = { wild = 1 }
	w.toHunt(3)
	w.machine:playerLeft(2)
	eq(#w.quits, 1, "a Beast who leaves")
end)
test("Call of the Wild: only when started, three in a row, and a loss needs a restart", function()
	local function go(profile, attempt, decision)
		local copy = table.clone(profile)
		copy.challenges = ChallengeRules.settle(profile.challenges, attempt, decision)
		return copy
	end
	local p = ProfileRules.fresh()
	eq(streak(go(p, 0, "Win")), "Idle 0", "never by itself")
	p = ProfileRules.activateWild(p)
	eq(ProfileRules.activateWild(p), nil, "already running")
	eq(streak(go(p, 0, "Win")), "Active 0", "a round locked before it started")
	p = go(go(p, 1, "Win"), 1, "Win")
	p = ProfileRules.read(p)
	eq(streak(p), "Active 2", "kept over a rejoin")
	local lost = go(p, 1, "Loss")
	eq(streak(lost), "Failed 0")
	eq(streak(go(lost, 1, "Win")), "Failed 0", "needs a restart")
	local again = ProfileRules.activateWild(lost)
	eq(again.challenges.wild.attempt, 2)
	eq(streak(go(again, 1, "Quit")), "Active 0", "a late result from the first try")
	p = go(p, 1, "Win")
	eq(streak(p), "Complete 3")
	eq(ChallengeRules.hasSkull(p.challenges), true)
	eq(streak(go(p, 1, "Loss")), "Complete 3")
	eq(ProfileRules.activateWild(p), nil)
	eq(streak(ProfileRules.read(p)), "Complete 3")
end)
test("King's Challenge: one flag however often it is beaten", function()
	local p = ProfileRules.beatKing(ProfileRules.beatKing(ProfileRules.fresh()))
	eq(p.challenges.king, true)
	eq(p.trophies, 0)
	eq(p.lifetimeWins, 0)
	eq(ProfileRules.read(p).challenges.king, true)
	eq(ProfileRules.fresh().challenges.king, false, "nothing shared between profiles")
end)
test("Taunt Roles: 5, 10 and 40 trophies, once each, all three for 55", function()
	for id, price in { ShoutSlap = 5, Angel = 10, Extractor = 40 } do
		local p = ProfileRules.fresh()
		p.lifetimeWins, p.trophies = 60, price - 1
		local none, why = ProfileRules.buy(p, id, "op", 1)
		eq(none, nil)
		eq(why, "Insufficient")
		p.trophies = price
		local bought = ProfileRules.buy(p, id, "op", 1)
		eq(bought.trophies, 0)
		eq(bought.lifetimeWins, 60)
		eq(ProfileRules.buy(bought, id, "op", 1).trophies, 0, "same operation")
		eq(select(2, ProfileRules.buy(bought, id, "op2", 1)), "Owned")
		eq(ProfileRules.read(bought).ownedTaunts[id], true)
	end
	local p = ProfileRules.fresh()
	p.trophies = 55
	for index, id in { "Extractor", "ShoutSlap", "Angel" } do
		p = ProfileRules.buy(p, id, `op{index}`, 1)
	end
	eq(p.trophies, 0)
	eq(select(2, ProfileRules.buy(ProfileRules.fresh(), "NoTaunt", "op", 1)), "Invalid")
end)
test("Taunt Roles: one at a time, only what is owned, and a preview grants nothing", function()
	local p = ProfileRules.fresh()
	eq(ProfileRules.prefer(p, "taunt", "Angel", ProfileRules.owned(p, {}, false)), nil)
	p.trophies = 15
	p = ProfileRules.buy(ProfileRules.buy(p, "Angel", "a", 1), "ShoutSlap", "b", 1)
	local owned = ProfileRules.owned(p, {}, false)
	p = ProfileRules.prefer(p, "taunt", "Angel", owned)
	eq(p.preferences.taunt, "Angel")
	p = ProfileRules.prefer(p, "taunt", "ShoutSlap", owned)
	eq(ProfileRules.read(p).preferences.taunt, "ShoutSlap")
	eq(ProfileRules.prefer(p, "taunt", "NoTaunt", owned).preferences.taunt, "NoTaunt")
	eq(ProfileRules.prefer(p, "weapon", "Angel", owned), nil, "wrong slot")
	eq(Catalog.isOwned("taunt", "Extractor", ProfileRules.owned(p, {}, true)), true, "preview")
	eq(p.ownedTaunts.Extractor, nil)
end)
test("profile: V4 saves become V6 with everything kept and nothing granted", function()
	local old = {
		schemaVersion = 4,
		lifetimeWins = 40,
		trophies = 7,
		hunterStats = { speed = 2, visibility = 0, hitbox = 5 },
		ownedWeapons = { Flamethrower = true },
		ownedEarnedSkins = { Fire = true, Ice = true },
		preferences = { weapon = "Flamethrower", circle = "Freeze", ability = "Wallbreaker", skin = "Ice" },
		awardReceipts = {
			r1 = { amount = 3, trophies = 0, completedAt = 100, candidate = "Ice", skin = "Ice" },
		},
		purchaseReceipts = { op = { item = "Fire" } },
	}
	local p = ProfileRules.read(old)
	eq(p.schemaVersion, 6)
	eq(p.migratedFromVersion, 4)
	eq(p.lifetimeWins, 40)
	eq(p.trophies, 7)
	eq(p.hunterStats.hitbox, 5)
	eq(p.ownedWeapons.Flamethrower, true)
	eq(Collection.count(p.copies, "Ice"), 1)
	eq(p.preferences.gem, "GemFreeze", "the matching gemstone, once")
	eq(p.preferences.skin, "Ice")
	eq(p.preferences.taunt, "NoTaunt")
	eq(next(p.ownedTaunts), nil)
	eq(p.challenges.wild.state, "Idle")
	eq(p.challenges.king, false)
	eq(p.awardReceipts.r1.skin, "Ice")
	eq(p.purchaseReceipts.op.item, "Fire")
	local twice = ProfileRules.read(p)
	eq(twice.trophies, 7)
	eq(twice.migratedFromVersion, 4)
	eq(old.schemaVersion, 4, "the stored value is not touched")
	eq(ProfileRules.read({ schemaVersion = 5, lifetimeWins = 1 }), nil, "damaged V5")
	local odd = ProfileRules.read({
		schemaVersion = 5,
		lifetimeWins = 1,
		trophies = 1,
		ownedTaunts = "x",
		challenges = { king = "yes", wild = { state = "Active", streak = 99, attempt = -4 } },
	})
	eq(odd.challenges.king, false)
	eq(odd.challenges.wild.streak, 2, "never complete by accident")
end)
test("punch: reach, arc, height and Skull", function()
	local hits = function(x, z, y, width)
		return TauntRules.punchReaches(Config, x, y or 0, z, 0, -1, width or 1)
	end
	eq(hits(0, -5), true)
	eq(hits(0, -5.01), false, "too far")
	eq(hits(0, 3), false, "behind")
	eq(hits(3, -3), true, "at forty-five degrees")
	eq(hits(3.2, -3), false, "past it")
	eq(hits(3.2, -3, 0, 1.1), true, "with Skull")
	eq(hits(3.4, -3, 0, 1.1), false, "not that far")
	eq(hits(0, -5.01, 0, 1.1), false, "Skull adds no reach")
	eq(hits(0, -2, 8), false, "another floor")
end)
test("V10 punch: finds the Beast by itself, close by and on this floor only", function()
	for degrees = 0, 345, 15 do
		local x, z = math.sin(math.rad(degrees)), math.cos(math.rad(degrees))
		eq(TauntRules.punchTouches(Config, x * 4.99, 0, z * 4.99), true, `{degrees}`)
		eq(TauntRules.punchTouches(Config, x * 5.01, 0, z * 5.01), false, `{degrees}, too far`)
	end
	eq(TauntRules.punchTouches(Config, 0, 4.5, 1), true)
	eq(TauntRules.punchTouches(Config, 0, 4.6, 1), false, "above")
	eq(TauntRules.punchTouches(Config, 0, -16, 0), false, "the floor below")
end)
test("V10 angel: one tap one change, and the two speeds are what they were", function()
	eq(FlightRules.toggle("NORMAL"), "SLOW")
	eq(FlightRules.toggle("SLOW"), "NORMAL")
	eq(FlightRules.speed(Config, 1e9, true, false, 0.1), 368)
	eq(math.abs(FlightRules.speed(Config, 1e9, true, true, 0.1) - 29.44) < 1e-9, true)
	eq(FlightRules.speed(Config, 300, false, true, 0.1), 0)
end)
local HOUSES = { "Compact", "Medium", "LargerMedium" }
test("V10 angel: no way out of any house, at any speed, in any direction", function()
	local body, camera = FlightRules.BODY, FlightRules.CAMERA
	local seed = 7
	local function random()
		seed = (seed * 16807) % 2147483647
		return seed / 2147483647
	end
	for _, id in HOUSES do
		local layout = MapLayout.build(id)
		for _, room in layout.rooms do
			if room.sealed then
				eq(FlightRules.inside(layout, 0, 5, 144, camera), false, "the sealed room")
				continue
			end
			local x, y, z = (room.x0 + room.x1) / 2, room.y + 6, (room.z0 + room.z1) / 2
			eq(FlightRules.inside(layout, x, y, z, body), true, `{id} {room.id}`)
			for step = 1, 60 do
				-- Up to a third of a second at full speed in one go: forty studs a frame at three frames a second.
				local dx, dy, dz = random() * 240 - 120, random() * 240 - 120, random() * 240 - 120
				if step % 3 == 0 then
					dy = 0
				end
				x, y, z = FlightRules.travel(layout, x, y, z, dx, dy, dz, body)
				eq(FlightRules.inside(layout, x, y, z, body), true, `{id} {room.id} after {step}`)
				-- And the camera behind it, at any zoom.
				local cx, cy, cz = (random() - 0.5) * 24, (random() - 0.5) * 24, (random() - 0.5) * 24
				local share = FlightRules.view(layout, x, y, z, cx, cy, cz, camera)
				eq(
					FlightRules.inside(layout, x + cx * share, y + cy * share, z + cz * share, camera),
					true,
					`{id} camera`
				)
			end
		end
	end
end)
test("V10 angel: every room can be reached from every other, stairs or not", function()
	for _, id in HOUSES do
		local layout = MapLayout.build(id)
		for _, from in layout.rooms do
			for _, to in layout.rooms do
				if not from.sealed and not to.sealed then
					local x, y, z = (from.x0 + from.x1) / 2, from.y + 6, (from.z0 + from.z1) / 2
					local tx, ty, tz = (to.x0 + to.x1) / 2, to.y + 6, (to.z0 + to.z1) / 2
					-- By way of the cross hall in the middle, which every wing touches.
					x, y, z = FlightRules.travel(layout, x, y, z, 0, 0, -z, FlightRules.BODY)
					x, y, z = FlightRules.travel(layout, x, y, z, 0, ty - y, 0, FlightRules.BODY)
					x, y, z = FlightRules.travel(layout, x, y, z, tx - x, 0, 0, FlightRules.BODY)
					x, y, z = FlightRules.travel(layout, x, y, z, 0, ty - y, tz - z, FlightRules.BODY)
					local reached = math.abs(x - tx) + math.abs(y - ty) + math.abs(z - tz) < 0.1
					eq(reached, true, `{id}: {from.id} to {to.id}, {x} {y} {z}`)
				end
			end
		end
	end
end)
test("V10 angel: slides along a wall, and is put back from anywhere", function()
	local layout = MapLayout.build("Compact")
	local body = FlightRules.BODY
	local x, _, z = FlightRules.travel(layout, 0, 6, 0, 500, 0, 3, body)
	eq(math.abs(x - 39.5) < 0.1 and math.abs(z - 3) < 0.1, true, `{x} {z}`)
	for _, at in { { 0, 400, 0 }, { 0, -90, 0 }, { 900, 5, 900 }, { 0, 5, 144 }, { 41.9, 5, 31.9 } } do
		local bx, by, bz = FlightRules.nearest(layout, at[1], at[2], at[3], body)
		eq(bx ~= nil and FlightRules.inside(layout, bx, by :: any, bz :: any, body), true)
	end
	-- A place already allowed is left exactly alone: no shaking against a wall.
	local ax, ay, az = FlightRules.nearest(layout, x, 6, z, body)
	eq(ax == x and ay == 6 and az == z, true)
end)
test("V10 house: the shell is whole, and nothing in it can be broken or burnt", function()
	for _, id in HOUSES do
		local layout = MapLayout.build(id)
		local shells = 0
		for _, box in layout.boxes do
			if box.shell then
				shells += 1
				eq(box.group, nil, "breakable")
				eq(BurnRules.allowed(box.prefab, box.group), false)
			elseif box.kind == "wall" and not box.group then
				-- Anything else that cannot be broken stands inside.
				eq(MapLayout.roomAt(layout, box.x, box.y - box.sy / 2 + 1, box.z) ~= nil, true, id)
			end
		end
		eq(shells > 10, true, `{id} {shells}`)
		-- Straight out from every room: a shell wall within the house's own edge, both ways and at head height.
		for _, room in layout.rooms do
			if not room.sealed then
				local cx, cz = (room.x0 + room.x1) / 2, (room.z0 + room.z1) / 2
				for _, way in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
					local met = false
					for _, box in layout.boxes do
						if box.shell and box.kind == "wall" and math.abs(box.y - room.y - 7.5) < 8 then
							local along = (box.x - cx) * way[1] + (box.z - cz) * way[2]
							local across = if way[1] ~= 0 then math.abs(box.z - cz) else math.abs(box.x - cx)
							local half = if way[1] ~= 0 then box.sz / 2 else box.sx / 2
							met = met or along > 0 and across <= half
						end
					end
					eq(met, true, `{id} {room.id} {way[1]} {way[2]}`)
				end
			end
		end
	end
end)
test("syringe: aim, one launch per aim, recovery, and never out of throws", function()
	local g = TauntRules.injector()
	eq(TauntRules.injectorFire(Config, g, 0, 0), false, "not aiming")
	eq(TauntRules.injectorAim(Config, g, 0), true)
	eq(TauntRules.injectorAim(Config, g, 0.1), false, "already aiming")
	eq(TauntRules.injectorFire(Config, g, 1, g.session - 1), false, "an old aim")
	eq(TauntRules.injectorFire(Config, g, 1, g.session), true)
	eq(TauntRules.injectorFire(Config, g, 1, g.session), false, "twice")
	eq(TauntRules.injectorAim(Config, g, 1.8), false, "recovering")
	eq(TauntRules.injectorAim(Config, g, 1.9), true)
	TauntRules.injectorCancel(g)
	eq(g.state, "Stowed")
	eq(TauntRules.injectorAim(Config, g, 1.95), true, "cancelling costs nothing")
	eq(
		TauntRules.injectorFire(Config, g, 1.95 + Config.InjectorAimSeconds, g.session),
		false,
		"forgotten aim"
	)
	local now = 100
	for _ = 1, 25 do
		eq(TauntRules.injectorAim(Config, g, now), true)
		eq(TauntRules.injectorFire(Config, g, now, g.session), true)
		now += Config.InjectorRecoverySeconds
	end
end)
test("syringe: falls as it flies, and stops at its time or its range", function()
	local _, y = TauntRules.flight(Config, 0, 5, 0, 0, 0, -1, 0.35)
	eq(math.abs((5 - y) - 3.92) < 0.01, true, "about four studs by 0.35 s")
	eq(math.abs(TauntRules.flightTime(Config, 0, -1) - 36 / 54) < 1e-9, true, "range first")
	eq(TauntRules.flightTime(Config, 0, -0.5), 0.85, "time first")
	local _, _, z = TauntRules.flight(Config, 0, 0, 0, 0, 0, -1, TauntRules.flightTime(Config, 0, -1))
	eq(math.abs(z + 36) < 1e-9, true)
	local x, up, forward = TauntRules.clampPitch(0, 0.99, -0.141, 60)
	eq(math.abs(up - math.sin(math.rad(60))) < 1e-9, true)
	eq(math.abs(x * x + up * up + forward * forward - 1) < 1e-9, true, "still a direction")
end)
test("syringe: two on one tick go by touch, then by throw", function()
	eq(TauntRules.earlier(1, 9, 2, 3), true)
	eq(TauntRules.earlier(2, 3, 2, 9), true)
	eq(TauntRules.earlier(2, 9, 2, 3), false)
end)
test("alert and protect: the nearest inside, and ties keep the roster's order", function()
	local list = { { key = "a", distance = 9 }, { key = "b", distance = 4 }, { key = "c", distance = 4 } }
	eq(TauntRules.nearest(list, 18), "b")
	eq(TauntRules.nearest(list, 3), nil)
	eq(TauntRules.nearest({ { key = "a", distance = 18 } }, 18), "a", "on the edge")
end)
test("speeds: Scream doubles, Freeze beats it, and the clock keeps running", function()
	local at = function(frozen, breaking, boosted, screaming)
		return MovementRules.speed(Config, 16, frozen, breaking, boosted, screaming)
	end
	eq(at(false, false, false, true), 32)
	eq(at(true, false, false, true), 0)
	eq(at(false, false, false, false), 16)
end)
test("Skull: four studs become 4.4, sideways only", function()
	local half = ContactRules.widen(0, 1.1)
	eq(math.abs(half * 2 - 4.4) < 1e-9, true)
	eq(ContactRules.widen(0.15, 1), 2, "nothing without it")
	local touch = function(x, z, width)
		return ContactRules.touching(
			{ x = 0, y = 0, z = 0, yaw = 0, half = ContactRules.widen(0.15, width) },
			{ x = x, y = 0, z = z, yaw = 0 },
			0.15
		)
	end
	eq(touch(4.14, 0, 1), true)
	eq(touch(4.2, 0, 1), false)
	eq(touch(4.2, 0, 1.1), true)
	eq(touch(4.4, 0, 1.1), false)
	eq(touch(0, -1.16, 1.1), false, "no farther forwards")
	eq(touch(0, -1.14, 1.1), true)
	local wide = TauntRules.widen(30, 1.1)
	eq(math.abs(math.tan(math.rad(wide)) / math.tan(math.rad(30)) - 1.1) < 1e-9, true, "flame")
	eq(math.abs(TauntRules.widen(TauntRules.widen(30, 1), 1) - 30) < 1e-9, true, "never builds up")
end)
test("Beast's seat: a reservation wins with 2, 3 and 4 bots, and a wish to hide is kept", function()
	for bots = 2, 4 do
		local entries = { { human = true, wish = "Beast" } }
		for _ = 1, bots do
			table.insert(entries, { human = false })
		end
		eq(table.concat(SeatRules.pool(entries), ","), "1")
		entries[1].wish = "Hider"
		eq(table.find(SeatRules.pool(entries), 1), nil)
		eq(#SeatRules.pool(entries), bots)
		entries[1].wish = nil
		eq(#SeatRules.pool(entries), bots + 1)
	end
	local people = { { human = true, wish = "Beast" }, { human = true, wish = "Hider" }, { human = true } }
	eq(#SeatRules.pool(people), 3, "wishes count for nothing without bots")
	local mixed = { { human = true, wish = "Hider" }, { human = true }, { human = false } }
	eq(table.concat(SeatRules.pool(mixed), ","), "2,3")
	eq(SeatRules.canReserve(2, nil, "a"), true)
	eq(SeatRules.canReserve(2, "b", "a"), false)
	eq(SeatRules.canReserve(2, "a", "a"), true)
	eq(SeatRules.canReserve(0, nil, "a"), false)
end)
test("bots: they stay 3 to 7 seconds and prefer cover that breaks the view", function()
	eq(BotRules.patience(0), 3)
	eq(BotRules.patience(1), 7)
	local base =
		{ walk = 30, danger = 30, away = 1, hidden = true, exits = 2, otherRoom = true, recent = false }
	local function with(key, value)
		local copy = table.clone(base)
		copy[key] = value
		return BotRules.cover(copy)
	end
	local good = BotRules.cover(base)
	eq(good > with("hidden", false), true)
	eq(good > with("away", -1), true)
	eq(good > with("recent", true), true)
	eq(good > with("exits", 0), true)
end)
test("duel: ten punches however many swings, one shot loses, and time runs out", function()
	local d = DuelRules.new(Config, 0)
	eq(DuelRules.swing(Config, d, 1), false, "countdown")
	eq(DuelRules.shot(d, 1), false)
	eq(DuelRules.step(d, 3), true)
	local now = 3
	for _ = 1, 4 do -- misses
		eq(DuelRules.swing(Config, d, now), true)
		eq(DuelRules.swing(Config, d, now + 0.5), false, "recovering")
		now += Config.PunchRecoverySeconds
	end
	for hit = 1, 10 do
		eq(DuelRules.swing(Config, d, now), true)
		eq(DuelRules.land(d, now), true)
		eq(d.health, 10 - hit)
		now += Config.PunchRecoverySeconds
	end
	eq(d.state, "Won")
	eq(DuelRules.land(d, now), false, "an eleventh")
	eq(DuelRules.shot(d, now), false, "too late")
	d = DuelRules.new(Config, 0)
	DuelRules.step(d, 3)
	eq(DuelRules.shot(d, 4), true)
	eq(d.state, "Lost")
	eq(DuelRules.land(d, 4), false)
	d = DuelRules.new(Config, 0)
	DuelRules.step(d, 3)
	eq(DuelRules.land(d, 183), false, "at the end")
	eq(DuelRules.step(d, 183), true)
	eq(d.state, "Lost")
	d = DuelRules.new(Config, 0)
	DuelRules.cancel(d, "x")
	eq(d.state, "Ended")
end)

-- ---------------------------------------------------------------- Version 6

test("V6 numbers match the specification", function()
	eq(Catalog.find("taunt", "SelfDestruct").trophies, 15)
	eq(Catalog.find("taunt", "Flashbang").trophies, 10)
	eq(Config.BombFuseSeconds, 5)
	eq(Config.BombWarnSeconds, 3)
	eq(Config.BombRadius, 18)
	eq(Config.BombSlow, 0.8)
	eq(Config.BombDamageShare, 0.5)
	eq(Config.FlashFuseSeconds, 2)
	eq(Config.FlashRadius, 26)
	eq(Config.FlashBlackSeconds, 3.5)
	eq(Config.FlashWhiteSeconds, 3)
	eq(Config.HoldFireSeconds, 0.14)
end)
test("V6 roles: 15 and 10 trophies, once each, 25 for both, 80 for all five", function()
	for id, price in { SelfDestruct = 15, Flashbang = 10 } do
		local p = ProfileRules.fresh()
		p.lifetimeWins, p.trophies = 60, price - 1
		local none, why = ProfileRules.buy(p, id, "op", 1)
		eq(none, nil)
		eq(why, "Insufficient")
		eq(p.trophies, price - 1)
		p.trophies = price
		local bought = ProfileRules.buy(p, id, "op", 1)
		eq(bought.trophies, 0)
		eq(bought.lifetimeWins, 60)
		eq(ProfileRules.buy(bought, id, "op", 1).trophies, 0, "same operation")
		eq(select(2, ProfileRules.buy(bought, id, "op2", 1)), "Owned")
		eq(ProfileRules.read(bought).ownedTaunts[id], true)
	end
	local p = ProfileRules.fresh()
	p.trophies = 25
	p = ProfileRules.buy(ProfileRules.buy(p, "SelfDestruct", "a", 1), "Flashbang", "b", 1)
	eq(p.trophies, 0)
	local short = ProfileRules.fresh()
	short.trophies = 15
	short = ProfileRules.buy(short, "SelfDestruct", "a", 1)
	eq(select(2, ProfileRules.buy(short, "Flashbang", "b", 1)), "Insufficient", "both with 15")
	local all = ProfileRules.fresh()
	all.trophies = 80
	for index, id in { "Extractor", "ShoutSlap", "Angel", "SelfDestruct", "Flashbang" } do
		all = ProfileRules.buy(all, id, `op{index}`, 1)
	end
	eq(all.trophies, 0)
	local owned = ProfileRules.owned(all, {}, false)
	all = ProfileRules.prefer(all, "taunt", "SelfDestruct", owned)
	all = ProfileRules.prefer(all, "taunt", "Flashbang", owned)
	eq(ProfileRules.read(all).preferences.taunt, "Flashbang", "one slot")
end)
test("profile: a V5 save keeps everything, and nothing a newer version wrote is lost", function()
	local stored = {
		schemaVersion = 5,
		lifetimeWins = 12,
		trophies = 9,
		hunterStats = { speed = 1, visibility = 2, hitbox = 0 },
		ownedWeapons = { Flamethrower = true },
		ownedEarnedSkins = { Fire = true },
		ownedTaunts = { Angel = true, Teleporter = true },
		challenges = { king = true, wild = { state = "Active", streak = 1, attempt = 2 } },
		preferences = {
			weapon = "Gun",
			circle = "Speed",
			ability = "NoAbility",
			skin = "Classic",
			taunt = "Angel",
		},
		awardReceipts = {},
		purchaseReceipts = { op = { item = "Angel" } },
		season = { level = 4 },
	}
	local p = ProfileRules.read(stored)
	eq(p.trophies, 9)
	eq(p.ownedTaunts.Angel, true)
	eq(p.ownedTaunts.Teleporter, true, "a role from later")
	eq((p :: any).season.level, 4, "a field from later")
	eq(p.ownedTaunts.SelfDestruct, nil, "nothing granted")
	eq(p.challenges.king, true)
	eq(p.preferences.taunt, "Angel")
	-- What a V5 server would write back: the role gone, the receipt still there.
	local back = ProfileRules.read({
		schemaVersion = 5,
		lifetimeWins = 12,
		trophies = 0,
		hunterStats = { speed = 1, visibility = 2, hitbox = 0 },
		ownedWeapons = {},
		ownedEarnedSkins = {},
		ownedTaunts = {},
		preferences = p.preferences,
		awardReceipts = {},
		purchaseReceipts = { op = { item = "SelfDestruct" }, other = { item = "Fire" } },
	})
	eq(back.ownedTaunts.SelfDestruct, true)
	eq(back.ownedTaunts.Fire, nil)
end)
test("fields: the edge counts, corners do not, floors do", function()
	for _, radius in { 18, 26 } do
		for _, sign in { -1, 1 } do
			eq(FieldRules.inside(sign * radius, 0, radius, "G", "G"), true)
			eq(FieldRules.inside(0, sign * radius, radius, "G", "G"), true)
			eq(FieldRules.inside(sign * (radius + 0.001), 0, radius, "G", "G"), false)
			eq(FieldRules.inside(0, sign * (radius - 0.001), radius, "G", "G"), true)
			eq(FieldRules.inside(sign * radius, 0, radius, "G", "U"), false)
		end
		eq(FieldRules.inside(0, 0, radius, nil, nil), false, "nowhere")
	end
	eq(FieldRules.inside(13, 13, 18, "G", "G"), false)
end)
test("fields: who learns of them, and when they are due", function()
	local warn = FieldRules.warnAt(Config, "Bomb", 100)
	eq(warn, 102)
	eq(FieldRules.warnAt(Config, "Flash", 100), 100)
	for _, role in { "Seeker", "Mini" } do
		eq(FieldRules.sees(role, 101.999, warn), false)
		eq(FieldRules.sees(role, 102, warn), true)
		eq(FieldRules.sees(role, 100, 100), true, "a flash at once")
	end
	eq(FieldRules.sees("Hider", 100, warn), true)
	eq(FieldRules.sees("Angel", 100, warn), true)
	eq(FieldRules.sees("None", 104, warn), false)
	eq(FieldRules.due(104.999, 105, 280), false)
	eq(FieldRules.due(105, 105, 280), true)
	eq(FieldRules.due(110, 105, 106), true, "late, but it was due in time")
	eq(FieldRules.due(110, 105, 105), false, "due exactly at the end")
end)
test("blast: what it does to each", function()
	eq(FieldRules.blast("Hider", true, true, false), "SelfSacrifice")
	eq(FieldRules.blast("Hider", true, false, true), "SelfSacrifice", "always")
	eq(FieldRules.blast("Seeker", false, true, false), "BombDamage")
	eq(FieldRules.blast("Seeker", false, false, false), "Keep")
	eq(FieldRules.blast("Hider", false, true, true), "Keep")
	eq(FieldRules.blast("Hider", false, true, false), "BlastCollateral")
	eq(FieldRules.blast("Hider", false, false, false), "Keep")
	eq(FieldRules.blast("Mini", false, true, false), "BlastCollateral")
	eq(FieldRules.blast("Angel", false, true, false), "Keep")
end)
test("mask: black for the Beast, white for the rest, no stacking and no strobe", function()
	local dark = FieldRules.mask(Config, "Seeker", 102)
	eq(dark.color, "Black")
	eq(FieldRules.masked(dark, 105.499), true)
	eq(FieldRules.masked(dark, 105.5), false)
	for _, role in { "Hider", "Angel", "Mini" } do
		local white = FieldRules.mask(Config, role, 102)
		eq(white.color, "White")
		eq(FieldRules.masked(white, 104.999), true)
		eq(FieldRules.masked(white, 105), false)
	end
	eq(FieldRules.mask(Config, "Lobby", 102), nil)
	eq(FieldRules.mask(Config, "Seeker", 103, dark).untilAt, 106.5, "the later end")
	local turned = FieldRules.mask(Config, "Mini", 103, FieldRules.mask(Config, "Seeker", 102.9))
	eq(turned.color, "Black", "the first colour stays")
	eq(turned.untilAt, 106.4)
	eq(FieldRules.mask(Config, "Mini", 105.5, dark).color, "White", "a new one after the old ended")
end)
test("speed: a bomb field takes a fifth off whatever is left, once", function()
	local function speed(base, frozen, breaking, boosted, slowed)
		return MovementRules.speed(
			Config,
			base,
			frozen,
			breaking,
			boosted,
			false,
			if slowed then Config.BombSlow else nil
		)
	end
	local function near(actual, expected)
		eq(math.abs(actual - expected) < 1e-6, true, `{actual} for {expected}`)
	end
	near(speed(16, false, false, false, true), 12.8)
	near(speed(16, false, false, true, true), 16)
	near(speed(16, false, true, false, true), 25.6)
	near(speed(16, false, true, true, true), 25.6)
	near(speed(16, true, true, true, true), 0)
	near(speed(16, false, false, true, false), 20)
end)
test("hold to fire: 140 ms, one finger, only from the right half", function()
	local seconds = Config.HoldFireSeconds
	local hold = HoldRules.new()
	eq(HoldRules.begin(hold, "left", 399, 800, false, true, 0), false)
	eq(HoldRules.begin(hold, "button", 600, 800, true, true, 0), false)
	eq(HoldRules.begin(hold, "lobby", 600, 800, false, false, 0), false)
	eq(HoldRules.step(hold, 9, seconds), false, "none of them became it")
	eq(HoldRules.begin(hold, "right", 400, 800, false, true, 0), true)
	eq(HoldRules.step(hold, 0.139, seconds), false)
	eq(HoldRules.step(hold, 0.14, seconds), true)
	eq(HoldRules.step(hold, 0.15, seconds), false, "says so once")
	eq(HoldRules.begin(hold, "third", 700, 800, false, true, 0.2), false)
	eq(HoldRules.finish(hold, "left"), false)
	eq(HoldRules.finish(hold, "third"), false)
	eq(hold.firing, true)
	eq(HoldRules.finish(hold, "right"), true)
	eq(HoldRules.step(hold, 0.6, seconds), false)
	eq(HoldRules.begin(hold, "quick", 700, 800, false, true, 1), true)
	eq(HoldRules.finish(hold, "quick"), false, "a swipe never fired")
	eq(HoldRules.step(hold, 1.5, seconds), false)
	HoldRules.begin(hold, "new", 700, 800, false, true, 2)
	eq(HoldRules.step(hold, 2.2, seconds), true)
	eq(HoldRules.finish(hold, nil), true, "anything else that stops it")
	eq(HoldRules.step(hold, 3, seconds), false)
end)
test("Self-Destruct: one for the team, and none after the end or for the wrong role", function()
	local w = world()
	w.toHide(5)
	eq(w.machine:plant(w.machine.roundId, 2), false, "while hiding")
	w.advance(Config.HideSeconds)
	local id = w.machine.roundId
	eq(w.machine:plant("other", 2), false)
	eq(w.machine:plant(id, 1), false, "the Beast")
	eq(w.machine:plant(id, 2), true)
	eq(w.machine:plant(id, 3), false, "the same step")
	eq(w.tag(2), true, "a tag stops it")
	eq(w.machine.planter, nil)
	eq(w.machine:blast(id, 2, { 3 }, true, w.time), false)
	eq(w.machine.beastHealth, 10)
	eq(w.machine:plant(id, 3), false, "spent for good")
	w.advance(Config.HuntSeconds)
	w.advance(Config.ResultsSeconds)
	w.machine:step()
	w.toHunt(5)
	eq(w.machine:plant(w.machine.roundId, 2), true, "a new round has a new one")
end)
test("blast: half of the whole health, from any health", function()
	for health = 1, 10 do
		local w = world()
		w.toHunt(5)
		local id = w.machine.roundId
		w.machine.beastHealth = health
		w.machine:plant(id, 2)
		eq(w.machine:blast(id, 2, {}, true, w.time), true)
		eq(w.machine.beastHealth, math.max(0, health - 5))
		eq(w.machine.phase, if health <= 5 then "RoundEnd" else "HuntPhase")
		eq(w.machine:blast(id, 2, {}, true, w.time), false, "twice")
		eq(w.count("cause:2:SelfSacrifice"), 1)
	end
end)
test("blast: five punches and one blast knock it out once; the planter shares the win", function()
	local w = world()
	w.toHunt(4)
	local id = w.machine.roundId
	w.machine:plant(id, 2)
	for _ = 1, 3 do
		w.machine:punch(id, 3)
	end
	w.machine:punch(id, 4)
	w.machine:punch(id, 4)
	eq(w.machine.beastHealth, 5)
	eq(w.machine:blast(id, 2, { 4 }, true, w.time), true)
	eq(w.machine.summary.outcome, "HidersSurvive")
	eq(w.machine.summary.blast, true)
	eq(w.machine.summary.tags, 0)
	eq(w.machine.summary.sacrifices, 1)
	eq(w.machine.summary.collateral, 1)
	eq(w.winners(), "2,3", "the planter and the survivor, not the one it caught")
	eq(#w.awards, 1)
	eq(w.count("ended"), 1)
end)
test("blast: the last Hider wins with the last health, and loses without it", function()
	for _, health in { 5, 6 } do
		local w = world()
		w.toHunt(3)
		w.tag(3)
		local id = w.machine.roundId
		w.machine.beastHealth = health
		w.machine:plant(id, 2)
		w.machine:blast(id, 2, {}, true, w.time)
		eq(w.machine.phase, "RoundEnd")
		eq(w.machine.summary.outcome, if health == 5 then "HidersSurvive" else "SeekerWins")
		eq(w.winners(), if health == 5 then "2" else "1")
	end
end)
test("blast: a planter wins nothing when others outlast the round", function()
	local w = world()
	w.toHunt(4)
	local id = w.machine.roundId
	w.machine:plant(id, 2)
	w.machine:blast(id, 2, {}, false, w.time)
	w.advance(Config.HuntSeconds)
	eq(w.machine.summary.outcome, "HidersSurvive")
	eq(w.winners(), "3,4")
end)
test("blast: no clean sweep after a forfeit", function()
	local w = world()
	w.toHunt(3)
	local id = w.machine.roundId
	w.machine:playerLeft(3)
	w.machine:plant(id, 2)
	w.machine:blast(id, 2, {}, false, w.time)
	eq(w.machine.summary.outcome, "NoContest")
	eq(w.winners(), "")
end)
test("blast: a Mini loses its powers, not its side or its seat", function()
	local w = world()
	w.toHunt(4)
	local id = w.machine.roundId
	eq(w.machine:convert(id, 3), true)
	w.machine:plant(id, 2)
	w.machine:blast(id, 2, { 3 }, false, w.time)
	eq(w.machine.participants[3].status, "Eliminated")
	eq(w.machine.participants[3].cause, "Conversion")
	eq(w.machine:convert(id, 4), false, "one seat")
	eq(w.tag(4), true)
	eq(w.machine.summary.outcome, "SeekerWins")
	eq(w.machine.summary.collateral, 0, "it was not a living Hider any more")
	eq(w.winners(), "1,3")
end)
test("blast: due before the end goes off however late, due at the end never does", function()
	for _, early in { 0.5, 0 } do
		local w = world()
		w.toHunt(3)
		local id = w.machine.roundId
		local dueAt = w.machine.deadline - early
		w.machine.beastHealth = 5
		w.machine:plant(id, 2)
		w.due = function()
			if FieldRules.due(w.time, dueAt, w.machine.deadline) then
				w.machine:blast(id, 2, {}, true, dueAt)
			end
		end
		w.advance(Config.HuntSeconds + 4)
		eq(w.machine.summary.outcome, "HidersSurvive")
		eq(w.machine.summary.blast, early > 0)
		eq(w.count("cause:2:SelfSacrifice"), if early > 0 then 1 else 0)
	end
end)
test("blast: a fuse that ran out goes off before a later tag or punch is judged", function()
	local w = world()
	w.toHunt(3)
	local id = w.machine.roundId
	local dueAt = w.time + 5
	w.machine:plant(id, 2)
	w.due = function()
		if FieldRules.due(w.time, dueAt, w.machine.deadline) then
			w.machine:blast(id, 2, {}, false, dueAt)
		end
	end
	w.time += 5.05
	eq(w.tag(2), false)
	eq(w.count("cause:2:SelfSacrifice"), 1)
	eq(w.machine.summary, nil)
end)
test("bots: out of a ring first, and well clear of its edge", function()
	local senses = {
		frozen = false,
		sees = true,
		tier = 2,
		hidden = false,
		waited = 0,
		patience = 5,
		roll = 0,
		field = true,
	}
	eq(BotRules.hider(senses), "Clear")
	senses.frozen = true
	eq(BotRules.hider(senses), "Wait")
	eq(BotRules.beast({ revealed = true, memory = true, near = true, field = true }), "Clear")
	eq(BotRules.beast({ revealed = true, memory = true, near = true }), "Chase")
	eq(BotRules.unsafe(18, 0, 18, 0), true)
	eq(BotRules.unsafe(20, 0, 18, 0), false)
	eq(BotRules.unsafe(20, 0, 18, 3), true)
end)

-- ------------------------------------------------------------------ V7: Flash Step, Dead Zone, Dash

local ZoneRules = require("../src/shared/ZoneRules")
local DashRules = require("../src/shared/DashRules")

test("Flash Step: half again as fast, with every other state on top", function()
	local config = table.clone(Config)
	config.CircleSpeed = 1.25
	local function speed(base, frozen, wall, boost, slow)
		return MovementRules.speed(
			config,
			base,
			frozen,
			wall,
			boost,
			false,
			if slow then Config.BombSlow else nil,
			true
		)
	end
	eq(speed(16, false, false, false, false), 24, "plain")
	eq(math.floor(speed(16, false, false, false, true) * 10 + 0.5) / 10, 19.2, "in a field")
	eq(speed(16, false, false, true, false), 30, "boosted")
	eq(speed(16, false, true, false, false), 48, "wall-breaking")
	eq(speed(16, true, true, true, true), 0, "frozen")
	eq(MovementRules.speed(config, 16, false, false, false), 16, "without it")
	eq(StatsRules.visionRange(Config, StatsRules.fresh(), "FlashStep"), 80, "sight")
	eq(StatsRules.visionRange(Config, StatsRules.max(), "FlashStep"), 90, "sight with every point")
	eq(StatsRules.visionRange(Config, StatsRules.fresh(), "Gun"), 65, "sight without")
end)

test("Dead Zone: seven seconds, or four with Flash Step", function()
	eq(ZoneRules.step(Config, "Gun", "Boost"), 0, "no zone")
	eq(ZoneRules.step(Config, "FlashStep", "Freeze"), 0, "Flash Step alone does nothing")
	for _, case in { { "Gun", 7 }, { "FlashStep", 4 } } do
		local step = ZoneRules.step(Config, case[1], "DeadZone")
		local life = ZoneRules.new(Config)
		eq(ZoneRules.hitsLeft(life.hp, step), case[2], "seconds shown")
		for quarter = 0, case[2] * 4 do
			ZoneRules.advance(life, 100 + quarter / 4, true, step, 1000)
			eq(life.hp, math.max(0, 28 - math.floor(quarter / 4) * step), `hp after {quarter / 4}`)
		end
	end
end)

test("Dead Zone: leaving loses the running second, and nothing heals", function()
	local life = ZoneRules.new(Config)
	local function at(now, inside)
		return ZoneRules.advance(life, now, inside, 4, 1000)
	end
	at(0, true)
	eq(at(1, true), 1, "one")
	at(1.75, true)
	at(1.9, false)
	at(2, true)
	eq(at(2.75, true), 0, "a new second")
	eq(at(3, true), 1, "full again")
	eq(life.hp, 20, "hp")
	eq(at(4, false), 0, "outside when it filled up")
	at(50, false)
	eq(life.hp, 20, "no healing")
end)

test("Dead Zone: late frames, the end of the round and a device in between", function()
	local life = ZoneRules.new(Config)
	ZoneRules.advance(life, 0, true, 4, 1000)
	local hits, last = ZoneRules.advance(life, 3.5, true, 4, 1000)
	eq(hits, 3, "a slow frame owes them all")
	eq(last, 3, "the last was due then")
	eq(life.nextAt, 4, "the rhythm stays")
	life = ZoneRules.new(Config)
	ZoneRules.advance(life, 0, true, 7, 4)
	hits = ZoneRules.advance(life, 9, true, 7, 4)
	eq(hits, 3, "the one due at the end is late")
	eq(life.hp, 7, "alive")
	life = ZoneRules.new(Config)
	ZoneRules.advance(life, 0, true, 4, 1000)
	eq(ZoneRules.settle(life, 1, 4, 1000), 0, "a device at the same moment comes first")
	eq(ZoneRules.settle(life, 1.01, 4, 1000), 1, "an earlier second counts before it")
end)

test("Dead Zone: the ring is flat, its edge counts, and floors part it", function()
	eq(ZoneRules.inside(Config, 20, 0, true), true, "edge")
	eq(ZoneRules.inside(Config, 20.01, 0, true), false, "past it")
	eq(ZoneRules.inside(Config, 1, 1, false), false, "upstairs")
end)

test("Dash: the worked examples", function()
	local function go(list)
		local spans = {}
		for _, item in list do
			table.insert(spans, { lo = item[1], hi = item[2], key = item[3], hard = item[4] == true })
		end
		local reach, crossed = DashRules.route(spans, 20)
		return math.floor(reach * 100 + 0.5) / 100, if crossed then 1 else 0
	end
	for index, case in
		{
			{ {}, 20, 0 },
			{ { { 4, 7, "A" } }, 20, 1 },
			{ { { 4, 7, "A" }, { 12, 15, "B" } }, 11.9, 1 },
			{ { { 4, 8, "A" }, { 8.05, 12, "B" } }, 3.9, 0 },
			{ { { 5, 22, "A" } }, 4.9, 0 },
			{ { { 7, 8, "S", true } }, 6.9, 0 },
			{ { { 3, 6, "A" }, { 5, 9, "S", true } }, 2.9, 0 },
			{ { { 4, 7, "A" }, { 6, 8, "A" } }, 20, 1 },
			{ { { 0.4, 22, "P" } }, 0, 0 },
		}
	do
		local reach, passes = go(case[1])
		eq(reach, case[2], `reach {index}`)
		eq(passes, case[3], `passes {index}`)
	end
end)

test("Dash: where a body meets a box, and where one cut short is put", function()
	local wall = { x0 = 5, x1 = 6, z0 = -10, z1 = 10 }
	local lo, hi = DashRules.overlap(0, 0, 1, 0, wall)
	eq(math.floor(lo * 100 + 0.5) / 100, 4.55, "in")
	eq(math.floor(hi * 100 + 0.5) / 100, 6.45, "out")
	eq(DashRules.overlap(0, 0, 0, 1, wall), nil, "alongside")
	eq(DashRules.overlap(0, 0, -1, 0, { x0 = 5, x1 = 6, z0 = 1, z1 = 2 }), nil, "beside the lane")
	local span = { lo = 4, hi = 7, key = "A", hard = false }
	eq(DashRules.legal(2, span), 2, "before")
	eq(math.floor(DashRules.legal(5, span) * 10 + 0.5) / 10, 3.9, "inside")
	eq(DashRules.legal(9, span), 9, "past")
end)

test("V7 items: prices, ownership and what an older save keeps", function()
	eq(Catalog.find("weapon", "FlashStep").trophies, 10, "Flash Step")
	eq(Catalog.find("circle", "DeadZone").trophies, 20, "Dead Zone")
	local none = { wins = 0, items = {}, preview = false }
	eq(Catalog.isOwned("taunt", "Dash", none), true, "Dash is free")
	eq(Catalog.default.taunt, "NoTaunt", "and not worn unasked")
	local profile = ProfileRules.fresh()
	profile.trophies = 30
	local one = ProfileRules.buy(profile, "FlashStep", "op1", 1)
	local two = ProfileRules.buy(one, "DeadZone", "op2", 2)
	eq(two.trophies, 0, "paid")
	eq(two.ownedCircles.DeadZone and two.ownedWeapons.FlashStep, true, "owned")
	local _, why = ProfileRules.buy(two, "DeadZone", "op3", 3)
	eq(why, "Owned", "once")
	_, why = ProfileRules.buy(profile, "Dash", "op4", 4)
	eq(why, "Invalid", "nothing to buy")
	local read = ProfileRules.read(two)
	eq(read.ownedCircles.DeadZone and read.ownedWeapons.FlashStep, true, "read back")
	read.ownedCircles, read.ownedWeapons = nil, nil
	read = ProfileRules.read(read)
	eq(read.ownedCircles.DeadZone and read.ownedWeapons.FlashStep, true, "back from the receipts")
	eq(Catalog.isHarmless({ weapon = "FlashStep", circle = "Boost" }), true, "harmless")
	eq(Catalog.isHarmless({ weapon = "FlashStep", circle = "DeadZone" }), false, "deadly")
end)

test("V8 bullets: the first thing met, and a wall wins a tie", function()
	eq(BulletRules.impact(5, 7, 10), "Cover")
	eq(BulletRules.impact(5, 5, 10), "Cover", "the same distance")
	eq(BulletRules.impact(6, 5, 10), "Body")
	eq(BulletRules.impact(nil, 5, 10), "Body")
	eq(BulletRules.impact(11, 12, 10), "Flight", "not there yet")
	eq(BulletRules.impact(nil, nil, 10), "Flight")
	eq(BulletRules.travelled(120, 90, 0), 0, "nothing at the click")
	eq(BulletRules.travelled(120, 90, 0.25), 30)
	eq(BulletRules.travelled(120, 90, 5), 90, "the end of its range")
end)
test("V8 entries: the crossing, not the end of the step, and never from inside", function()
	eq(EntryRules.enter(30, 0, -20, 0, 20), 0.5, "halfway")
	eq(EntryRules.enter(30, 0, -60, 0, 20), 1 / 6, "straight through and out again")
	eq(EntryRules.enter(10, 0, -5, 0, 20), nil, "already inside")
	eq(EntryRules.enter(30, 0, 5, 0, 20), nil, "walking away")
	eq(EntryRules.enter(30, 30, 0, -60, 20), nil, "past the side")
	eq(EntryRules.enter(30, 0, 0, 0, 20), nil, "standing still")
	-- Looking north (-z), east is to the right.
	eq(math.deg(EntryRules.bearing(1, 0, 0, -1, 1, 0)), 90, "east")
	eq(math.deg(EntryRules.bearing(0, -1, 0, -1, 1, 0)), 0, "ahead")
	eq(math.deg(EntryRules.bearing(-1, 0, 0, -1, 1, 0)), -90, "west")
end)
test("V8 aim help: what a throw can reach", function()
	for _, across in { 8, 20, 30 } do
		eq(TauntRules.reaches(Config, across, 0), true, tostring(across))
		local pitch = TauntRules.solve(Config, across, 0)
		local x, y = TauntRules.flight(
			Config,
			0,
			0,
			0,
			math.cos(pitch),
			math.sin(pitch),
			0,
			across / (math.cos(pitch) * Config.InjectorSpeed)
		)
		eq(math.abs(x - across) < 0.01 and math.abs(y) < 0.01, true, "lands on it")
	end
	eq(TauntRules.reaches(Config, 60, 0), false, "too far")
	eq(TauntRules.reaches(Config, 10, 40), false, "too high")
end)

test("V8 copies: old skins become one pair each, once, whatever happens after", function()
	local old = {
		schemaVersion = 5,
		lifetimeWins = 9,
		trophies = 40,
		ownedEarnedSkins = { Fire = true, Electric = true },
		preferences = { weapon = "Gun", skin = "Fire" },
	}
	local p = ProfileRules.read(old, 77)
	eq(p.copies["77:Fire"].kind, "skin")
	eq(p.copies["77:GemPlasma"].item, "GemPlasma")
	eq(p.preferences.gem, "GemFire")
	eq((p :: any).ownedEarnedSkins, nil, "the old list is gone")
	local again = ProfileRules.read(ProfileRules.read(p, 77), 77)
	local count = 0
	for _ in again.copies do
		count += 1
	end
	eq(count, 4)
	-- A pass for something already earned gives nothing more; a new one gives one paid pair, once.
	eq(ProfileRules.licence(again, { Electric = true }), nil)
	local paid = ProfileRules.licence(again, { Electric = true, Ice = true })
	eq(paid.copies["77:Ice"].origin, "Paid")
	eq(ProfileRules.licence(paid, { Electric = true, Ice = true }), nil)
	eq(ProfileRules.read(nil, 5).preferences.gem, "NoGem")
	eq(ProfileRules.read(nil, 5).preferences.skin, "Default")
	eq(ProfileRules.read({ schemaVersion = 6, lifetimeWins = "x" }, 5), nil, "never replaced")
end)
test("V8 Dark Lord: one price for the pair, once", function()
	local p = ProfileRules.fresh(8)
	p.trophies = 29
	eq((ProfileRules.buy(p, "DarkLord", "op", 1)), nil)
	p.trophies = 65
	local bought, said = ProfileRules.buy(p, "DarkLord", "op", 1)
	eq(said, "Bought")
	eq(bought.trophies, 35)
	eq(Collection.count(bought.copies, "GemRed"), 1)
	local replay = ProfileRules.buy(bought, "DarkLord", "op", 2)
	eq(replay.trophies, 35, "the lost answer costs nothing")
	eq(select(2, ProfileRules.buy(bought, "DarkLord", "op2", 2)), "Owned")
	eq(select(2, ProfileRules.buy(bought, "GemRed", "op3", 2)), "Invalid", "never on its own")
	eq(select(2, ProfileRules.buy(bought, "Default", "op3", 2)), "Invalid")
end)
test("V8 wardrobe: all 25 pairs, and the two slots never touch each other", function()
	local p = ProfileRules.fresh(3)
	for skin in Collection.PAIRS do
		p.copies, p.grants = Collection.grant(p.copies, p.grants, 3, skin, "Earned")
	end
	local owned = ProfileRules.owned(p, {}, false)
	local pairs = 0
	for _, skin in Catalog.items.skin do
		for _, gem in Catalog.items.gem do
			local worn = ProfileRules.prefer(p, "skin", skin.id, owned)
			worn = ProfileRules.prefer(worn, "gem", gem.id, owned)
			local result = Catalog.resolve(ProfileRules.read(worn, 3).preferences, owned)
			eq(result.skin, skin.id)
			eq(result.gem, gem.id)
			pairs += 1
		end
	end
	eq(pairs, 25)
	local worn = ProfileRules.prefer(ProfileRules.prefer(p, "skin", "Fire", owned), "gem", "GemPlasma", owned)
	eq(ProfileRules.prefer(worn, "skin", "Ice", owned).preferences.gem, "GemPlasma")
	eq(ProfileRules.prefer(ProfileRules.fresh(), "gem", "GemFire", ProfileRules.owned(nil, {}, false)), nil)
end)
test("V8 what may be traded", function()
	local function copy(kind, item, origin, hold)
		return { kind = kind, item = item, origin = origin or "Earned", hold = hold }
	end
	eq(Collection.refusal(copy("skin", "Fire"), false), nil)
	eq(Collection.refusal(copy("gem", "GemRed"), false), nil)
	eq(Collection.refusal(copy("skin", "Default"), true), "Bound")
	eq(Collection.refusal(copy("gem", "NoGem"), true), "Bound")
	eq(Collection.refusal(copy("gem", "Fire"), true), "Bound", "a wrong label")
	eq(Collection.refusal(copy("skin", "Ice", "Paid"), false), "Paid")
	eq(Collection.refusal(copy("skin", "Ice", "Paid"), true), nil)
	eq(Collection.refusal(copy("skin", "Ice", "Unknown"), true), "Unknown")
	eq(Collection.refusal(copy("skin", "Ice", "Earned", "t"), true), "Reserved")
	eq(Collection.refusal(nil, true), "Bound")
	eq(Collection.read({ x = { kind = "skin", item = "Fire" } }).x.origin, "Unknown")
end)
test("V8 table: every change clears both, and a yes needs both locks and three seconds", function()
	local s = TradeSession.new("t", 1, 2, 0)
	eq(TradeSession.sideOf(s, 3), nil)
	eq(TradeSession.lock(s, "a", 1, 0), false, "nothing on it")
	eq(TradeSession.toggle(s, "a", 1, "x", true, 1), true)
	eq(TradeSession.lock(s, "a", 2, 1), false, "one side empty")
	eq(TradeSession.toggle(s, "b", 1, "y", true, 1), false, "an old revision")
	eq(TradeSession.toggle(s, "b", 2, "y", true, 1), true)
	eq(TradeSession.lock(s, "a", 3, 2), true)
	eq(TradeSession.toggle(s, "a", 3, "z", true, 2), false, "locked")
	eq(TradeSession.toggle(s, "b", 3, "z", true, 2), true, "the other side still may")
	eq(s.locked.a, nil, "and that unlocks everybody")
	TradeSession.lock(s, "a", 4, 3)
	eq((TradeSession.confirm(s, "a", 4, 20)), false, "only one lock")
	TradeSession.lock(s, "b", 4, 3)
	eq((TradeSession.confirm(s, "a", 4, 5.999)), false)
	eq((TradeSession.confirm(s, "a", 4, 6)), true)
	eq((TradeSession.confirm(s, "a", 4, 6)), false, "twice is once")
	eq(s.state, "Review", "one yes settles nothing")
	eq(TradeSession.unlock(s, "b", 4, 7), true)
	eq(s.confirmed.a, nil)
	TradeSession.lock(s, "a", 5, 8)
	TradeSession.lock(s, "b", 5, 8)
	eq((TradeSession.confirm(s, "a", 4, 12)), false, "the old revision")
	TradeSession.confirm(s, "a", 5, 12)
	local _, both = TradeSession.confirm(s, "b", 5, 12)
	eq(both, true)
	eq(TradeSession.cancel(s, "Left"), false, "too late")
	local t = TradeSession.new("t", 1, 2, 0)
	for index = 1, 5 do
		eq(TradeSession.toggle(t, "a", t.revision, `c{index}`, true, 0), index <= 4)
	end
	eq(TradeSession.expire(t, 89.9), false)
	eq(TradeSession.expire(t, 90), true)
	eq(TradeSession.toggle(t, "a", t.revision, "c1", false, 91), false, "over is over")
end)

-- Two saves and a journal in memory. The power goes out at write number `failAt`: before the write, or after
-- it with the answer lost.
local function bank()
	local b =
		{ profiles = {}, journals = {}, time = 1000, writes = 0, failAt = 0, landed = false, down = false }
	local function step(old, change)
		b.writes += 1
		local hit = b.writes == b.failAt
		if hit then
			b.down = true
		end
		if b.down and not (hit and b.landed) then
			return false, nil
		end
		local new = change(old)
		if new ~= nil then
			old = new
		end
		return not b.down, old
	end
	b.ports = {
		now = function()
			return b.time
		end,
		journal = function(id, change)
			local ok, new = step(b.journals[id], change)
			if ok or (b.landed and new ~= nil) then
				b.journals[id] = new
			end
			return ok, new
		end,
		profile = function(userId, change)
			local ok, new = step(b.profiles[userId], change)
			if ok or (b.landed and new ~= nil) then
				b.profiles[userId] = new
			end
			return ok, new
		end,
	}
	for userId, skins in { [1] = { "Fire", "Ice" }, [2] = { "Electric" } } do
		local p = ProfileRules.fresh(userId)
		for _, skin in skins do
			p.copies, p.grants =
				Collection.grant(p.copies, p.grants, userId, skin, if skin == "Ice" then "Paid" else "Earned")
		end
		p.preferences.skin, p.preferences.gem = skins[1], Collection.PAIRS[skins[1]]
		b.profiles[userId] = p
	end
	function b.party(userId, out)
		local items = {}
		for _, id in out do
			items[id] = table.clone(b.profiles[userId].copies[id])
		end
		return { userId = userId, out = out, items = items }
	end
	function b.deal()
		return Settlement.deal(
			"T1",
			b.party(1, { "1:Fire", "1:GemFreeze" }),
			b.party(2, { "2:Electric" }),
			b.time
		)
	end
	-- Nobody can use what somebody else can, ever; at the end everything is somewhere exactly once.
	function b.audit(label, settled)
		local usable, all = {}, {}
		for userId, p in b.profiles do
			for id, copy in p.copies do
				if not copy.hold then
					eq(usable[id], nil, `{label}: {id} usable twice`)
					usable[id] = userId
				end
				all[id] = copy.origin
			end
		end
		-- Between the two halves of a decided trade the journal is what knows about a copy.
		local deal = b.journals.T1
		if deal and deal.state == "COMMITTED" and not settled then
			for _, party in { deal.a, deal.b } do
				for id, item in party.items do
					all[id] = all[id] or item.origin
				end
			end
		end
		local count = 0
		for _ in all do
			count += 1
		end
		eq(count, 6, `{label}: nothing lost`)
		eq(all["1:GemFreeze"], "Paid", `{label}: where it came from`)
		if settled then
			for id in all do
				eq(usable[id] ~= nil, true, `{label}: {id} still on hold`)
			end
			local moved = b.journals.T1 and b.journals.T1.state == "COMMITTED"
			eq(usable["1:Fire"], if moved then 2 else 1, `{label}: Fire`)
			eq(usable["1:GemFreeze"], if moved then 2 else 1, `{label}: Freeze`)
			eq(usable["2:Electric"], if moved then 1 else 2, `{label}: Electric`)
			eq(b.profiles[1].trade, nil)
			eq(b.profiles[2].trade, nil)
		end
		return usable
	end
	return b
end
local function yes()
	return true
end
test("V8 settlement: a good trade moves exactly what was agreed", function()
	local b = bank()
	eq((Settlement.run(b.ports, b.deal(), yes)), "COMMITTED")
	b.audit("good", true)
	eq(b.profiles[1].preferences.skin, "Default", "the last Fire is gone")
	eq(b.profiles[1].preferences.gem, "GemFire", "the gemstone stayed")
	eq(b.profiles[2].preferences.skin, "Default")
	eq(b.profiles[2].grants.Fire, nil, "a trade is no grant")
	eq(Collection.count(b.profiles[2].copies, "GemFire"), 0, "and brings no partner")
	-- Replays and later loads change nothing, and nothing is given a second time.
	local before = b.profiles[1]
	eq((Settlement.finish(b.ports, "T1")), "COMMITTED")
	eq(b.profiles[1], before, "not even written")
	eq(ProfileRules.licence(b.profiles[1], { Ice = true }), nil)
	local again = ProfileRules.read(ProfileRules.read(b.profiles[1], 1), 1)
	eq(Collection.count(again.copies, "Fire"), 0)
	eq(select(2, ProfileRules.buy(again, "Fire", "x", 1)), "Owned", "one per account")
end)
test("V8 settlement: power cut at every write, both ways, and whoever comes back first", function()
	local clean = bank()
	Settlement.run(clean.ports, clean.deal(), yes)
	local steps = clean.writes
	eq(steps >= 11, true, tostring(steps))
	local ends = {}
	for failAt = 1, steps do
		for _, landed in { false, true } do
			for _, order in { { 1, 2 }, { 2, 1 }, { 1 }, { 2 } } do
				local label =
					`cut at {failAt}{if landed then " after" else " before"} the write, {order[1]} first`
				local b = bank()
				b.failAt, b.landed = failAt, landed
				Settlement.run(b.ports, b.deal(), yes)
				b.audit(label, false)
				-- While it is undecided what is on hold cannot be worn or offered again.
				for _, p in b.profiles do
					if p.trade then
						eq(ProfileRules.reserve(p, "T2", p.trade.out, p.copies), nil, label)
						local owned = ProfileRules.owned(p, {}, false)
						for id in p.trade.out do
							local copy = p.copies[id]
							eq(copy and owned.items[copy.item], nil, label)
						end
					end
				end
				b.failAt, b.down = 0, false
				for _, minutes in { 0, 10 } do
					b.time += minutes * 60
					for _, userId in order do
						local trade = b.profiles[userId].trade
						if trade then
							Settlement.finish(b.ports, trade.id)
						end
						b.audit(label, false)
					end
				end
				-- Only one of them may ever come back; the other's holds end with that same visit.
				for _, userId in { 1, 2 } do
					local trade = b.profiles[userId].trade
					if trade then
						Settlement.finish(b.ports, trade.id)
					end
				end
				b.audit(label, true)
				ends[if b.journals.T1 then b.journals.T1.state else "none"] = true
			end
		end
	end
	eq(ends.COMMITTED and ends.ABORTED, true, "both endings were seen")
end)
test("V8 settlement: refusals, races and strangers", function()
	local b = bank()
	eq((Settlement.run(b.ports, b.deal(), function()
		return false
	end)), "ABORTED", "a policy withdrawn at the last moment")
	b.audit("policy", true)
	-- The same copy in two deals at once: the second never gets it.
	b = bank()
	local first = b.deal()
	local second = Settlement.deal("T2", b.party(1, { "1:Fire" }), b.party(2, { "2:GemPlasma" }), b.time)
	eq(ProfileRules.reserve(b.profiles[1], "T1", first.a.out, first.a.items) ~= nil, true)
	b.profiles[1] = ProfileRules.reserve(b.profiles[1], "T1", first.a.out, first.a.items)
	eq((Settlement.run(b.ports, second, yes)), "ABORTED")
	eq(b.profiles[2].trade, nil)
	eq(b.profiles[2].copies["2:GemPlasma"].hold, nil)
	eq((Settlement.run(b.ports, first, yes)), "COMMITTED")
	b.audit("two deals", true)
	-- Something sold or changed since it was laid on the table.
	b = bank()
	local stale = b.deal()
	b.profiles[2] = ProfileRules.fresh(2)
	eq((Settlement.run(b.ports, stale, yes)), "ABORTED")
	eq(b.profiles[1].copies["1:Fire"].hold, nil)
	-- An abort by another server wins against a late yes.
	b = bank()
	local late = b.deal()
	eq((Settlement.run(b.ports, late, function()
		b.time += 500
		return true
	end)), "ABORTED", "the lease had run out")
	b.audit("lease", true)
	-- A journal nobody can read decides nothing.
	b = bank()
	b.profiles[1] = ProfileRules.reserve(b.profiles[1], "T9", { "1:Fire" }, b.profiles[1].copies)
	eq((Settlement.finish(b.ports, "T9")), nil)
	eq(b.profiles[1].trade.id, "T9", "still on hold")
	-- The same id for something else is refused.
	b = bank()
	Settlement.run(b.ports, b.deal(), yes)
	local other = Settlement.deal("T1", b.party(1, { "1:Ice" }), b.party(2, { "2:GemPlasma" }), b.time)
	eq((Settlement.run(b.ports, other, yes)), "ABORTED")
	b.audit("reused id", true)
end)

local function motion(change)
	local m = {
		forward = 0,
		right = 0,
		phase = 0,
		clock = 0,
		style = "Hider",
		calm = false,
		turn = 0,
		climb = 0,
		air = 0,
		rising = 0,
		landed = 0,
		leg = 2,
	}
	for key, value in change do
		m[key] = value
	end
	return m
end
test("V12 gun: the same clean shots hit, fewer near misses do", function()
	-- Ten thousand shots from 40 studs at a body side on and face on, each a little off, V11's volume against
	-- V12's: the share that hits must fall by a fifth to a third among the ones that were not on the body.
	local random = 1
	local function roll(): number
		random = (random * 16807) % 2147483647
		return random / 2147483647
	end
	local function hits(inflation: number, lateral: number, x: number, y: number): boolean
		local hx, hy, hz = WeaponRules.hitHalfExtents(inflation, Config.HitboxMaxRadius)
		local length = math.sqrt(x * x + y * y + 1600)
		local d = { x / length, y / length, 40 / length }
		if not WeaponRules.rayBox(0, 0, -40, d[1], d[2], d[3], hx, hy, hz) then
			return false
		end
		for _, at in { { 0, 0 }, { 0, 1.6 }, { 0.85, 0 }, { -0.85, 0 }, { 0, -2 } } do
			if WeaponRules.lateral(at[1], at[2], 40, d[1], d[2], d[3]) <= lateral then
				return true
			end
		end
		return false
	end
	local before, after, clean = 0, 0, 0
	for _ = 1, 10000 do
		local x, y = (roll() - 0.5) * 6, (roll() - 0.5) * 8
		local old, new = hits(0.75, 2, x, y), hits(Config.HitboxInflation, Config.AimAssistLateral, x, y)
		if math.abs(x) <= 1 and math.abs(y) <= 2.5 then
			eq(new, true, "on the body")
			clean += 1
		else
			before += if old then 1 else 0
			after += if new then 1 else 0
			eq(new and not old, false, "nothing new hits")
		end
	end
	local share = after / before
	eq(clean > 1000 and share > 0.67 and share < 0.8, true, `{before} near misses hit, now {after}`)
	print(`gun: {before} near misses hit in V11, {after} now`)
	eq(Config.GunCooldownSeconds, 1)
	eq(Config.MaxShotDistance, 90)
end)
test("V12 Self-Destruct: nothing touches the planter until the blast", function()
	eq(TauntRules.verdict(10, nil, nil, true), "Protected")
	eq(TauntRules.verdict(10, nil, 20, true), "Protected")
	eq(TauntRules.verdict(10, nil, nil, false), "Eliminated")
	eq(TauntRules.verdict(10, nil, 20, nil), "Angel")
end)
test("V12 speeds: a fifth faster each, the ratio between them kept", function()
	eq(math.abs(Config.HiderWalkSpeed / 16 - 1.2) < 1e-9, true)
	eq(math.abs(Config.SeekerWalkSpeed / 17 - 1.2) < 1e-9, true)
end)
test("V8 gait: standing, walking, backing off and stepping aside", function()
	local quiet = math.pi / 2
	local still = Gait.pose(motion({ phase = quiet }))
	eq(math.abs(still.rightLeg.swing) < 0.01, true, "standing legs are still at any phase")
	local ahead = Gait.pose(motion({ forward = 16, phase = quiet }))
	eq(ahead.rightLeg.swing > 0.4 and ahead.leftLeg.swing < -0.4, true, "legs swing opposite ways")
	eq(ahead.rightArm.swing < 0 and ahead.leftArm.swing > 0, true, "and arms against them")
	local back = Gait.pose(motion({ forward = -16, phase = quiet }))
	eq(back.rightLeg.swing < -0.4, true, "backwards is the other way round")
	eq(back.lean < 0 and ahead.lean > 0, true, "leaning the way it goes")
	local aside = Gait.pose(motion({ right = 16, phase = quiet }))
	eq(aside.hips > 0.5 and math.abs(aside.rightLeg.out) > 0.2, true, "a sidestep turns the hips into it")
	eq(Gait.pose(motion({ right = -16, phase = quiet })).hips < -0.5, true, "to the left as well")
	eq(math.abs(ahead.hips) < 0.01 and math.abs(back.hips) < 0.01, true, "and they are square going straight")
	eq(Gait.pose(motion({ forward = 16, push = 1 })).lean > Gait.pose(motion({ forward = 16 })).lean, true)
	eq(Gait.pose(motion({ forward = 16, push = -1 })).lean < Gait.pose(motion({ forward = 16 })).lean, true)
	local calm = Gait.pose(motion({ right = 16, turn = 5, phase = quiet, calm = true }))
	local lively = Gait.pose(motion({ right = 16, turn = 5, phase = quiet }))
	eq(math.abs(calm.roll) < math.abs(lively.roll) or lively.roll == 0, true, "reduced motion rolls less")
end)
test("V8 gait: a foot on the floor does not slide", function()
	for _, style in { "Hider", "Beast", "Mini" } do
		for _, speed in { 5, 16, 17, 24 } do
			-- One whole stride covers four times what one leg reaches.
			local covered, phase = 0, 0
			while phase < 2 * math.pi do
				phase += Gait.advance(style, speed, 2, 1 / 240)
				covered += speed / 240
			end
			local floor = 4 * 2 * math.sin(Gait.reach(style, speed))
			eq(math.abs(covered - floor) < floor * 0.03, true, `{style} at {speed}`)
			-- And it is the same at thirty frames a second as at sixty.
			local slow = Gait.advance(style, speed, 2, 1 / 30)
			local fast = Gait.advance(style, speed, 2, 1 / 60) * 2
			eq(math.abs(slow - fast) < 1e-6, true, "frame rate")
		end
	end
	eq(Gait.advance("Hider", 0.2, 2, 1), 0)
end)
test("V8 gait: a pose is filled in again without anything left over", function()
	local kept = Gait.newPose()
	Gait.pose(motion({ forward = 20, phase = 1, air = 1, rising = 30, landed = 1 }), kept)
	Gait.pose(motion({ forward = 8, phase = 2 }), kept)
	local fresh = Gait.pose(motion({ forward = 8, phase = 2 }))
	for name, value in fresh do
		if type(value) == "table" then
			for key, number in value do
				eq(kept[name][key], number, `{name}.{key}`)
			end
		else
			eq(kept[name], value, name)
		end
	end
end)
test("V8 art: only decoration was added to the house", function()
	-- Solid pieces and outlines as V7 had them: kind, how many.
	local before = {
		Compact = { prop = 51, slab = 16, wall = 66, edges = 1232 },
		Medium = { prop = 113, slab = 26, wall = 109, edges = 2466 },
		LargerMedium = { prop = 268, rail = 6, slab = 39, stair = 32, wall = 223, edges = 5474 },
	}
	for id, wanted in before do
		local layout, counts = MapLayout.build(id), {}
		for _, box in layout.boxes do
			if box.kind ~= "trim" then
				counts[box.kind] = (counts[box.kind] or 0) + 1
			end
		end
		counts.edges = #layout.edges
		for kind, number in wanted do
			eq(counts[kind], number, `{id} {kind}`)
		end
	end
end)
test("lighting: Studio has nothing left to convert", function()
	-- Without Technology in the file, Studio takes it for an old Compatibility place:
	-- it asks to migrate, and replaces the style, the brightness and the colours below.
	for _, file in { "default.project.json", "test.project.json" } do
		local wanted = serde.decode("json", fs.readFile(file)).tree.Lighting["$properties"]
		eq(wanted.Technology, "Future", file)
		eq(wanted.LightingStyle, "Realistic", file)
		eq(wanted.PrioritizeLightingQuality, true, file)
	end
end)

-- V12
test("floors: one floor over another is never near, a staircase and its landing are", function()
	local layout = MapLayout.build("LargerMedium")
	local function at(x, y, z, slack)
		return FloorRules.place(layout, x, y, z, slack)
	end
	local joined = FloorRules.connected
	-- The grand staircase: x 10 to 18, up from z 42 on the ground to z 18 upstairs.
	local low, high = at(14, 3, 46), at(14, 19, 14)
	eq(low.floor, "Ground")
	eq(high.floor, "Upper")
	eq(joined(low, high), false, "foot and head of the stairs")
	eq(joined(at(14, 3, 14), high), false, "right above each other")
	eq(joined(at(0, 3, 50), at(30, 3, 10)), true, "the same floor")
	local middle = at(14, 11, 30)
	eq(middle.floor, nil)
	eq(middle.stair, "grand")
	eq(joined(middle, at(12, 9, 33)), true, "both on the stairs")
	eq(joined(middle, low), true, "stairs and the landing below")
	eq(joined(high, middle), true, "stairs and the landing above")
	eq(joined(middle, at(-20, 3, 50)), false, "the ground, but not beside the stairs")
	eq(joined(middle, at(60, 11, -28)), false, "another staircase")
	eq(at(14, 5, 41).floor, "Ground", "the first steps are still the ground")
	eq(at(14, 17, 19).floor, "Upper", "and the last ones upstairs")
	eq(at(14, 7.5, 36).floor, nil)
	eq(at(14, 7.5, 36, 1).floor, "Ground", "a little longer for somebody already inside")
	-- Nowhere is near nothing, itself included.
	local nowhere = at(5000, 3, 5000)
	eq(joined(nowhere, nowhere), false)
	eq(joined(nowhere, low), false)
	eq(ProximityRules.tier(Config, 0, 1, 0, 1, false), 0, "no circle without a floor in common")
	-- Every room of every house is on its own floor and no other.
	for _, id in { "Compact", "Medium", "LargerMedium" } do
		local house = MapLayout.build(id)
		for _, room in house.rooms do
			eq(FloorRules.place(house, room.x0 + 2, room.y + 3, room.z0 + 2).floor, room.floor, room.id)
		end
	end
end)
test("geometry: what the Wallbreaker and Flash Step may pass, and what holds the house", function()
	for _, id in { "Compact", "Medium", "LargerMedium" } do
		local layout = MapLayout.build(id)
		local count = {}
		for _, box in layout.boxes do
			local role = GeometryRules.role(layout, box)
			count[role] = (count[role] or 0) + 1
			local breaks, phases = GeometryRules.breaks(role), GeometryRules.phases(role)
			if role ~= "Trim" then
				eq(breaks, box.group ~= nil, `{id} {box.prefab or box.kind}`)
			end
			if box.shell or box.kind == "slab" or box.kind == "stair" or box.kind == "rail" then
				eq(breaks or phases, false, `{id} {box.kind}`)
			end
			-- The Beast's waiting room stays shut.
			if box.kind == "wall" and phases then
				for _, room in layout.rooms do
					local inside = room.sealed
						and box.x > room.x0 - 0.9
						and box.x < room.x1 + 0.9
						and box.z > room.z0 - 0.9
						and box.z < room.z1 + 0.9
					eq(inside, false, `{id} sealed room`)
				end
			end
		end
		eq(count.InnerWall > 20 and count.Prop > 20 and count.Support > 5 and count.Barrier > 10, true, id)
	end
	eq(
		GeometryRules.role({ rooms = {} }, { kind = "something new", x = 0, y = 0, z = 0 }),
		"Floor",
		"unknown"
	)
end)
test("slows: the strongest counts alone, and each ends by itself", function()
	local slows = { Bomb = { share = 0.8, untilAt = math.huge }, Traps = { share = 0.9, untilAt = 10 } }
	eq(MovementRules.slow(slows, 5), 0.8)
	slows.Slash = { share = 0.5, untilAt = 8 }
	eq(MovementRules.slow(slows, 5), 0.5, "never multiplied")
	eq(MovementRules.slow(slows, 8), 0.8, "over at its last moment")
	slows.Bomb = nil
	eq(MovementRules.slow(slows, 9), 0.9)
	eq(MovementRules.slow(slows, 10), 1)
	eq(MovementRules.speed(Config, 20, false, true, true, false, 0.5), 20, "after the boost, once")
	eq(MovementRules.speed(Config, 20, true, true, true, false, 0.5), 0)
end)
test("abilities: exactly one, and an old save without one gets the scan", function()
	eq(Catalog.default.ability, "Scan")
	local owned = { wins = 7, items = {}, preview = false }
	local function pick(id)
		local wanted = table.clone(Catalog.default)
		wanted.ability = id
		return Catalog.resolve(wanted, owned).ability
	end
	eq(pick("None"), "Scan", "V11's empty slot")
	eq(pick("Wallbreaker"), "Wallbreaker")
	eq(pick("Scan"), "Scan")
	eq(pick(nil), "Scan")
	for _, preset in BotSkill.PRESETS do
		eq(Catalog.find("ability", preset.ability) ~= nil, true, preset.name)
	end
end)

test("Samurai armour: one attack once, the next goes through", function()
	local kit = SamuraiRules.new()
	local function hit(attack, now)
		local stopped, cracked = SamuraiRules.guard(kit, attack, now, 1)
		return `{stopped}/{cracked}`
	end
	eq(hit("Dash:1", 10), "true/true")
	eq(hit("Dash:1", 10.4), "true/false", "the same swing again")
	eq(hit("Dash:2", 10.5), "false/false", "a new swing")
	kit = SamuraiRules.new()
	eq(hit("Fist", 10), "true/true")
	eq(hit("Fist", 10.9), "true/false", "still the same touch")
	eq(hit("Fist", 11), "false/false")
	kit = SamuraiRules.new()
	eq(hit(nil, 1), "true/true")
	eq(hit(nil, 1), "false/false", "no name, no second chance")
end)
test("Samurai black blade: three things in any order, and the quest", function()
	for _, order in
		{
			{ "armor", "slash", "caltrops" },
			{ "caltrops", "armor", "slash" },
			{ "slash", "caltrops", "armor" },
		}
	do
		local kit = SamuraiRules.new()
		for index, key in order do
			eq(SamuraiRules.blackReady(kit, true), false)
			kit[key] = key ~= "armor"
			eq(SamuraiRules.met(kit), index)
		end
		eq(SamuraiRules.blackReady(kit, true), true)
		eq(SamuraiRules.blackReady(kit, false), false, "quest first")
		kit.black = true
		eq(SamuraiRules.blackReady(kit, true), false, "once")
	end
end)
test("Black Sword Quest: what counts, and once a round", function()
	local function at(human, inside)
		return { human = human, inside = inside }
	end
	eq(SamuraiRules.counts(true, true, true, { at(true, true) }), true)
	eq(
		SamuraiRules.counts(true, true, true, { at(false, true), at(true, false) }),
		false,
		"a bot, and a friend outside"
	)
	eq(SamuraiRules.counts(true, true, true, {}), false)
	eq(SamuraiRules.counts(true, true, false, { at(true, true) }), false)
	eq(SamuraiRules.counts(false, true, true, { at(true, true) }), false, "practice")
	local profile = ProfileRules.fresh(7)
	for round = 1, 5 do
		local new = ProfileRules.questPoint(profile, `r{round}`, round)
		eq(ProfileRules.questPoint(new, `r{round}`, round), nil, "once a round")
		profile = ProfileRules.read(new, 7)
		eq(profile.blackSword.progress, round)
		eq(profile.blackSword.unlocked, round == 5)
	end
	eq(ProfileRules.questPoint(profile, "r6", 6), nil, "done")
	for _, bad in { 5 / 0, 0 / 0, -3, "9", {} } do
		local quest = SamuraiRules.readQuest({ progress = bad, rounds = { [1] = 2, x = "y" } })
		eq(quest.progress == 0 or quest.progress == 5, true, tostring(bad))
	end
	local older = ProfileRules.fresh(7)
	older.blackSword = nil
	eq(ProfileRules.read(older, 7).blackSword.progress, 0, "an older save")
end)
test("Samurai reach: slash, trod traps and scattering", function()
	eq(SamuraiRules.slashReaches(Config, 0, 0, -4, 0, -1), true, "ahead")
	eq(SamuraiRules.slashReaches(Config, 0, 0, 4, 0, -1), false, "behind")
	eq(SamuraiRules.slashReaches(Config, 0, 0, 1, 0, -1), true, "touching")
	eq(SamuraiRules.slashReaches(Config, 0, 6, -2, 0, -1), false, "another floor")
	eq(SamuraiRules.slashReaches(Config, 0, 0, -9, 0, -1), false)
	eq(SamuraiRules.trod(2, 0, 0, -5, 1, 5, 1, 20), true, "passed over between two looks")
	eq(SamuraiRules.trod(2, 0, 0, -50, 0, 50, 0, 20), false, "teleported across")
	for yaw = 0, 6 do
		local three = SamuraiRules.pick(Config, SamuraiRules.scatter(Config, yaw))
		eq(#three, 3)
		for a = 1, 3 do
			for b = a + 1, 3 do
				local far = math.sqrt((three[a].x - three[b].x) ^ 2 + (three[a].z - three[b].z) ^ 2)
				eq(far >= Config.CaltropApart - 1e-6, true, "apart")
			end
		end
	end
	eq(SamuraiRules.pick(Config, { { x = 0, z = 0 }, { x = 9, z = 0 } }), nil, "three or none")
end)
test("Samurai shop: trophies once, Robux once per receipt", function()
	local item = Catalog.find("taunt", "GreatSamurai")
	eq(item.trophies, 150)
	eq(Config.SamuraiRobux, 1000)
	local profile = ProfileRules.fresh(7)
	profile.trophies = 149
	eq(select(2, ProfileRules.buy(profile, "GreatSamurai", "a", 1)), "Insufficient")
	profile.trophies = 320
	local bought = ProfileRules.buy(profile, "GreatSamurai", "a", 1)
	eq(bought.trophies, 170)
	eq(ProfileRules.owned(bought, {}, false).items.GreatSamurai, true)
	eq(select(2, ProfileRules.buy(bought, "GreatSamurai", "b", 2)), "Owned")
	eq(ProfileRules.buy(bought, "GreatSamurai", "a", 3).trophies, 170, "a retry is free")
	eq(Collection.count(ProfileRules.read(bought, 7).copies, "GreatSamurai"), 1)
	local paid = ProfileRules.receipt(bought, "GreatSamurai", "R1", 1000, 4)
	eq(paid.trophies, 170, "Robux costs no trophies")
	eq(ProfileRules.receipt(paid, "GreatSamurai", "R1", 1000, 5), nil, "the same receipt")
	eq(ProfileRules.receipt(ProfileRules.read(paid, 7), "GreatSamurai", "R1", 1000, 5), nil, "after a reload")
	eq(ProfileRules.hasReceipt(paid, "R1"), true)
	eq(Collection.count(paid.copies, "GreatSamurai"), 2)
	-- One traded away never comes back by loading, though its receipt stays.
	paid.copies = {}
	local read = ProfileRules.read(paid, 7)
	eq(Collection.count(read.copies, "GreatSamurai"), 0, "traded away stays away")
	eq(ProfileRules.owned(read, {}, false).items.GreatSamurai, nil)
end)
test("Samurai trade: always needs Roblox's yes for both", function()
	local copy = { kind = "taunt", item = "GreatSamurai", origin = "Earned" }
	eq(Collection.refusal(copy, false), "Paid")
	eq(Collection.refusal(copy, true), nil)
	copy.hold = "T1"
	eq(Collection.refusal(copy, true), "Reserved")
	eq(Collection.refusal({ kind = "taunt", item = "Angel", origin = "Earned" }, true), "Bound")
end)
test("Samurai round: a blocked hit is no tag, and a wound can end it", function()
	local w = world()
	w.toHunt(4)
	local seen
	w.judge = function(_, _, attack)
		seen = attack
		return "Blocked"
	end
	eq(#w.machine:tagMany(w.machine.roundId, w.machine.seekerId, { 2 }, "Dash:3"), 0)
	eq(seen, "Dash:3")
	eq(w.machine:isActive(2, "Hider"), true)
	w.judge = nil
	local id = w.machine.roundId
	eq(w.machine:wound("old", 2, 0.3, true), false)
	eq(w.machine:wound(id, w.machine.seekerId, 0.3, true), false, "not the Beast itself")
	eq(w.machine:wound(id, 2, 0.3, true), true)
	eq(w.machine.beastHealth, Config.BeastHealth * 0.7)
	for _ = 1, 3 do
		w.machine:wound(id, 2, 0.02, false)
	end
	eq(w.machine.beastHealth, 6.4, "no crumbs")
	w.machine:wound(id, 2, 0.3, true)
	w.machine:wound(id, 2, 0.3, true)
	w.machine:wound(id, 2, 0.3, true)
	eq(w.machine.beastHealth, 0)
	eq(w.machine.phase, "RoundEnd")
	eq(w.machine:wound(id, 2, 0.3, true), false)
end)

print(`rules: {passed} passed, {failed} failed`)
if failed > 0 then
	process.exit(1)
end
