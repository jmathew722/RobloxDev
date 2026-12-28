-- Run with: lune run tests/rules
local process = require("@lune/process")
local RoundRules = require("../src/shared/RoundRules")
local TimeFormat = require("../src/shared/TimeFormat")
local RoundMachine = require("../src/server/Logic/RoundMachine")
local WeaponRules = require("../src/server/Logic/WeaponRules")
local DetectionRules = require("../src/server/Logic/DetectionRules")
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

local CONFIG = { MinPlayers = 3, MaxPlayers = 5, IntermissionSeconds = 15, HideSeconds = 20, HuntSeconds = 300, ResultsSeconds = 8 }

local function world(seekerIndex)
	local w = { time = 100, ready = {}, log = {}, prepareOk = true }
	w.machine = RoundMachine.new({
		config = CONFIG,
		rules = RoundRules,
		now = function() return w.time end,
		pick = function(n) eq(n, math.min(#w.ready, 5), "pick range") return seekerIndex or 1 end,
		readyIds = function() return table.clone(w.ready) end,
		hooks = {
			prepare = function() table.insert(w.log, "prepare") return w.prepareOk end,
			huntStarted = function() table.insert(w.log, "hunt") end,
			participantOut = function(id, status) table.insert(w.log, `out:{id}:{status}`) end,
			roundEnded = function() table.insert(w.log, "ended") end,
			cleanup = function() table.insert(w.log, "cleanup") end,
			changed = function() end,
		},
	})
	function w.advance(seconds) w.time += seconds w.machine:step() end
	function w.toHide() w.ready = { 1, 2, 3, 4, 5 } w.machine:step() w.advance(15) end
	function w.toHunt() w.toHide() w.advance(20) end
	function w.count(entry) local n = 0 for _, e in w.log do if e == entry then n += 1 end end return n end
	return w
end

test("one or two players never start", function()
	for n = 1, 2 do
		local w = world()
		for i = 1, n do w.ready[i] = i end
		for _ = 1, 50 do w.advance(10) end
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
			for id = 1, size do w.ready[id] = id end
			w.machine:step() w.advance(15)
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
	w.machine:step() w.advance(5)
	w.ready = { 1, 2, 3, 4, 5 }
	w.advance(10)
	eq(w.machine.phase, "HidePhase")
	eq(#w.machine.roster, 5)
end)
test("someone leaving a full intermission does not cancel it", function()
	local w = world()
	w.ready = { 1, 2, 3, 4, 5 }
	w.machine:step() w.advance(5)
	w.ready = { 1, 3, 4, 5 }
	w.advance(10)
	eq(w.machine.phase, "HidePhase")
	eq(#w.machine.roster, 4)
	eq(w.machine.participants[2], nil)
end)
test("two tags win a three-player round", function()
	local w = world()
	w.ready = { 1, 2, 3 }
	w.machine:step() w.advance(15) w.advance(20)
	eq(w.machine:tag(w.machine.roundId, 1, 2), true)
	eq(w.machine.phase, "HuntPhase")
	eq(w.machine:tag(w.machine.roundId, 1, 3), true)
	eq(w.machine.summary.outcome, "SeekerWins")
	eq(w.machine.summary.tags, 2)
end)
test("a sixth ready player is not in the roster", function()
	local w = world()
	w.ready = { 1, 2, 3, 4, 5, 6 }
	w.machine:step() w.advance(15)
	eq(#w.machine.roster, 5)
	eq(w.machine.participants[6], nil)
end)
test("hide phase lasts 20s and rejects tags", function()
	local w = world()
	w.toHide()
	eq(w.machine:tag(w.machine.roundId, 1, 2), false)
	w.advance(19.9) eq(w.machine.phase, "HidePhase")
	w.advance(0.1) eq(w.machine.phase, "HuntPhase")
	eq(w.count("hunt"), 1)
end)
test("four tags win once; duplicate tags do nothing", function()
	local w = world()
	w.toHunt()
	local id = w.machine.roundId
	eq(w.machine:tag(id, 1, 2), true)
	eq(w.machine:tag(id, 1, 2), false, "duplicate")
	eq(w.machine:tag(id, 3, 4), false, "hider as seeker")
	eq(w.machine:tag(id, 1, 1), false, "self")
	eq(w.machine:tag("old", 1, 3), false, "stale round")
	eq(w.machine:tag(id, 1, 99), false, "outsider")
	w.machine:tag(id, 1, 3) w.machine:tag(id, 1, 4) w.machine:tag(id, 1, 5)
	eq(w.machine.phase, "RoundEnd")
	eq(w.machine.summary.outcome, "SeekerWins")
	eq(w.machine.summary.tags, 4)
	eq(w.count("ended"), 1)
end)
test("timer expiry: survivors win and a shot at the deadline is late", function()
	local w = world()
	w.toHunt()
	w.machine:tag(w.machine.roundId, 1, 2)
	w.time = w.machine.deadline
	eq(w.machine:tag(w.machine.roundId, 1, 3), false, "late")
	w.machine:step()
	eq(w.machine.summary.outcome, "HidersSurvive")
	eq(w.machine.summary.survivors, 3)
end)
test("a tag just before the deadline can win", function()
	local w = world()
	w.toHunt()
	for id = 2, 4 do w.machine:tag(w.machine.roundId, 1, id) end
	w.time = w.machine.deadline - 0.001
	eq(w.machine:tag(w.machine.roundId, 1, 5), true)
	eq(w.machine.summary.outcome, "SeekerWins")
end)
test("seeker leaving or dying aborts", function()
	for _, method in { "playerLeft", "playerDied" } do
		local w = world()
		w.toHunt()
		w.machine[method](w.machine, 1)
		eq(w.machine.summary.outcome, "Aborted")
	end
end)
test("hider leaving during hide aborts; during hunt forfeits", function()
	local w = world()
	w.toHide() w.machine:playerLeft(3)
	eq(w.machine.summary.outcome, "Aborted")
	w = world()
	w.toHunt() w.machine:playerLeft(3)
	eq(w.machine.phase, "HuntPhase")
	eq(w.machine.participants[3].status, "Forfeited")
	w.machine:playerDied(4)
	eq(#w.machine:activeHiders(), 2)
end)
test("all forfeits end the round for the seeker", function()
	local w = world()
	w.toHunt()
	for id = 2, 5 do w.machine:playerLeft(id) end
	eq(w.machine.summary.outcome, "SeekerWins")
	eq(w.machine.summary.forfeits, 4)
	eq(w.machine.summary.tags, 0)
end)
test("failed setup aborts", function()
	local w = world()
	w.prepareOk = false
	w.toHide()
	eq(w.machine.phase, "RoundEnd")
	eq(w.machine.summary.outcome, "Aborted")
end)
test("ten rounds in a row leave no stale state", function()
	local w = world()
	local seen = {}
	for _ = 1, 10 do
		w.toHunt()
		eq(w.machine.phase, "HuntPhase")
		eq(seen[w.machine.roundId], nil, "round id reuse")
		seen[w.machine.roundId] = true
		w.advance(300) w.advance(8)
		eq(w.machine.phase, "WaitingForPlayers")
		eq(#w.machine.roster, 0)
		eq(w.machine.seekerId, nil)
	end
	eq(w.count("cleanup"), 10)
end)
test("aim validation", function()
	local nan = 0 / 0
	for _, bad in { { nan, 0, 0 }, { math.huge, 0, 0 }, { 0, 0, 0 }, { 2, 0, 0 }, { 0.5, 0, 0 }, { 1e200, 1e200, 0 } } do
		eq(WeaponRules.normalizeAim(bad[1], bad[2], bad[3]), nil)
	end
	eq(WeaponRules.normalizeAim(1.02, 0, 0), 1)
end)
test("shot cooldown and deadline", function()
	eq(WeaponRules.canFire(10, 10.01, 99), false)
	eq(WeaponRules.canFire(10.01, 10.01, 99), true)
	eq(WeaponRules.canFire(99, 0, 99), false)
end)
test("scan cooldown is 20s from activation and the result is a snapshot", function()
	local position = { 1 }
	local result = DetectionRules.buildResult("r", 1, 50, 3, 20, { { position = position, floorId = "Upper" } })
	eq(result.expiresAt, 53)
	eq(result.nextScanAt, 70)
	eq(#result.markers, 1)
	eq(DetectionRules.canScan(69.9, result.nextScanAt, 999), false)
	eq(DetectionRules.canScan(70, result.nextScanAt, 999), true)
	eq(DetectionRules.canScan(999, result.nextScanAt, 999), false)
end)
test("rate limiter", function()
	local now = 0
	local limiter = RateLimiter.new(5, 3, function() return now end)
	for _ = 1, 3 do eq(limiter:allow("a"), true) end
	eq(limiter:allow("a"), false)
	eq(limiter:allow("b"), true)
	now = 0.2
	eq(limiter:allow("a"), true)
end)
test("clock format", function()
	eq(TimeFormat.clock(300), "5:00")
	eq(TimeFormat.clock(59.2), "1:00")
	eq(TimeFormat.clock(-3), "0:00")
end)

print(`rules: {passed} passed, {failed} failed`)
if failed > 0 then process.exit(1) end
