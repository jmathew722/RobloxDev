--!strict
-- A Hider's Taunt Role, the Mini Beast's alert, the Angel's protection and the King's Challenge punch.
-- Remembers what the server said, sends what the player asks for, and tells the HUD which buttons exist.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local FlashToss = require(ReplicatedStorage.Shared.FlashToss)
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local TauntRules = require(ReplicatedStorage.Shared.TauntRules)
local Types = require(ReplicatedStorage.Shared.Types)
local ClientState = require(script.Parent.Parent.ClientState)
local remote = require(script.Parent.Parent.Net)

local RoleController = {}

export type Button = {
	id: string,
	text: string,
	readyAt: number, -- server time
	length: number, -- of the wait
	activeUntil: number,
	activeLength: number,
	innerUntil: number?, -- a second, shorter window inside the active one
	innerLength: number?,
	pips: number?, -- filled
	pipsOf: number?,
	enabled: boolean,
}

RoleController.reach = 0 -- how far away the aimed point is, sideways; for the aim bar
RoleController.state = nil :: Types.RoleState?
RoleController.candidate = nil :: (() -> string?)? -- who an Angel would protect
RoleController.onNote = nil :: ((string) -> ())?

local sequence = 0
local askedAt = 0 -- a device was asked for and the answer is still on its way

-- The state, when it belongs to the round and role on screen.
local function current(): Types.RoleState?
	local state, s = RoleController.state, ClientState.snapshot
	if
		state
		and state.roundId == s.roundId
		and s.phase == "HuntPhase"
		and s.status == "Active"
		and state.status == "Active"
		and ClientState.now() < s.deadline
	then
		return state
	end
	return nil
end
RoleController.current = current

local function send(action: string, payload: any?)
	local state = current()
	if state then
		sequence += 1
		remote(NetNames.RequestRoleAction):FireServer(
			state.roundId,
			state.revision,
			sequence,
			action,
			payload or false
		)
	end
end

-- An Angel's NORMAL or SLOW.
function RoleController.fly(mode: string)
	send("Fly", { mode = mode })
end

function RoleController.isAiming(): boolean
	local state = current()
	return state ~= nil and state.role == "Hider" and state.injector.state == "Aiming"
end

-- What is being thrown, by its numbers: a syringe or a Flashbang.
function RoleController.isFlash(): boolean
	local state = RoleController.state
	return state ~= nil and state.taunt == "Flashbang"
end

local function numbers(): any
	return if RoleController.isFlash() then FlashToss.profile(Config) else Config
end

function RoleController.range(): number
	return numbers().InjectorRange
end

-- The buttons that sit apart from the main one, on their own key.
local SLOTS: { [string]: string } = { Scream = "RoleA", Aim = "RoleA", Caltrops = "RoleA", Black = "RoleC" }
function RoleController.slotOf(id: string): string
	return SLOTS[id] or "RoleB"
end

-- A Samurai's armour: whole, cracked, or not a Samurai at all.
function RoleController.armor(): boolean?
	local state = current()
	return if state and state.role == "Hider" and state.samurai then state.samurai.armor else nil
end

-- Where the middle of the screen is, seen from the player's own body.
local function aimed(range: number): Vector3?
	local camera, character = workspace.CurrentCamera, Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not camera or not root or not root:IsA("BasePart") then
		return nil
	end
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { character :: Instance }
	local ahead, at = camera.CFrame.LookVector, camera.CFrame.Position
	local begin = at + ahead * (at - root.Position).Magnitude
	local hit = workspace:Raycast(begin, ahead * range, params)
	local offset = (if hit then hit.Position else begin + ahead * range) - root.Position
	return if offset.Magnitude > 2 then offset.Unit else ahead
end

-- Which way a throw goes: an arc that lands on whatever the middle of the screen is on. Also where the
-- thrower stands, and whether the arc gets there at all.
function RoleController.aim(): (Vector3?, Vector3?, boolean)
	local config = numbers()
	local camera = workspace.CurrentCamera
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not camera or not root or not root:IsA("BasePart") then
		return nil, nil, false
	end
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { character :: Instance }
	local look = camera.CFrame.LookVector
	-- Start the look past the player's own back, so nothing behind them is ever the target.
	local begin = camera.CFrame.Position + look * (camera.CFrame.Position - root.Position).Magnitude
	local hit = workspace:Raycast(begin, look * config.InjectorRange, params)
	local target = if hit then hit.Position else begin + look * config.InjectorRange
	local origin = root.Position + Vector3.new(0, 1.2, 0)
	local offset = target - origin
	local flat = Vector3.new(offset.X, 0, offset.Z)
	local level = look * Vector3.new(1, 0, 1)
	local ahead = if flat.Magnitude > 0.5
		then flat.Unit
		elseif level.Magnitude > 1e-3 then level.Unit
		else root.CFrame.LookVector
	-- Twice: the syringe starts a little way along the very direction being worked out.
	local limit = math.rad(config.InjectorMaxPitch)
	local pitch, reaches = 0, false
	for _ = 1, 3 do
		local across = flat.Magnitude - math.cos(pitch) * 0.8
		local up = offset.Y - math.sin(pitch) * 0.8
		pitch = math.clamp(TauntRules.solve(config, across, up), -limit, limit)
		reaches = TauntRules.reaches(config, across, up)
	end
	local direction = ahead * math.cos(pitch) + Vector3.new(0, math.sin(pitch), 0)
	-- Looking at nothing that near is out of reach too, however far the arc would carry.
	return root.Position, direction.Unit, reaches and hit ~= nil
end

-- Changes whenever the set of controls does, so that a held key never carries over. "" for none.
function RoleController.key(): string
	local duel = ClientState.duel
	if duel then
		return if duel.state == "Fight" then duel.id else ""
	end
	local state = current()
	if not state or #RoleController.buttons() == 0 then
		return ""
	end
	return `{state.roundId}{state.revision}{state.role}`
end

-- Which buttons this player has right now, in order. Empty for a plain Hider.
function RoleController.buttons(): { Button }
	local duel = ClientState.duel
	if duel then
		if duel.state ~= "Fight" then
			return {}
		end
		return {
			{
				id = "Punch",
				text = "PUNCH",
				readyAt = duel.punchReadyAt,
				length = Config.PunchRecoverySeconds,
				activeUntil = 0,
				activeLength = 1,
				enabled = true,
			},
		}
	end
	local state = current()
	if not state then
		return {}
	end
	local function button(id: string, text: string, readyAt: number, length: number): Button
		return {
			id = id,
			text = text,
			readyAt = readyAt,
			length = length,
			activeUntil = 0,
			activeLength = 1,
			enabled = true,
		}
	end
	if state.role == "Mini" then
		local alert = button("Alert", "ALERT", state.alertReadyAt, Config.AlertCooldownSeconds)
		alert.activeUntil, alert.activeLength = state.alertUntil, Config.AlertRevealSeconds
		return { alert }
	elseif state.role == "Angel" then
		return { button("Protect", "PROTECT", state.protectReadyAt, Config.ProtectCooldownSeconds) }
	elseif state.role ~= "Hider" then
		return {}
	elseif state.taunt == "ShoutSlap" then
		local scream = button("Scream", "SCREAM", state.screamReadyAt, Config.ScreamCooldownSeconds)
		scream.activeUntil, scream.activeLength = state.screamUntil, Config.ScreamSeconds
		scream.innerUntil, scream.innerLength = state.exposedUntil, Config.ScreamRevealSeconds
		local punch = button("Punch", "PUNCH", state.punchReadyAt, Config.PunchRecoverySeconds)
		punch.pips, punch.pipsOf = Config.PunchesEach - state.punches, Config.PunchesEach
		punch.enabled = state.punches < Config.PunchesEach
		return { scream, punch }
	elseif state.taunt == "Extractor" and not state.seatTaken then
		local aiming = state.injector.state == "Aiming"
		local aim = button(
			"Aim",
			if aiming then "PUT AWAY" else "AIM",
			if state.injector.state == "Recovering" then state.injector.readyAt else 0,
			Config.InjectorRecoverySeconds
		)
		aim.pips, aim.pipsOf = state.injector.hits, Config.InjectorHits
		return if aiming then { aim, button("Throw", "THROW", 0, 1) } else { aim }
	elseif state.taunt == "SelfDestruct" then
		local plant = button("Plant", if state.bombSpent then "USED" else "BLAST", 0, 1)
		plant.activeUntil, plant.activeLength = state.plantedUntil, Config.BombFuseSeconds
		plant.enabled = not state.bombSpent
		return { plant }
	elseif state.samurai then
		local kit = state.samurai
		local function once(id: string, text: string, spent: boolean): Button
			local item = button(id, if spent then "USED" else text, 0, 1)
			item.enabled = not spent
			return item
		end
		local list = { once("Caltrops", "CALTROPS", kit.caltrops), once("Slash", "SLASH", kit.slash) }
		if kit.sword then
			-- Three dots: armour cracked, slash used, caltrops thrown.
			local black = once("Black", if kit.ready then "BLACK\nSLASH" else "LOCKED", kit.black)
			black.enabled = kit.ready
			black.pips, black.pipsOf = kit.met, 3
			table.insert(list, black)
		end
		return list
	elseif state.taunt == "Dash" then
		return { button("Burst", "DASH", state.burstReadyAt, Config.BurstCooldownSeconds) }
	elseif state.taunt == "Flashbang" then
		if state.flashSpent then
			local used = button("Aim", "USED", 0, 1)
			used.enabled = false
			return { used }
		end
		local aiming = state.injector.state == "Aiming"
		local aim = button("Aim", if aiming then "PUT AWAY" else "AIM", 0, 1)
		return if aiming then { aim, button("Throw", "THROW", 0, 1) } else { aim }
	elseif state.taunt == "Angel" then
		if not state.armed then
			return { button("Arm", "ARM", 0, 1) }
		elseif ClientState.now() < state.armedUntil then
			local arm = button("Arm", "ARMED", 0, 1)
			arm.activeUntil, arm.activeLength = state.armedUntil, Config.ArmSeconds
			arm.enabled = false
			return { arm }
		end
	end
	return {}
end

function RoleController.press(id: string)
	local duel = ClientState.duel
	if duel then
		if id == "Punch" then
			remote(NetNames.RequestDuel):FireServer("Punch", duel.id, false)
		end
		return
	end
	if id == "Protect" then
		local key = if RoleController.candidate then RoleController.candidate() else nil
		send(id, if key then { target = key } else nil)
		return
	end
	local state = current()
	if state and id == "Plant" then
		if state.bombSpent then
			if ClientState.now() >= state.plantedUntil and RoleController.onNote then
				RoleController.onNote("Self-Destruct already used this round.")
			end
		elseif os.clock() - askedAt > 1 then
			askedAt = os.clock()
			send(id)
		end
		return
	elseif id == "Aim" then
		if RoleController.isFlash() and state and state.flashSpent then
			return
		end
		send(if RoleController.isAiming() then "Cancel" else "Aim")
	elseif id == "Black" then
		local kit = state and state.samurai
		local direction = aimed(Config.BlackRange)
		if kit and kit.ready and direction then
			send(id, { aim = direction })
		elseif kit and not kit.black and RoleController.onNote then
			RoleController.onNote("First: lose your armour, use SLASH and throw CALTROPS.")
		end
	elseif id == "Throw" then
		local _, direction = RoleController.aim()
		if state and direction and RoleController.isAiming() then
			-- Named by its aim, so a doubled press throws once.
			send("Launch", { aim = direction, session = state.injector.session })
		end
	else
		send(id)
	end
end

function RoleController.cancel()
	if RoleController.isAiming() then
		send("Cancel")
	end
end

function RoleController.init()
	remote(NetNames.RoleState).OnClientEvent:Connect(function(state: Types.RoleState)
		local old = RoleController.state
		if old and old.roundId == state.roundId and state.revision < old.revision then
			return
		end
		RoleController.state = state
		askedAt = 0
		if state.note and RoleController.onNote then
			RoleController.onNote(state.note)
		end
	end)
	remote(NetNames.DuelState).OnClientEvent:Connect(function(state: Types.DuelState)
		ClientState.setDuel(if state.state == "Closed" then nil else state)
	end)
	ClientState.onChange(function(new, old)
		if new.roundId ~= old.roundId then
			RoleController.state = nil
		end
	end)
end

return RoleController
