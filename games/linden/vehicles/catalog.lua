local Chassis = require("games.linden.vehicles.chassis")
local Luv = require("games.linden.vehicles.luv")
local sielwerk = require("games.linden.vehicles.sielwerk")
local utility = require("games.linden.vehicles.utility")
local transit = require("games.linden.vehicles.transit")
local softtops = require("games.linden.vehicles.convertibles")
local cycles = require("games.linden.vehicles.cycles")
local supersport = require("games.linden.vehicles.supersport")
local tordalk = require("games.linden.vehicles.tordalk")

-- Stable garage IDs. The original four liveries share the same chassis and upgrades.
local models = {
    Chassis, Luv, sielwerk.vesper, sielwerk.foerde, utility.suv, utility.pickup,
    utility.minivan, transit.truck, transit.bus, softtops.roadster, softtops.cabrio,
    cycles.bike, cycles.scooter, cycles.moped, cycles.motorbike,
    supersport, transit.ambulance, tordalk.saebler, tordalk.sterntaucher, tordalk.skua,
}

-- Brakes in m/s². A limit in m/s is the speed the maker or the law allows. Cycles also name their launch in m/s².
local function handling(spec, brake, limit, acceleration)
    spec.brake, spec.limit, spec.acceleration = brake, limit, acceleration
    spec.extent = math.sqrt(spec.halfWidth^2 + spec.halfLength^2)
end

handling(Chassis, 10)
handling(Luv, 10)
handling(sielwerk.vesper, 10.4)
handling(sielwerk.foerde, 10)
handling(utility.suv, 9.3)
handling(utility.pickup, 9)
handling(utility.minivan, 9)
handling(transit.truck, 7.5, 27)
handling(transit.bus, 7.2, 28)
handling(softtops.roadster, 11)
handling(softtops.cabrio, 10.5)
handling(cycles.bike, 6, 9, 2.25)
handling(cycles.scooter, 5.7, 5.55, 2.8)
handling(cycles.moped, 7.4, 12.5, 3.7)
handling(cycles.motorbike, 10.5, 60, 7.4)
handling(supersport, 11.6)
handling(transit.ambulance, 8.6, 38)
handling(tordalk.saebler, 11.1)
handling(tordalk.sterntaucher, 11.4)
handling(tordalk.skua, 12.6)

return models
