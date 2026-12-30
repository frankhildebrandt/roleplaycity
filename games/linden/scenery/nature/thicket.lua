local Plants = require("games.linden.scenery.nature.plants")
local Shrubs = require("games.linden.scenery.nature.shrubs")
local Species = require("games.linden.scenery.nature.species")
local Trees = require("games.linden.scenery.nature.trees")
local Wood = require("games.linden.scenery.nature.wood")
local Materials = require("games.linden.scenery.materials")
local sin, cos, floor, abs = math.sin, math.cos, math.floor, math.abs
local groups, young, dead = 11, {"spruce", "beech", "fir", "birch"}, Materials.bark + 0x5a4838
local draw = {}

function draw.fern(g, cell, x, z, seed, detail, height)
    Plants.patch(g, x - cell.x, height(x, z), z - cell.z, "forest", 0.2 + 0.32 * seed, detail)
end

function draw.berry(g, cell, x, z, seed, detail, height)
    Shrubs.place(g, cell, x, z, "forest", 0.5 * seed, detail, height)
end

-- Trees of a few years have leaves down to the ground, so most of the stem is below it. Farther away their picture is enough.
function draw.sapling(g, cell, x, z, seed, detail, height)
    local form = Species[young[floor(29 * seed) % #young + 1]]
    local tree = {variant = form.first + floor(97 * seed) % form.count, h = 1.5 + 1.9 * seed, yaw = 41 * seed}
    Trees[form.kind](g, x - cell.x, height(x, z) - 0.85 * form.base * tree.h, z - cell.z, tree, detail + 1)
end

function draw.twig(g, cell, x, z, seed, detail, height)
    if detail > 0 then return end
    local a, length = 57 * seed, 0.5 + 0.9 * seed
    local u, v, y = x + length * cos(a), z + length * sin(a), height(x, z) + 0.03
    local tip = height(u, v) + 0.05
    Wood.branch(g, x - cell.x, y, z - cell.z, u - cell.x, tip, v - cell.z, 0.028, dead)
    for i = 1, 2 do
        local t, b = 0.3 * i, a + (i == 1 and 0.7 or -0.8)
        Wood.branch(g, x - cell.x + t * (u - x), y + t * (tip - y), z - cell.z + t * (v - z),
                    x - cell.x + t * (u - x) + 0.4 * cos(b), tip + 0.05, z - cell.z + t * (v - z) + 0.4 * sin(b), 0.016, dead)
    end
end

-- Blueberries like the ground below conifers, ferns the shade of broad crowns and young trees the gaps between them.
local function choose(cell, x, z, roll)
    local kind
    if cell.nature.floor then kind = cell.nature.floor:below(x, z, "forest") end
    if roll > 0.8 then return "twig", 6, 1.9 end
    if kind == "needles" and roll < 0.5 then return "berry", 7, 2.3 end
    if kind or roll < 0.35 then return "fern", 13, 2.7 end
    return "sapling", 6, 3.4
end

-- The undergrowth of the forest stands in groups, dense in the middle and loose at the edge, with open ground between.
return function(g, cell, detail, height, random)
    local terrain, clear = cell.nature.terrain, cell.nature.clear
    for _ = 1, groups do
        local cx, cz = cell.x + random() * 48 - 24, cell.z + random() * 48 - 24
        local roll, turn, large = random(), random() * 7, 0.6 + 0.7 * random()
        local kind, count, reach = choose(cell, cx, cz, roll)
        local gap = kind == "sapling" and 3 or 1.1
        for i = 1, floor(count * large) do
            local a, r = turn + i * 2.4, reach * large * (i / count)^0.7
            local x, z, seed = cx + r * cos(a), cz + r * sin(a), abs(sin(turn * 31 + i * 7.7))
            if abs(x - cell.x) < 23.5 and abs(z - cell.z) < 23.5 and clear(x, z, gap) then
                local _, biome = terrain.sample(x, z)
                if biome == "forest" then draw[kind](g, cell, x, z, seed, detail, height) end
            end
        end
    end
end
