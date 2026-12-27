local Materials = require("games.linden.scenery.materials")
local Props = require("games.linden.scenery.props")
local concrete = Materials.concrete

local function paving(g)
    g:box(0, -0.125, -3.375, 48, 0.2, 41.25, concrete + 0xccc6b8)
    g:box(0, -0.052, 4.625, 48, 0.104, 9.25, 0x14d7cfba)
    g:box(0, -0.06, 12.5, 48, 0.08, 6.5, 0x14646b70)
    g:box(0, -0.064, 16.5, 48, 0.125, 1.5, 0x14c3b7a3)
    for _, edge in ipairs({9.25, 15.75}) do
        g:box(0, -0.024, edge, 48, 0.067, 0.3, concrete + 0xe8ddc6)
    end
    for x = -22, 23, 4 do
        g:box(x, -0.017, 12.5, 1.85, 0.01, 0.108, 0xf2e5c1)
    end
end

local function seams(g)
    for z = 1, 9 do
        g:box(0, 0.001, z, 48, 0.002, 0.016, 0xbeb9a8)
        for x = -23, 23, 2 do
            g:box(x + z % 2, 0.001, z - 0.5, 0.014, 0.002, 0.98, 0xc0baac)
        end
    end
    for _, z in ipairs({0.33, 5.55, 8.85}) do
        g:box(0, 0.003, z, 48, 0.002, 0.16, 0xb4a897)
        g:box(0, 0.004, z - 0.095, 48, 0.002, 0.024, 0xf4ebd3)
    end
    for z = 9.85, 15.35, 0.78 do
        g:box(0, -0.009, z, 2.9, 0.012, 0.39, 0xeae3ce)
    end
    for i = 1, 38 do
        local x, z = (i * 13.221 % 45) - 22.5, (i * 0.853 % 7) + 2
        if math.abs(x) > 3 then
            g:box(x, 0.009, z, 0.094, 0.01, 0.055, i % 2 == 0 and 0xc69e56 or 0x9eae61, i)
        end
    end
end

local function canal(g, detail)
    g:box(0, -1.15, 20.5, 39, 0.18, 6.5, 0x034e9d9f)
    for _, z in ipairs({17.25, 23.75}) do
        g:box(0, -0.62, z, 38.6, 1.28, 0.25, Materials.brick + 0x8c8277)
        g:box(0, 0.97, z, 38.6, 0.085, 0.09, 0x30494b)
        g:box(0, 0.46, z, 38.6, 0.06, 0.065, 0x30494b)
        if detail < 2 then
            for i = -9, 9 do g:box(i * 2.1, 0.5, z, 0.105, 1.06, 0.105, 0x314d50) end
        end
    end
    g:box(0, -0.09, 23.875, 48, 0.18, 0.25, concrete + 0xb1a692)
    for _, side in ipairs({-1, 1}) do
        g:box(side * 21.65, -0.25, 20.5, 4.7, 0.5, 6.5, concrete + 0x827a6e)
        g:box(side * 19.3, 0.43, 20.5, 0.25, 1.12, 6.68, Materials.brick + 0x95877e)
        g:box(side * 19.3, 1.01, 20.5, 0.31, 0.1, 6.7, concrete + 0xe2d6c1)
    end
end

return function(g, cell, detail)
    paving(g)
    canal(g, detail)
    if detail == 0 then
        seams(g)
        for _, bench in ipairs(cell.benches) do Props.bench(g, bench.x, bench.z) end
    end
    if detail == 2 then return end
    for _, side in ipairs({-1, 1}) do
        Props.tree(g, 7.15 * side, 6.3, cell.seed + side, detail)
        Props.tree(g, 17.8 * side, 7.6, cell.seed + 2, detail)
        Props.tree(g, 10 * side, -16.9, cell.seed + 1, detail)
        Props.lamp(g, 4.8 * side, 8.6)
    end
end
