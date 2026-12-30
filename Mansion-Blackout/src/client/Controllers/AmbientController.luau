--!strict
-- Leaves and drapes near the camera drift a little, all the time and all alike, so that a moving one never
-- means that somebody is there. Only on this screen, only what touches nothing, and only a few at once.
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local ClientState = require(script.Parent.Parent.ClientState)
local Quality = require(script.Parent.Parent.Quality)
local Theme = require(script.Parent.Parent.UI.Theme)

local AmbientController = {}

local NEAR, MOST = 42, 60
local HIGH_NEAR, HIGH_MOST = 60, 100
local EVERY = 1 / 30 -- seconds between moves
AmbientController.count = 0 -- how many are moving; the Studio tests read it

type Item = { part: BasePart, base: CFrame, leaf: boolean, phase: number }
type Near = { part: BasePart, away: number, leaf: boolean }
local moving: { [BasePart]: Item } = {}

local function rest(item: Item)
	moving[item.part] = nil
	if item.part.Parent then
		item.part.CFrame = item.base
	end
end

local function choose()
	local camera = workspace.CurrentCamera
	local wanted: { Near } = {}
	local high = Quality.level() == "High"
	local near, most = if high then HIGH_NEAR else NEAR, if high then HIGH_MOST else MOST
	if camera and Quality.rich() and not Theme.reducedFlashes and not ClientState.viewingHunter() then
		local eye = camera.CFrame.Position
		for _, tag in { "Foliage", "Drape" } do
			for _, part in CollectionService:GetTagged(tag) do
				if part:IsA("BasePart") and part:IsDescendantOf(workspace) then
					local item = moving[part]
					local away = ((if item then item.base.Position else part.Position) - eye).Magnitude
					if away < near then
						table.insert(wanted, { part = part, away = away, leaf = tag == "Foliage" })
					end
				end
			end
		end
		table.sort(wanted, function(a: Near, b: Near)
			return a.away < b.away
		end)
	end
	local keep: { [BasePart]: boolean } = {}
	for index = 1, math.min(most, #wanted) do
		local part = wanted[index].part
		keep[part] = true
		if not moving[part] then
			local at = part.Position
			moving[part] = {
				part = part,
				base = part.CFrame,
				leaf = wanted[index].leaf,
				phase = (at.X * 0.37 + at.Y * 0.61 + at.Z * 0.23) % (2 * math.pi),
			}
		end
	end
	local count = 0
	for part, item in moving do
		if keep[part] then
			count += 1
		else
			rest(item)
		end
	end
	AmbientController.count = count
end

local function sway(clock: number)
	local parts: { BasePart }, frames: { CFrame } = {}, {}
	for part, item in moving do
		local wave = math.sin(clock * 0.9 + item.phase) + 0.4 * math.sin(clock * 1.7 + item.phase * 2)
		table.insert(parts, part)
		if item.leaf then
			table.insert(frames, item.base * CFrame.Angles(wave * 0.05, 0, wave * 0.03))
		else
			-- Hangs from its top.
			local top = CFrame.new(item.base.Position + Vector3.new(0, part.Size.X / 2, 0))
			table.insert(
				frames,
				top * CFrame.Angles(wave * 0.004, 0, wave * 0.004) * top:ToObjectSpace(item.base)
			)
		end
	end
	if #parts > 0 then
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

function AmbientController.init()
	local chooseAt, moveAt = 0, 0
	RunService.Heartbeat:Connect(function()
		local clock = os.clock()
		if clock >= chooseAt then
			chooseAt = clock + 0.5
			choose()
		end
		if clock >= moveAt then
			moveAt = clock + EVERY
			sway(clock)
		end
	end)
end

return AmbientController
