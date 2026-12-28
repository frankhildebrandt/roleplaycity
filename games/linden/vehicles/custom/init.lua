local Wheel = require("games.linden.vehicles.custom.wheel")
local Wraps = require("games.linden.vehicles.custom.wraps")
local Roof = require("games.linden.vehicles.custom.roof")
local markings = require("games.linden.vehicles.custom.markings")
local Custom = {
    rims = Wheel.names,
    wraps = Wraps.names,
    services = {"Privat", "Polizei", "Taxi", "Gewerbe"},
    wheel = Wheel.build,
    beacons = Roof.beacons,
}

function Custom.finish(g, spec, level, wrap, service, colour)
    markings(g, spec, level, wrap, service, colour)
    if service > 1 then Roof.add(g, spec, level, service) end
end

return Custom
