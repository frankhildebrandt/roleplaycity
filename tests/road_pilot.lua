local Atlas = require("games.linden.island.atlas")
local Chassis = require("games.linden.vehicles.chassis")

-- Joins the pieces of a named road into one line of points.
local function line(name)
    for _, road in ipairs(Atlas.roads) do
        if road.name == name then return road.points end
    end
    error("Unknown road " .. name)
end

-- A driver who follows a road. It aims at a point some way ahead and slows down for bends, always in the same way, so
-- that two runs can be compared. Returns the start and a function that gives the next move.
return function(name, fastest)
    local points, at = line(name), 1
    local a, b = points[1], points[2]
    local start = {x = a.x, z = a.z, yaw = math.atan2(a.x - b.x, a.z - b.z)}
    local function away(car, i) return (points[i].x - car.x)^2 + (points[i].z - car.z)^2 end
    local function aim(car, reach)
        local i = at
        while points[i + 1] and away(car, i) < reach^2 do i = i + 1 end
        return Chassis.angle(math.atan2(car.x - points[i].x, car.z - points[i].z) - car.yaw), i
    end
    return start, function(car)
        local speed = math.abs(car.speed)
        while points[at + 1] and away(car, at + 1) <= away(car, at) do at = at + 1 end
        local near, index = aim(car, 7 + 0.45 * speed)
        local far = aim(car, 20 + 2.4 * speed)
        local wanted = fastest / (1 + 5 * math.max(0, math.abs(far) - 0.06))
        return {right = math.max(-1, math.min(1, -near * 3.2)), forward = math.max(-1, math.min(1, (wanted - speed) * 0.4))},
               index == #points
    end
end
