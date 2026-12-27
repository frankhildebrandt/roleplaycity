-- Standalone local demonstration. Leave the regular island and workshop plan untouched.
local Linden = require("games.linden")
local station = require("games.linden.placements.polizei")
local Doors = require("games.linden.placements.polizei.tueren")
local plot = require("games.linden.island.atlas").targets.B05
local objects = require("games.linden.placements.base")()
local demo = {
    id = "polizei", title = "Lindenholm  ·  Drei Wachen", layout = Linden.layout.withObjects(objects),
    sites = {
        stadt = {x = plot.x, z = plot.z - 9},
        land = {x = plot.x - 18, z = plot.z - 5, yaw = 24},
        posten = {x = plot.x + 16, z = plot.z - 4, yaw = -26},
    },
}

Doors.enable(objects, demo.layout.extent)
for _, name in ipairs({"stadt", "land", "posten"}) do
    station(objects, name, demo.sites[name])
end

local square = objects:group(plot)
square:row("polizei_pflaster", {x = -6, z = -2.91, count = 4, dx = 4})
square:row("polizei_pflaster", {x = -2, z = 1.09, count = 2, dx = 4})
square:place("kiefer", {x = -10.36, z = -4.25, scale = 0.79})
square:place("kiefer", {x = 11.47, z = -5.38, scale = 0.74})
for _, side in ipairs({-1, 1}) do
    square:place("bank", {x = 6.25 * side, z = -2.85, yaw = -90 * side})
    square:row("kiefer", {x = 11 * side, z = -11.8, count = 3, dz = -6.73})
    square:row("kiefer", {x = 25.85 * side, z = 1.1, count = 3, dz = -6.55, scale = 1.16})
end
square:row("kiefer", {x = -6, z = -37.5, dx = 6.38, count = 3, scale = 1.18})

local lanes = {-0.5, 0.5, -1.5, 1.5}

function demo.spawn(id, name)
    local player = Linden.spawn(id, name)
    player.x = plot.x + lanes[(id - 1) % #lanes + 1]
    player.z = plot.z + math.floor((id - 1) / #lanes) * .9
    player.yaw = 0
    return player
end

return setmetatable(demo, {__index = Linden})
