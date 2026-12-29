local buildings = require("games.linden.island.buildings")
local Lanes = require("games.linden.island.lanes")
local Buckets = require("engine.world.buckets")
local abs, min, max = math.abs, math.min, math.max
local reach = 22

-- Tie the old sawmill chalets and barn to their access road. The last number is the rise in metres.
local forest = {
    [-2872] = {-2872,-2693,0.65}, [-2847] = {-2847,-2692,0.85}, [-2823] = {-2823,-2687,1.05},
    [-2875] = {-2875,-2693,1.35}, [-2841] = {-2841,-2691,0.12}, [-2857] = {-2900,-2614,1.3},
}

-- The row foundations already grade the front walk up to the nearest street.
local function approach(b, x, z, dx, dz, road, t)
    if b.kind ~= "terrace" then return false end
    local sideways = b.yaw == 90
    local front = (sideways and x-b.x or z-b.z)*b.facing
    local depth = (sideways and b.w or b.d)/2
    if front <= depth-1 or (sideways and dz or dx) > 1 then return false end
    if not road then return true end
    local ahead = sideways and road.x + road.tx*t - x or road.z + road.tz*t - z
    return ahead*b.facing >= 0
end

local function weight(gap)
    return ((reach-gap)/(gap+0.1))^1.35
end

-- Blend the back gardens of the two high villages before the bank falls away into the valley.
return function(ground, fade)
    local pads = Buckets.new(32)
    for _, b in ipairs(buildings) do
        if b.y > 60 and b.kind ~= "lookout" then
            local level = forest[b.x]
            if level and (b.kind == "chalet" or b.kind == "barn") then
                b.y = ground(level[1], level[2]) + level[3]
            end
            local w, d = b.w/2 + reach+1, b.d/2 + reach+1
            pads:add(b, b.x-w, b.z-d, b.x+w, b.z+d)
        end
    end

    local function grade(x, z, y, list)
        local gap, road, t = Lanes.nearest(x, z)
        if gap <= 0.1 or gap < 1.75 and not road.road.bend then return y end
        local total, sum, nearest = 0, 0, reach
        for i = 1, #list do
            local b = list[i]
            local dx, dz = max(0, abs(x-b.x)-b.w/2-0.45), max(0, abs(z-b.z)-b.d/2-0.45)
            local dist = math.sqrt(dx*dx + dz*dz)
            if b.kind == "chalet" and dist < 1.5 then return b.y end
            if dist < reach then
                if approach(b, x, z, dx, dz, road, t) then return y end
                local factor = weight(dist)
                total, sum = total + b.y*factor, sum + factor
                nearest = min(nearest, dist)
            end
        end
        if sum == 0 then return y end
        if road and road.road.kind ~= "trail" then
            local factor = weight(gap)
            local level = ground(road.x+road.tx*t, road.z+road.tz*t)
            total, sum = total + level*factor, sum + factor
        end
        return y + (total/sum - y) * fade((reach-nearest)/10)
    end

    -- Cache only the fixed terrain vertices inside the two small hillside districts.
    local vertices = {}
    return function(x, z)
        local list = pads:at(x, z)
        if not list then return ground(x, z) end
        local key = x%2 == 0 and z%2 == 0 and x+65536*z
        local v = key and vertices[key]
        if v then return v[1], v[2] end
        local y, distance = ground(x, z)
        y = grade(x, z, y, list)
        if key then vertices[key] = {y, distance} end
        return y, distance
    end
end
