--!strict
local Services = script.Parent.Services
local AvatarService = require(Services.AvatarService)
local NetworkService = require(Services.NetworkService)
local MapService = require(Services.MapService)
local RoundService = require(Services.RoundService)

NetworkService.init()
MapService.init()
AvatarService.init()
RoundService.init()
RoundService.start()
print("[Mansion] server ready")
