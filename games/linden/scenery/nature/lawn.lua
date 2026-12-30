local Meadow = require("games.linden.scenery.nature.meadow")
local Lawn = {rows = 24}
Lawn.__index = Lawn
local sin, cos = math.sin, math.cos

-- Share of the ground that blades cover and their length in metres. Flowers stand where they are longer than 0.28.
local kinds = {
    grass = {1, 0.24}, garden = {1, 0.12}, forest = {0.80, 0.21}, field = {0.72, 0.17},
    needles = {0.12, 0.14}, leaves = {0.12, 0.15}, meadow = {1, 0.46},
}
local spacing = 2

function Lawn.new(cell, color)
    return setmetatable({cell = cell, x = cell.x - 24, z = cell.z - 24, row = 0, samples = {}, color = color}, Lawn)
end

local function sparse(x, z)
    return 0.82 + 0.18 * sin(x / 5.3 - z / 3.9) * cos(z / 6.7 + x / 9.1)
end

-- The cover and the length of the blades. Whatever else covers the ground takes its share of both.
local function growth(cell, x, z, biome)
    local kind = kinds[biome]
    if not kind then return 0, 0.2 end
    local other, share
    if cell.nature.floor then other, share = cell.nature.floor:below(x, z, biome) end
    if not other then other, share = "meadow", Meadow.at(cell, x, z, biome) end
    local cover, length = unpack(kinds[other])
    cover, length = kind[1] + (cover - kind[1]) * share, kind[2] + (length - kind[2]) * share
    return 0.5 + 0.5 * cover * sparse(x, z), length
end

-- Four numbers for each vertex of the terrain: height, cover, colour and length. The
-- cover is negative where something may stand. One call adds a single row, because
-- the clearances around roads, houses and objects take a while. Return true after the last one.
function Lawn:grow()
    local nature, samples = self.cell.nature, self.samples
    local terrain, z = nature.terrain, self.z + self.row * spacing
    for column = 0, Lawn.rows - 1 do
        local x, i = self.x + column * spacing, #samples
        local y, biome = terrain.sample(x, z)
        local cover, length = 0, 0.2
        if y > (terrain.sea or -3) + 0.4 then cover, length = growth(self.cell, x, z, biome) end
        samples[i + 1] = terrain.height(x, z)
        samples[i + 2] = nature.clear(x, z, 0.35) and cover or -cover
        samples[i + 3] = self.color(x, z, biome)
        samples[i + 4] = length
    end
    self.row = self.row + 1
    return self.row == Lawn.rows
end

return Lawn
