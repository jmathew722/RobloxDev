--!strict
-- The developers' challenge tests. A client only asks; for anybody else the server answers with nothing.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NetNames = require(ReplicatedStorage.Shared.NetNames)
local ClientState = require(script.Parent.Parent.ClientState)
local remote = require(script.Parent.Parent.Net)
local Theme = require(script.Parent.Parent.UI.Theme)
local HUDController = require(script.Parent.HUDController)

local AdminRunController = {}

AdminRunController.state = nil :: any
local challenge, mode = "King", "Qualifying"
local endAsked = 0

local TITLES: { [string]: string } = { King = "King's Challenge", Wild = "Call of the Wild" }

local function draw()
	local ui, data = HUDController.ui.tests, AdminRunController.state
	local run = data and data.run
	ui.state.Text = if run
		then `TEST RUN: {TITLES[run.challenge]}, {string.lower(run.mode)}. {run.state}.\n{run.text}`
		else "Test runs are unranked: nothing you win or lose here is saved, for you or anybody else."
	for name, button in ui.challenges do
		button.Text = TITLES[name]
		button.BackgroundColor3 = if name == challenge then Theme.blue:Lerp(Theme.ink, 0.45) else Theme.panel
	end
	for name, button in ui.modes do
		button.Text = if name == "Qualifying" then "As an ordinary round" else "As practice"
		button.BackgroundColor3 = if name == mode then Theme.blue:Lerp(Theme.ink, 0.45) else Theme.panel
	end
	local wild = run and run.wild == "Active"
	for name, button in ui.rounds do
		button.Text = `Round: {string.lower(name)}`
		button.TextTransparency = if wild then 0 else 0.6
	end
	ui.commands.End.Text = if os.clock() < endAsked then "Really end it?" else "End"
	ui.commands.End.TextTransparency = if run then 0 else 0.6
	ui.commands.Restart.TextTransparency = if run then 0 else 0.6
end

function AdminRunController.init()
	local ui = HUDController.ui.tests
	local function ask(action: string, what: any?, how: any?)
		remote(NetNames.RequestAdminRun):FireServer(action, what or false, how or false)
	end
	remote(NetNames.AdminRunState).OnClientEvent:Connect(function(data)
		AdminRunController.state = data
		HUDController.setAdmin(data.admin == true)
		draw()
	end)
	for name, button in ui.challenges do
		button.Activated:Connect(function()
			challenge = name
			draw()
		end)
	end
	for name, button in ui.modes do
		button.Activated:Connect(function()
			mode = name
			draw()
		end)
	end
	for name, button in ui.rounds do
		button.Activated:Connect(function()
			ask("Round", name)
		end)
	end
	ui.commands.Start.Activated:Connect(function()
		ask("Start", challenge, mode)
	end)
	ui.commands.Restart.Activated:Connect(function()
		ask("Restart")
	end)
	ui.commands.End.Activated:Connect(function()
		if not (AdminRunController.state and AdminRunController.state.run) then
			return
		elseif os.clock() < endAsked then
			endAsked = 0
			ask("End")
		else
			endAsked = os.clock() + 3
			task.delay(3.1, draw)
			draw()
		end
	end)
	-- Asked once the server is listening, and again now and then: the list of developers may change.
	task.spawn(function()
		while true do
			if ClientState.snapshot.revision >= 0 then
				ask("Look")
				task.wait(60)
			end
			task.wait(1)
		end
	end)
	draw()
end

return AdminRunController
