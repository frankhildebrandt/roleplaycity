local Downpipes = require("games.linden.scenery.buildings.downpipes")
local Water = require("games.linden.scenery.fountains.water")
-- Downpipes spit the rain of the roof on the pavement, where it runs away from the wall.
local mouth, width, lift = 0.17, 0.24, 0.012
local jet = {count = 26, width = 0.011, spread = 0.10, cover = 0.8}
-- Metres from the wall and how much of the strip the water fills there. It dries up at the end.
local rill = {{0.12, 0.05}, {0.26, 0.75}, {0.60, 0.65}, {1.15, 0.45}}

local function spread(g, ground, x, z, u, v)
    for i = 2, #rill do
        local a, b, reach = rill[i-1], rill[i], rill[#rill][1]
        local x1, z1, x2, z2 = x + a[1]*u, z + a[1]*v, x + b[1]*u, z + b[1]*v
        local y1, y2 = ground(x1, z1) + lift, ground(x2, z2) + lift
        for side = -width, width, 2 * width do
            g:stream(x1, y1, z1, x2, y2, z2, side * v, side * u, reach - a[1], reach - b[1], a[2], b[2])
        end
    end
end

return function(g, cell, ground)
    for _, b in ipairs(cell.buildings or {}) do
        Downpipes.visit(b, function(x, z, u, v)
            x, z = cell.x + x + 0.05 * u, cell.z + z + 0.05 * v
            local y, water = ground(x + 0.2 * u, z + 0.2 * v), Water.new(x, z, g)
            local dx, dz = water:jet(0, y + mouth, 0, 0.8 * u, 0.1, 0.8 * v, y, jet)
            water:splash(dx, y + 0.005, dz, 0.12, 0.16)
            spread(g, ground, x, z, u, v)
        end)
    end
end
