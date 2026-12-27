local Trees = require("games.linden.scenery.nature.trees")
local Ground = require("games.linden.scenery.nature.ground")
local Nature = {}

-- Keep the placement sequence local to a tile and independent of the order it streams in.
local function sequence(i, j)
    local seed = (i * 73856093 + j * 19349663 + 83492791) % 2147483646 + 1
    return function()
        seed = seed * 48271 % 2147483647
        return seed / 2147483647
    end
end

-- Broad, continuous patches leave open meadows and mixed stands across tile seams.
local function growth(x, z)
    return math.sin(x / 95 + z / 63) * math.cos(z / 72 - x / 44) + 0.5 * math.sin((x + z) / 39)
end

local function species(biome, roll, x, z)
    if biome == "forest" then
        local patch = growth(x, z)
        if roll < 0.64 + patch * 0.24 then return "fir" end
        if roll < 0.84 + patch * 0.085 then return "broadleaf" end
        if roll < 0.89 + patch * 0.085 then return "boulder" end
    elseif biome == "rock" then
        if roll < 0.28 then return "boulder" end
        if roll < 0.34 then return "fir" end
    elseif biome == "grass" then
        local patch = growth(x, z)
        if roll < 0.016 then return "boulder" end
        if roll < 0.064 + patch * 0.14 then return "broadleaf" end
        if roll < 0.082 + patch * 0.16 then return "fir" end
    elseif biome == "field" then
        if math.abs(x - Ground.hedge(x, z)) < 2.4 then
            if roll < 0.32 then return "broadleaf" end
        elseif roll < 0.047 then
            return "bale"
        end
    elseif biome == "sand" and roll < 0.045 then
        return "boulder"
    end
end

-- Return the blocking footprint, height and the clearance required around the crown or rock.
local function dimensions(kind, biome, size)
    if kind == "bale" then return 1.45, 1.45, 1.45, 1.1 end
    if kind == "boulder" then
        local w = (1.3 + size * 2.3) * (biome == "rock" and 1 or 0.68)
        return w, w * 0.83, w * 0.69, w * 0.7
    end
    local fir = kind == "fir"
    local h = (fir and 10 + size * 9 or 7 + size * 5) * (biome == "rock" and 0.64 or 1)
    local diameter = h * (fir and 0.033 or 0.051)
    return diameter, diameter, h, h * (fir and 0.19 or 0.32)
end

function Nature.populate(cell, terrain, clear)
    local plants = {terrain = terrain, clear = clear}
    cell.nature = plants
    local random = sequence(cell.i, cell.j)
    for dz = -20, 20, 8 do
        for dx = -20, 20, 8 do
            local x = cell.x + dx + (random() - 0.5) * 4.2
            local z = cell.z + dz + (random() - 0.5) * 4.2
            local _, biome = terrain.sample(x, z)
            local kind = species(biome, random(), x, z)
            local size, variant = random(), math.floor(random() * 1000)
            if kind then
                local w, d, h, radius = dimensions(kind, biome, size)
                if clear(x, z, radius) then
                    local plant = {kind = kind, variant = variant, x = x, y = terrain.height(x, z),
                                   z = z, w = w, d = d, h = h, vegetation = true}
                    plants[#plants + 1] = plant
                    cell.solids[#cell.solids + 1] = plant
                end
            end
        end
    end
end

local draw = {fir = Trees.fir, broadleaf = Trees.broadleaf, boulder = Ground.boulder, bale = Ground.bale}

function Nature.draw(g, cell, detail)
    for _, plant in ipairs(cell.nature) do
        draw[plant.kind](g, plant.x - cell.x, plant.y, plant.z - cell.z, plant, detail)
    end
    if detail < 2 then Ground.scatter(g, cell, detail, sequence(cell.i, cell.j + 1277)) end
end

return Nature
