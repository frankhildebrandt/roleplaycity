local Plants = require("games.linden.scenery.nature.plants")
local Shrubs = require("games.linden.scenery.nature.shrubs")
local Species = require("games.linden.scenery.nature.species")
local Stone = require("games.linden.scenery.nature.stone")
local thicket = require("games.linden.scenery.nature.thicket")
local Ground = {boulder = Stone.boulder, hedge = Species.hedge}
local sin, cos, abs = math.sin, math.cos, math.abs

function Ground.bale(g, x, y, z, bale, detail)
    local a = bale.variant % 2 * math.pi / 2 + (bale.variant % 11 - 5) * 0.065 - 0.17
    local dx, dz = math.cos(a), math.sin(a)
    local function roll(offset, half, radius, color)
        local start, finish = offset - half, offset + half
        g:tube(x + dx * start, y + 0.65, z + dz * start, x + dx * finish, y + 0.65, z + dz * finish,
               radius, radius, detail == 0 and 12 or 6, color)
    end
    roll(0, 0.73, 0.73, 0xd3a656)
    if detail > 0 then return end
    roll(0, 0.74, 0.54, 0xe7be68)
    roll(0, 0.75, 0.32, 0xb98a45)
    roll(0.42, 0.025, 0.74, 0x8c7c53)
    roll(-0.42, 0.025, 0.74, 0x8c7c53)
end

-- Sample in world space so the hedge, its gaps and its species cross tile boundaries.
local function hedge(g, cell, detail, height)
    if abs(cell.x - Ground.hedge(cell.x, cell.z)) > 35 then return end
    for row = cell.z - 23, cell.z + 23, 2 do
        local z = row + 0.29 * sin(row * 2.71)
        local x = Ground.hedge(cell.x, z) + 0.34 * sin(row * 0.89)
        local seed = sin(row * 18.37 + x * 1.73) * 858.3 % 1
        if x >= cell.x - 24 and x < cell.x + 24 and sin(z/9 + x/13) + seed > -0.46 then
            local _, biome = cell.nature.terrain.sample(x, z)
            if biome == "field" then Shrubs.place(g, cell, x, z, biome, seed, detail, height) end
        end
    end
end

local function patch(x, z)
    return 0.5 + 0.27 * sin(x/6.1 - z/4.7) + 0.23 * cos(z/3.5 + x/8.9)
end

-- Keep pockets of scrub in both near levels, the forest has its thickets. Every satellite has its own terrain root.
local function scrub(g, cell, detail, height, random)
    local terrain = cell.nature.terrain
    for i = 1, 21 do
        local cx, cz = random()*48 - 24, random()*48 - 24
        local group, seed = random(), random()
        for j = 0, math.floor(seed * 3) do
            local a = seed * 31 + j * 2.4
            local x = cell.x + cx + j * cos(a) * 1.37
            local z = cell.z + cz + j * sin(a) * 1.37
            if abs(x-cell.x) < 24 and abs(z-cell.z) < 24 and group < patch(x,z) + 0.13 then
                local y, biome = terrain.sample(x, z)
                if biome == "grass" or (biome == "rock" and y < 330 and group < 0.23)
                    or (biome == "sand" and y > (terrain.sea or -3) + 1 and group < 0.25) then
                    Shrubs.place(g, cell, x, z, biome, (seed + j*0.39) % 1, detail, height)
                end
            end
        end
    end
end

local density = {forest = 0.16, grass = 0.88, field = 0.83, sand = 0.58, rock = 0.37}

local function clump(g, cell, x, z, biome, seed, cover, height)
    local count = math.floor(cover * (biome == "forest" and 3 or 5))
    for i = 1, count do
        local a = seed * 23 + i * 2.4
        local radius = 0.37 + 0.21 * i
        local u, v = x + radius * cos(a), z + radius * sin(a)
        if abs(u-cell.x) < 24 and abs(v-cell.z) < 24 and cell.nature.clear(u, v, 0.55) then
            local y, ground = cell.nature.terrain.sample(u, v)
            if ground == biome and y > (cell.nature.terrain.sea or -3) + 0.32 then
                Plants.sprig(g, u-cell.x, height(u,v), v-cell.z, biome, (seed + i*0.39) % 1)
            end
        end
    end
end

-- Reuse the first taller clumps at medium range. Low grass and scree are local detail.
local function meadow(g, cell, detail, height, random)
    local terrain, clear = cell.nature.terrain, cell.nature.clear
    for i = 1, detail == 0 and 192 or 24 do
        local x, z = cell.x + random()*48 - 24, cell.z + random()*48 - 24
        local roll, seed = random(), random()
        local y, biome = terrain.sample(x, z)
        local cover = patch(x, z)
        if density[biome] and y > (terrain.sea or -3) + 0.32
            and roll < density[biome] + 0.83 * (cover - 0.5) and clear(x, z, 1.1) then
            if (biome == "rock" and seed < 0.57) or (biome == "sand" and seed < 0.18) then
                if detail == 0 then Stone.scree(g, cell, x, z, seed, height) end
            else
                Plants.patch(g, x-cell.x, height(x,z), z-cell.z, biome, seed, detail, cover)
                if detail == 0 and biome ~= "rock" then clump(g, cell, x, z, biome, seed, cover, height) end
            end
        end
    end
end

function Ground.scatter(g, cell, detail, random, undergrowth)
    local terrain = cell.nature.terrain
    local height = detail == 0 and terrain.sampler and terrain.sampler() or terrain.height
    hedge(g, cell, detail, height)
    if detail == 2 then return end
    if detail == 0 then
        for _, plant in ipairs(cell.nature) do
            if plant.kind == "boulder" then Stone.fragments(g, cell, plant, height) end
        end
    end
    scrub(g, cell, detail, height, random)
    thicket(g, cell, detail, height, undergrowth)
    meadow(g, cell, detail, height, random)
end

return Ground
