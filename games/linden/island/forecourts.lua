local Buckets = require("engine.world.buckets")
local Stations = require("games.linden.island.stations")
local abs, min, max = math.abs, math.min, math.max
local pads = Buckets.new(48)
local Forecourts = {}

-- A wide apron at either end lets a bus turn in from the road and leave forwards.
for _, site in ipairs(Stations.list) do
    pads:add(site, site.x-54, site.z-54, site.x+54, site.z+54)
end

local function reach(u)
    return min(42, 32.5-0.72*u)
end

-- Two splayed driveways leave a paved pedestrian island around the price mast.
function Forecourts.verge(x, z)
    local list = pads:at(x, z)
    if not list then return end
    local u, v = Stations.localPoint(list[1], x, z)
    v = abs(v)
    return max(-18-u, u-16, v-reach(u), min(-u-5, 9.5-v)), u, v
end

function Forecourts.paved(x, z, margin)
    local edge, u, v = Forecourts.verge(x, z)
    if not edge then return false end
    return edge <= 2+margin or u >= -15-margin and u <= 22+margin and v <= 10+margin
end

-- The bays are level. Both approaches follow the roadside profile, including the
-- mountain junction. Keep the existing road and its shoulders at their original grade.
function Forecourts.grade(ground, fade)
    local levels, ramps = {}, {}
    for _, site in ipairs(Stations.list) do
        local level = ground(Stations.point(site, -18, 0))
        levels[site] = level
        ramps[site] = {
            low = (ground(Stations.point(site, -18, -32)) - level) / 24,
            high = (ground(Stations.point(site, -18, 32)) - level) / 24,
        }
    end
    return function(x, z)
        local y, distance = ground(x, z)
        local list = pads:at(x, z)
        if not list then return y, distance end
        local site = list[1]
        local u, v = Stations.localPoint(site, x, z)
        local length = max(34, reach(u)+2)
        -- End the apron before the next level shopfront and its cycle stands.
        local weight = fade((u+12)/2) * fade((42-u)/20) * fade((length+6-abs(v))/6)
        if weight == 0 then return y, distance end
        local road = ground(Stations.point(site, -18, v))
        local ramp = ramps[site]
        local slope = v < 0 and ramp.low or ramp.high
        local yRamp = levels[site] + slope * max(0, abs(v)-8)
        local blend = fade((u+12)/8) * fade((36-abs(v))/8)
        local pad = road + (yRamp-road) * blend
        return y + (pad-y) * weight, distance
    end
end

return Forecourts
