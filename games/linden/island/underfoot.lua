local Terrain = require("games.linden.island.terrain")
local Lanes = require("games.linden.island.lanes")
local Underfoot = {}

-- What a step in the open sounds like at a place.
function Underfoot.surface(x, z, moisture)
    local height, biome = Terrain.sample(x, z)
    if height < Terrain.level(x, z) + 0.22 then return "wet" end
    local gap = Lanes.nearest(x, z)
    if gap <= 0 or biome == "town" then return moisture > 0.66 and "wet" or "stone" end
    if gap < 1 or biome == "rock" then return "gravel" end
    return biome == "sand" and "sand" or "grass"
end

-- Ground that keeps a print: sand, earth or lawn, and its height above the still water. Boards and slabs that
-- somebody has laid over it do not.
function Underfoot.soft(x, z, y)
    local top = Terrain.height(x, z)
    if math.abs(y - top) > 0.06 then return end
    local height, biome = Terrain.sample(x, z)
    local above = height - Terrain.level(x, z)
    if above < 0.02 then return end
    local gap, lane = Lanes.nearest(x, z)
    if gap < 0.4 then return lane.road.kind == "trail" and "earth" or nil, above end
    if biome == "sand" then return top - height < 0.1 and "sand" or nil, above end
    if biome == "field" or biome == "forest" then return "earth", above end
    return biome == "grass" and "lawn" or nil, above
end

-- Snow stays on open ground and pavements, while roads are cleared.
function Underfoot.snowy(x, z, y)
    if math.abs(y - Terrain.height(x, z)) > 0.06 then return false end
    if Terrain.sample(x, z) < Terrain.level(x, z) + 0.5 then return false end
    local gap, lane = Lanes.nearest(x, z)
    return gap > 0 or lane.road.kind == "trail"
end

return Underfoot
