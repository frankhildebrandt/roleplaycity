local Atlas = require("games.linden.island.atlas")
local Buckets = require("engine.world.buckets")
local min, max = math.min, math.max
local bins, grades, bends = Buckets.new(24), Buckets.new(48), Buckets.new(16)
local Lanes = {}
local Refuges = require("games.linden.island.streets.refuges")

local function index(road)
    local offset = 0
    for i = 2, #road.points do
        local a, b = road.points[i - 1], road.points[i]
        local dx, dz = b.x - a.x, b.z - a.z
        local length = math.sqrt(dx * dx + dz * dz)
        local seg = {
            x = a.x, z = a.z, tx = dx / length, tz = dz / length, length = length,
            start = offset, road = road, radius = road.width * 0.5, refuge = Refuges.stations[road.name],
        }
        local x, z, u, v = min(a.x, b.x), min(a.z, b.z), max(a.x, b.x), max(a.z, b.z)
        local pad = seg.radius + 22
        bins:add(seg, x - pad, z - pad, u + pad, v + pad)
        if road.kind == "main" or road.kind == "local" then
            grades:add(seg, x - pad, z - pad, u + pad, v + pad)
        elseif road.bend then
            pad = seg.radius + road.bank
            bends:add(seg, x - pad, z - pad, u + pad, v + pad)
        end
        offset = offset + length
    end
end
for _, road in ipairs(Atlas.roads) do index(road) end

-- Signed verge distance, segment and projected distance from its start.
local function closest(x, z, list)
    local best, nearest, along = 22
    if list then
        for i = 1, #list do
            local line = list[i]
            local dx, dz = x - line.x, z - line.z
            local t = min(line.length, max(0, dx * line.tx + dz * line.tz))
            local u, v = dx - line.tx * t, dz - line.tz * t
            local distance = math.sqrt(u*u + v*v) - line.radius
            if distance < best then
                best, nearest, along = distance, line, t
            end
        end
    end
    return best, nearest, along
end

function Lanes.bend(x, z)
    return closest(x, z, bends:at(x, z))
end

function Lanes.nearest(x, z, graded)
    if graded then return closest(x, z, grades:at(x, z)) end
    local best, nearest, along = closest(x, z, bins:at(x, z))
    if nearest and nearest.refuge and x > nearest.x then
        best = best - min(2 * (x - nearest.x), Refuges.flare(z - nearest.refuge))
    end
    return best, nearest, along
end

return Lanes
