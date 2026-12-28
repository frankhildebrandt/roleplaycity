local Materials = require("games.linden.scenery.materials")
local Seats = require("games.linden.seats")
local Trees = require("games.linden.scenery.nature.trees")
local Species = require("games.linden.scenery.nature.species")
local Foliage = require("games.linden.scenery.nature.foliage")
local Props = {plant = require("games.linden.scenery.planter")}
local iron, wood = 0x304346, 0xb5754a
local greens = Materials.palette(Materials.leaves, {0x3e613d, 0x648443, 0x85a857, 0x98b95a})
local streetTrees = {Species.lime, Species.oak, Species.alder}

function Props.tree(g, x, z, seed, detail)
    g:box(x, 0.21, z, 1.9, 0.42, 1.9, Materials.concrete + 0xb5ab9a)
    g:box(x, 0.44, z, 1.65, 0.05, 1.65, Materials.soil + 0x746147)
    local form = streetTrees[math.floor(seed / 3) % #streetTrees + 1]
    local tree = {
        h = 7.1 + (seed % 7) * 0.135, yaw = seed * 1.413 + x,
        variant = form.first + seed % form.count,
    }
    Trees.broadleaf(g, x,0.46,z, tree, detail)
    if detail > 0 then return end
    g:plant(x, 0.46, z, 0.35, 1.2)
    for i = 1, 8 do
        local a = i * math.pi / 4
        Foliage.spray(g, x+0.62*math.cos(a),0.58,z+0.62*math.sin(a), 0.36,0.24, seed+i, greens, 2+i%2, 12)
    end
    g:still()
end

function Props.bench(g, x, z)
    for i = -2, 2 do
        g:box(x, 0.46, z + 0.145 * i, 2.56, 0.065, 0.121, wood)
    end
    for i = 1, 3 do
        g:box(x, 0.47 + i * 0.16, z + 0.34, 2.56, 0.125, 0.06, wood)
    end
    for _, side in ipairs({-1, 1}) do
        g:box(x + side, 0.24, z - 0.25, 0.085, 0.48, 0.08, iron)
        g:box(x + side, 0.51, z + 0.32, 0.085, 1.02, 0.08, iron)
        g:box(x + side, 0.4, z, 0.09, 0.09, 0.7, iron)
    end
end

function Props.lamp(g, x, z)
    g:tube(x, 0, z, x, 0.51, z, 0.18, 0.12, 10, iron)
    g:tube(x, 0.51, z, x, 3.8, z, 0.082, 0.052, 8, iron)
    g:tube(x, 3.78, z, x, 4.02, z, 0.09, 0.3, 8, iron)
    g:tube(x, 4.02, z, x, 4.58, z, 0.21, 0.35, 8, 0x18ffe3a2)
    g:tube(x, 4.58, z, x, 4.86, z, 0.43, 0.06, 8, iron)
    g:oval(x, 4.9, z, 0.075, 0.1, 0.075, 6, iron)
end

function Props.table(g, x, z, accent)
    g:tube(x, 0.02, z, x, 0.08, z, 0.33, 0.28, 10, iron)
    g:tube(x, 0.08, z, x, 0.78, z, 0.065, 0.065, 8, iron)
    g:tube(x, 0.78, z, x, 0.854, z, 0.54, 0.54, 16, 0xd8a876)
    g:tube(x, 0.854, z, x, 1.035, z, 0.07, 0.052, 8, 0xeee7d7)
    g:oval(x, 1.06, z, 0.09, 0.065, 0.09, 6, 0xe5895e)
    for _, side in ipairs({-1, 1}) do
        local px = x + side * Seats.chairOffset
        g:box(px, 0.47, z, 0.54, 0.08, 0.54, accent)
        for _, dz in ipairs({-0.21, 0.21}) do
            g:box(px - side * 0.2, 0.24, z + dz, 0.052, 0.46, 0.052, iron)
            g:box(px + side * 0.2, 0.48, z + dz, 0.052, 0.96, 0.052, iron)
        end
        g:box(px + side * 0.2, 0.86, z, 0.07, 0.25, 0.56, accent)
        g:tube(x + 0.28 * side, 0.86, z - 0.1, x + 0.28 * side, 0.975, z - 0.1, 0.055, 0.075, 8, 0xf8f2d9)
        g:tube(x + 0.28 * side, 0.974, z - 0.1, x + 0.28 * side, 0.979, z - 0.1, 0.057, 0.057, 8, 0x673f30)
    end
end

return Props
