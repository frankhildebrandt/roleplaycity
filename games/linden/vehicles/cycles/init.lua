local Lamps = require("games.linden.vehicles.cycles.lamps")
local cycles = {
    bike = require("games.linden.vehicles.cycles.bike"),
    scooter = require("games.linden.vehicles.cycles.scooter"),
    moped = require("games.linden.vehicles.cycles.moped"),
    motorbike = require("games.linden.vehicles.cycles.motorbike"),
}

for _, spec in pairs(cycles) do
    spec.cycle, spec.track = true, 0
    spec.seatX, spec.lightX, spec.tailX = 0, 0, 0
    Lamps.attach(spec)
end

return cycles
