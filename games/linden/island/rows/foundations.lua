local Buckets = require("engine.world.buckets")
local Lanes = require("games.linden.island.lanes")
local rows = require("games.linden.island.rows")
local abs, max = math.abs, math.max

-- Set the plinth from the doorstep. Stepped terraces can follow a hillside without
-- tilting the walls or lifting the paved street in front of them.
return function(height, fade)
    local pads = Buckets.new(32)
    for _, b in ipairs(rows) do
        local x = b.x + (b.yaw == 90 and b.w * b.facing/2 or 0)
        local z = b.z + (b.yaw == 0 and b.d * b.facing/2 or 0)
        b.y = height(x, z)
        if b.y ~= 0 or height(b.x, b.z) ~= 0 then
            local w, d = b.w/2 + 5, b.d/2 + 5
            pads:add(b, b.x - w, b.z - d, b.x + w, b.z + d)
        end
    end

    return function(x, z)
        local y, distance = height(x, z)
        local near = pads:at(x, z)
        if not near then return y, distance end
        local amount, total, weight = 0, 0, 0
        for i = 1, #near do
            local b = near[i]
            local side, endwall = abs(x-b.x)-b.w/2, abs(z-b.z)-b.d/2
            if b.yaw == 90 then side, endwall = endwall, side end
            local gap = max(side/3, endwall/5, 0)
            if gap < 1 then
                local strength = fade((1-gap)/0.82)
                local factor = strength / (0.03 + gap*gap)
                total, weight = total + b.y * factor, weight + factor
                amount = max(amount, strength)
            end
        end
        if weight > 0 then
            local edge = Lanes.nearest(x, z)
            y = y + (total/weight - y) * amount * fade((edge - 3.8) / 1.15)
        end
        return y, distance
    end
end
