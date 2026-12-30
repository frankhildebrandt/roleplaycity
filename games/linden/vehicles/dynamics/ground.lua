local Cells = require("games.linden.environment.cells")
local Klint = require("games.linden.klint.plan").bounds
local Lanes = require("games.linden.island.lanes")
local Terrain = require("games.linden.island.terrain")
local Ground = {}
-- Grip against a dry road and rolling resistance as a share of the weight.
local kinds = {
    road = {1, 0.012}, gravel = {0.78, 0.03}, earth = {0.70, 0.05}, grass = {0.62, 0.06}, sand = {0.52, 0.11},
}
local biomes = {town = kinds.road, rock = kinds.gravel, sand = kinds.sand, field = kinds.earth, forest = kinds.earth}

local function kind(world, x, z)
    if not world.terrain or z >= Klint.top and z <= Klint.bottom and x >= Klint.left and x <= Klint.right then
        return kinds.road
    end
    local gap, lane = Lanes.nearest(x, z)
    if gap <= 0.3 then return lane.road.kind == "trail" and kinds.earth or kinds.road end
    if gap < 1.2 then return kinds.gravel end
    local _, biome = Terrain.sample(x, z)
    return biomes[biome] or kinds.grass
end

-- Rain costs a fifth of the grip on asphalt. Snow is worse off the road, since the roads are half cleared.
function Ground.read(world, x, z)
    local ground = kind(world, x, z)
    local grip, climate = ground[1], world.environment
    if climate and climate.weather then
        grip = grip * (1 - 0.21 * (Cells.at(climate, x, z)[4] or 0))
        if (climate.snow or 0) > 0.2 then grip = grip * (ground == kinds.road and 0.76 or 0.55) end
    end
    return grip, ground[2]
end

return Ground
