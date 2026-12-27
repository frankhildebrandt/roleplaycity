local Foliage = require("games.linden.scenery.nature.foliage")
local Plants = require("games.linden.scenery.nature.plants")
local Stone = require("games.linden.scenery.nature.stone")
local Ground = {boulder = Stone.boulder}
local shrubs = {
    {0x12374b2c, 0x124b6735, 0x12668543, 0x128ca64f},
    {0x12435934, 0x12597a3e, 0x127d964b, 0x129cb45d},
    {0x12334732, 0x1242653d, 0x12567e4b, 0x1274a361},
}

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

-- Follow continuous field boundaries even when the row crosses a tile edge.
function Ground.hedge(x, z)
    local shift = z * 0.19 + math.sin(z / 133) * 17 + math.sin(z / 23) * 2
    return shift + math.floor((x - shift) / 138 + 0.5) * 138
end

local function bush(g, x, y, z, radius, detail, variant)
    local colors = shrubs[math.floor(variant * #shrubs) + 1]
    local h = radius * (0.68 + 0.17 * math.sin(variant * 29))
    if detail > 0 then
        g:oval(x, y + h * 0.67, z, radius, h, radius, 6, colors[3])
    else
        Foliage.cluster(g, x, y + h * 0.67, z, radius * 0.94, h, variant * 41, colors, 3, 4)
        if variant > 0.72 then
            for i = 1, 9 do
                local a = variant * 61 + i * 2.4
                local r = radius * (0.51 + 0.15 * math.sin(a * 5))
                local by = y + h * (0.63 + math.sqrt(1 - (r / (radius * 0.8))^2))
                g:oval(x + r * math.cos(a), by, z + r * math.sin(a), 0.098, 0.076, 0.091, 5, 0xe7dcb0)
            end
        end
    end
end

local function hedge(g, cell, detail, random)
    if math.abs(cell.x - Ground.hedge(cell.x, cell.z)) > 35 then return end
    local terrain, clear = cell.nature.terrain, cell.nature.clear
    for z = cell.z - 23, cell.z + 23, 2 do
        local x = Ground.hedge(cell.x, z)
        local v = random()
        if x >= cell.x - 24 and x < cell.x + 24 and v > 0.07 then
            local _, biome = terrain.sample(x, z)
            if biome == "field" and clear(x, z, 1.6) then
                bush(g, x - cell.x, terrain.height(x, z), z - cell.z, 1.07 + v * 0.48, detail, v)
            end
        end
    end
end

-- Ground cover is generated only when a nearby client mesh is requested.
function Ground.scatter(g, cell, detail, random)
    hedge(g, cell, detail, random)
    local terrain, clear = cell.nature.terrain, cell.nature.clear
    local height = detail == 0 and terrain.sampler and terrain.sampler() or terrain.height
    if detail == 0 then
        for _, plant in ipairs(cell.nature) do
            if plant.kind == "boulder" then Stone.fragments(g, cell, plant, height) end
        end
    end
    local _, centre = terrain.sample(cell.x, cell.z)
    local open = centre == "grass" or centre == "field"
    local count = detail > 0 and 12 or open and 96 or 52
    for i = 1, count do
        local x, z = cell.x + random() * 46 - 23, cell.z + random() * 46 - 23
        local v = random()
        local _, biome = terrain.sample(x, z)
        local scrub = i <= 12 and (biome == "forest" or biome == "grass" or (biome == "sand" and v < 0.25))
        if Plants.supports(biome) and (scrub or detail == 0) and clear(x, z, 1.2) then
            local dx, dz = x - cell.x, z - cell.z
            if scrub then
                bush(g, dx, height(x, z), dz, 0.46 + 0.58 * v, detail, v)
            elseif (biome == "rock" and v < 0.84) or (biome == "sand" and v < 0.58) then
                Stone.scree(g, cell, x, z, v, height)
            else
                Plants.patch(g, dx, height(x, z), dz, biome, v)
            end
        end
    end
end

return Ground
