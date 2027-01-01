local Atlas = require("games.linden.island.atlas")
local sites = require("games.linden.places.dives")
local Pools = require("games.linden.klint.saltlight.pools")
local Water = {sea = -3, lake = -2.55}
local min, max = math.min, math.max

-- The sheltered basin has its own still level. The margin covers the beach and the wave lattice.
local left, right, top, bottom = math.huge, -math.huge, math.huge, -math.huge
for _, p in ipairs(Atlas.lakes[1]) do
    left, right = min(left, p.x), max(right, p.x)
    top, bottom = min(top, p.z), max(bottom, p.z)
end

function Water.inland(x, z)
    return x > left - 60 and x < right + 60 and z > top - 60 and z < bottom + 60
end

function Water.level(x, z)
    return Water.inland(x, z) and Water.lake or Water.sea
end

-- The still water a swimmer is in: a pool, the basin or the sea.
function Water.surface(x, z)
    return Pools.level(x, z) or Water.level(x, z)
end

-- Blend the five mooring shelves into the existing seabed. Preserve the entire surf zone.
function Water.bed(x, z, distance)
    local depth = min(9, -distance * 0.07)
    if distance < -20 then
        for _, site in ipairs(sites) do
            local p = site.dive
            local r2 = (p.x - x)^2 + (p.z - z)^2
            if r2 < 31^2 then
                local t = min(1, (31 - math.sqrt(r2)) / 21)
                depth = depth + (p.depth - depth) * t*t*(3 - 2*t)
                break
            end
        end
    end
    return Water.level(x, z) - depth
end

return Water
