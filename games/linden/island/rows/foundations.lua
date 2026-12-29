local Buckets = require("engine.world.buckets")
local Lanes = require("games.linden.island.lanes")
local rows = require("games.linden.island.rows")
local abs, max, min = math.abs, math.max, math.min

-- Anchor a hillside frontage to the road at its foot. Cut into the hill behind the
-- house rather than dropping several metres at the edge of a short pavement.
local function approach(b, x, z, height)
    local gap, road, t = Lanes.nearest(x, z)
    if not road or gap > 18 then return 0 end
    local level = height(road.x+road.tx*t, road.z+road.tz*t)
    if abs(b.y-level) <= 1 then return 0 end
    local rise = 0.035 * gap
    b.y = level + max(-rise, min(rise, b.y-level))
    return gap
end

local function distanceFromPad(pad, x, z)
    local b = pad.site
    local u, v, w, d = x-b.x, z-b.z, b.w, b.d
    if b.yaw == 90 then u, v, w, d = v, u, d, w end
    local front = b.facing*v - d/2
    return max((abs(u)-w/2)/pad.side, (-front-d)/pad.back, (front-pad.path)/5, 0)
end

return function(height, fade)
    local pads = Buckets.new(32)
    for _, b in ipairs(rows) do
        local x = b.x + (b.yaw == 90 and b.w * b.facing/2 or 0)
        local z = b.z + (b.yaw == 0 and b.d * b.facing/2 or 0)
        b.y = height(x, z)
        if b.y ~= 0 or height(b.x, b.z) ~= 0 then
            local path = approach(b, x, z, height)
            local pad = {site = b, path = path, side = path > 0 and 7 or 3, back = path > 0 and 18 or 5}
            local reach = max(pad.back, path + 5)
            local w, d = b.w/2 + reach, b.d/2 + reach
            pads:add(pad, b.x - w, b.z - d, b.x + w, b.z + d)
        end
    end

    local function land(x, z)
        local y, distance = height(x, z)
        local near = pads:at(x, z)
        if not near then return y, distance end
        local amount, total, weight, hillside = 0, 0, 0, false
        for i = 1, #near do
            local pad = near[i]
            local gap = distanceFromPad(pad, x, z)
            if gap < 1 then
                hillside = hillside or pad.path > 0
                local strength = fade((1-gap)/0.82)
                local factor = strength / ((pad.path > 0 and 0.056 or 0.03) + gap*gap)
                total, weight = total + pad.site.y * factor, weight + factor
                amount = max(amount, strength)
            end
        end
        if weight == 0 then return y, distance end
        local edge, lane, t = Lanes.nearest(x, z)
        local target = total/weight
        if not hillside then return y + (target-y) * amount * fade((edge - 3.8) / 1.15), distance end
        if lane and edge < 11 then
            local level = height(lane.x+lane.tx*t, lane.z+lane.tz*t)
            target = level + (target-level) * fade((edge - 0.25) / 4.5)
        end
        return y + (target-y) * amount * fade((edge + 0.2) / 0.8), distance
    end
    return require("games.linden.island.alleys.grade")(land, fade)
end
