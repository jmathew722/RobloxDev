--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NetNames = require(ReplicatedStorage.Shared.NetNames)

-- Main waits for the folder before anything calls this.
return function(name: string): RemoteEvent
	return (ReplicatedStorage:WaitForChild(NetNames.Folder) :: Instance):WaitForChild(name) :: RemoteEvent
end
