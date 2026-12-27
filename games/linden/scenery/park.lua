local Materials = require("games.linden.scenery.materials")
local Props = require("games.linden.scenery.props")
local concrete = Materials.concrete
local stone, bronze, water = concrete + 0xe6ceb0, 0x48776e, 0x0353a6ac

local function basin(g, y, radius)
    local x, z = 0, -5.5
    g:tube(x, y, z, x, y + 0.18, z, radius - 0.12, radius, 24, stone)
    g:tube(x, y + 0.18, z, x, y + 0.22, z, radius - 0.19, radius - 0.19, 24, water)
end

local function jets(g)
    for i = 1, 8 do
        local dx, dz = math.sin(i * math.pi / 4), math.cos(i * math.pi / 4)
        local x, y, z = dx, 1.77, -5.5 + dz
        for step = 1, 8 do
            local t = step / 8
            local tx, ty, tz = dx * (1 + t * 1.18), 1.77 + 0.86 * t - 2.15 * t * t, -5.5 + dz * (1 + t * 1.18)
            g:tube(x, y, z, tx, ty, tz, 0.036, 0.038, 5, 0x019bdbdd)
            x, y, z = tx, ty, tz
        end
        g:oval(x, 0.47, z, 0.17, 0.1, 0.17, 7, 0x01b9e3df)
    end
end

return function(g, cell, detail)
    g:tube(0, -0.07, -5.5, 0, 0.004, -5.5, 7.7, 7.7, 32, concrete + 0xb7af9c)
    g:tube(0, 0.005, -5.5, 0, 0.015, -5.5, 7.4, 7.4, 32, concrete + 0xe3d5bc)
    g:tube(0, 0, -5.5, 0, 0.3, -5.5, 3.02, 2.88, 24, concrete + 0xbdad98)
    basin(g, 0.26, 2.97)
    g:tube(0, 0.46, -5.5, 0, 1.6, -5.5, 0.81, 0.41, 12, bronze)
    basin(g, 1.54, 1.36)
    g:tube(0, 1.74, -5.5, 0, 2.5, -5.5, 0.49, 0.18, 12, bronze)
    g:oval(0, 2.62, -5.5, 0.33, 0.33, 0.33, 12, 0xd09845)
    if detail == 0 then jets(g) end
    for _, tree in ipairs(cell.trees) do
        Props.tree(g, tree.x, tree.z, cell.seed + math.floor(tree.x), detail)
    end
end
