local Atlas = require("games.linden.island.atlas")
local Buckets = require("engine.world.buckets")
local min, max = math.min, math.max
local bins = Buckets.new(48)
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
        local pad = seg.radius + 22
        bins:add(seg, min(a.x, b.x) - pad, min(a.z, b.z) - pad, max(a.x, b.x) + pad, max(a.z, b.z) + pad)
        offset = offset + length
    end
end
for _, road in ipairs(Atlas.roads) do index(road) end

-- Signed verge distance, segment and projected distance from its start.
function Lanes.nearest(x, z, graded)
    local list = bins:at(x, z)
    local best, nearest, along = 22
    if list then
        for i = 1, #list do
            local line = list[i]
            local dx, dz = x - line.x, z - line.z
            local t = min(line.length, max(0, dx * line.tx + dz * line.tz))
            local u, v = dx - line.tx * t, dz - line.tz * t
            local distance = math.sqrt(u*u + v*v) - line.radius
            if distance < best and (not graded or line.road.grade) then
                best, nearest, along = distance, line, t
            end
        end
    end
    if not graded and nearest and nearest.refuge and x > nearest.x then
        best = best - min(2 * (x - nearest.x), Refuges.flare(z - nearest.refuge))
    end
    return best, nearest, along
end

return Lanes
