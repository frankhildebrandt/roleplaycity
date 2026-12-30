local Fallen = require("games.linden.scenery.nature.fallen")
local Ground = require("games.linden.scenery.nature.ground")
local Species = require("games.linden.scenery.nature.species")
local Trees = require("games.linden.scenery.nature.trees")
local Nature = {}

-- Keep the placement sequence local to a tile and independent of the order it streams in.
local function sequence(i, j)
    local seed = (i * 73856093 + j * 19349663 + 83492791) % 2147483646 + 1
    return function()
        seed = seed * 48271 % 2147483647
        return seed / 2147483647
    end
end

-- Clearance includes the furthest branch and the maximum displacement in a gust.
local function dimensions(name, biome, size, seed)
    if name == "bale" then return name, 1.45, 1.45, 1.45, 1.1, seed end
    if name == "boulder" then
        local w = (1.3 + size * 2.3) * (biome == "rock" and 1 or 0.68)
        return name, w, w * 0.83, w * 0.69, w * 0.7, seed
    end
    local form = Species[name]
    local h = (form.height + size * form.range) * (biome == "rock" and 0.74 or 1)
    local diameter = h * form.width
    local radius = h * (form.kind == "fir" and 0.19 or 0.32)
    return form.kind, diameter, diameter, h, radius, form.first + seed % form.count
end

-- Keep every solid inside its own tile so a neighbour can be evicted independently. The floor below the crowns is optional.
function Nature.populate(cell, terrain, clear, floor)
    local plants = {terrain = terrain, clear = clear, floor = floor}
    cell.nature = plants
    local random = sequence(cell.i, cell.j)
    local step = 48 / 7
    for j = -3, 3 do
        for i = -3, 3 do
            local x = cell.x + i * step + (random() - 0.5) * 4.2
            local z = cell.z + j * step + (random() - 0.5) * 4.2
            local y, biome = terrain.sample(x, z)
            local name = Species.pick(biome, y, x, z, random(), random())
            local size, seed, yaw = random(), math.floor(random() * 1000), random() * math.pi * 2
            if name then
                local kind, w, d, h, radius, variant = dimensions(name, biome, size, seed)
                if math.abs(x - cell.x) + w/2 <= 24 and math.abs(z - cell.z) + d/2 <= 24 and clear(x, z, radius) then
                    local plant = {kind = kind, variant = variant, x = x, y = terrain.height(x, z),
                                   z = z, w = w, d = d, h = h, vegetation = true}
                    if Species[name] then plant.species, plant.yaw = name, yaw end
                    plants[#plants + 1] = plant
                    cell.solids[#cell.solids + 1] = plant
                end
            end
        end
    end
    Fallen.populate(cell, plants, sequence(cell.i, cell.j + 3571))
end

local draw = {
    fir = Trees.fir, broadleaf = Trees.broadleaf, boulder = Ground.boulder, bale = Ground.bale, log = Fallen.draw,
}

function Nature.stand(g, plants, cell, detail)
    for _, plant in ipairs(plants) do
        draw[plant.kind](g, plant.x - cell.x, plant.y, plant.z - cell.z, plant, detail)
    end
end

function Nature.draw(g, cell, detail)
    Nature.stand(g, cell.nature, cell, detail)
    Ground.scatter(g, cell, detail, sequence(cell.i, cell.j + 1277), sequence(cell.i, cell.j + 2203))
end

return Nature
