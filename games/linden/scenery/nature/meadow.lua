local Lanes = require("games.linden.island.lanes")
local Meadow = {}
local sin, cos, abs, min, max = math.sin, math.cos, math.abs, math.min, math.max
local fences = {fence = true, rail = true, wall = true}

-- Patches of taller grass on open land, from zero to one. The parks of Klint in the south are tended.
function Meadow.patch(x, z)
    if z > 10000 then return 0 end
    local wave = sin(x / 17 + z / 23) * cos(z / 13 - x / 29) + 0.5 * sin((x - z) / 7.3)
    return max(0, min(1, 1.9 * (wave - 0.25)))
end

-- Nobody mows close to a garden fence.
local function fenced(cell, x, z)
    for _, site in ipairs(cell.gardens or {}) do
        if fences[site.kind] and (site.x - x)^2 + (site.z - z)^2 < 2 then return 0.7 end
    end
    return 0
end

-- How far a place has grown into a meadow: in patches, along paths and fences. Tended lawns stay short.
function Meadow.at(cell, x, z, biome)
    if biome == "garden" then return fenced(cell, x, z) end
    if biome ~= "grass" and biome ~= "field" or z > 10000 then return 0 end
    local verge = (1 - abs(Lanes.nearest(x, z) - 3) / 2.4) * (0.75 + 0.35 * sin(x / 6.1 + z / 4.3))
    return max(biome == "grass" and Meadow.patch(x, z) or 0, min(1, verge))
end

return Meadow
