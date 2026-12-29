local Chassis = require("games.linden.vehicles.chassis")
local touring = require("games.linden.vehicles.touring")
local utility = require("games.linden.vehicles.utility")
local transit = require("games.linden.vehicles.transit")
local softtops = require("games.linden.vehicles.convertibles")
local cycles = require("games.linden.vehicles.cycles")
local Cabin = require("games.linden.vehicles.cabin")

-- Stable garage IDs. The original four liveries share the same chassis and upgrades.
local models = {
    Chassis, touring.compact, touring.sedan, touring.wagon, utility.suv, utility.pickup,
    utility.minivan, transit.truck, transit.bus, softtops.roadster, softtops.cabrio,
    cycles.bike, cycles.scooter, cycles.moped, cycles.motorbike,
}

local function handling(spec, limit, acceleration, brake)
    spec.limit, spec.acceleration, spec.brake = limit, acceleration, brake
    spec.extent = math.sqrt(spec.halfWidth^2 + spec.halfLength^2)
end

handling(Chassis, 20, 4.2, 10)
handling(touring.compact, 18, 4.7, 10)
handling(touring.sedan, 20, 4.6, 10.4)
handling(touring.wagon, 20, 4.1, 10)
handling(utility.suv, 19, 3.8, 9.3)
handling(utility.pickup, 18, 3.6, 9)
handling(utility.minivan, 18, 3.5, 9)
handling(transit.truck, 16, 2.45, 7.5)
handling(transit.bus, 15, 2.1, 7.2)
handling(softtops.roadster, 20, 6.1, 11)
handling(softtops.cabrio, 20, 5.2, 10.5)
handling(cycles.bike, 7.5, 2.25, 6)
handling(cycles.scooter, 5.55, 2.8, 5.7)
handling(cycles.moped, 12.5, 3.7, 7.4)
handling(cycles.motorbike, 20, 6.4, 10.5)

for _, spec in ipairs(models) do
    if spec == transit.bus then Cabin.bus(spec)
    elseif spec == touring.compact then Cabin.car(spec, "coupe")
    elseif spec == utility.suv or spec == utility.minivan then Cabin.car(spec, "bench")
    else Cabin.car(spec) end
end

return models
