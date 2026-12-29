local Lawn = {rows = 24}
Lawn.__index = Lawn

-- Share of the ground that blades cover and their length in metres.
local kinds = {grass = {1, 0.24}, garden = {1, 0.12}, forest = {0.80, 0.21}, field = {0.72, 0.17}}
local spacing = 2

function Lawn.new(cell, color)
    return setmetatable({cell = cell, x = cell.x - 24, z = cell.z - 24, row = 0, samples = {}, color = color}, Lawn)
end

local function sparse(x, z)
    return 0.82 + 0.18 * math.sin(x / 5.3 - z / 3.9) * math.cos(z / 6.7 + x / 9.1)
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
        local kind = kinds[biome]
        local cover = kind and y > (terrain.sea or -3) + 0.4 and 0.5 + 0.5 * kind[1] * sparse(x, z) or 0
        samples[i + 1] = terrain.height(x, z)
        samples[i + 2] = nature.clear(x, z, 0.35) and cover or -cover
        samples[i + 3] = self.color(x, z, biome)
        samples[i + 4] = kind and kind[2] or 0.2
    end
    self.row = self.row + 1
    return self.row == Lawn.rows
end

return Lawn
