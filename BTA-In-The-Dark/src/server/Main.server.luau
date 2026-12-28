--!strict
local Services = script.Parent.Services
local NetworkService = require(Services.NetworkService)
local MapService = require(Services.MapService)
local RoundService = require(Services.RoundService)
local WeaponService = require(Services.WeaponService)
local DetectionService = require(Services.DetectionService)

NetworkService.init()
MapService.init()
RoundService.init(WeaponService, DetectionService)
WeaponService.start(RoundService, DetectionService.takeMarker)
DetectionService.start(RoundService)
RoundService.start()
print("[BTA] server ready")
