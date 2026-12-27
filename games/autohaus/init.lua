local Linden = require("games.linden")
local lot = require("games.linden.island.atlas").targets.B06
local objects = require("games.linden.placements.base")()

-- Keep this local example independent of the workshop file and the regular island.
local site = require("games.linden.placements.autohaus")(objects, {x = lot.x, z = lot.z - 13})
for i, point in ipairs({{-19, 3}, {-17, -3}, {-20, -8}, {-16, -16}, {-13, -22},
                       {-5, -26}, {4, -26}, {12, -24}, {18, -21}, {24, -18}, {24, -3}}) do
    site:place("kiefer", {x = point[1], z = point[2], yaw = 69 * i, scale = 0.83 + 0.12 * (i % 5)})
end

local Demo = setmetatable({
    id = "autohaus", title = "Autohaus Lindenholm",
    layout = Linden.layout.withObjects(objects), site = site,
}, {__index = Linden})

function Demo.spawn(id, name)
    local player = Linden.spawn(id, name)
    player.x = lot.x + (id % 2 == 1 and -1 or 1) * (0.54 + math.floor((id - 1) % 4 / 2))
    player.z = lot.z + math.floor((id - 1) / 4) * 0.95
    player.yaw = 0
    return player
end

return Demo
