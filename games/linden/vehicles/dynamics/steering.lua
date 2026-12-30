local Feel = require("games.linden.vehicles.dynamics.feel")
local Tyre = require("games.linden.vehicles.dynamics.tyre")
local abs, atan, atan2, max, min = math.abs, math.atan, math.atan2, math.max, math.min
-- The part of a value beyond a bound on either side.
local function beyond(value, bound)
    return value - max(-bound, min(bound, value))
end

local Steering = {stop = 0.62}      -- radians to either side, also the limit in replication/packet.lua

-- The wheel angle that holds the tightest curve at this speed, and the same with the slip a tyre needs for it.
local function reach(setup, u, grip)
    local curve = atan(setup.base * setup.front * grip * 9.81 / max(1, u * u))
    return min(Steering.stop, curve), min(Steering.stop, curve + 1.05 * Tyre.peak)
end

function Steering.lock(setup, u, grip)
    local _, lock = reach(setup, u, grip or 1)
    return lock
end

-- Keys only know full left and full right. The faster the car, the less of the wheel they use, and once the tail slides
-- the front wheels already turn towards the way the car is really going. Return the turning rate the driver asks for.
-- Beyond the widest drift the nose follows the motion again, so a slide does not end in a spin.
function Steering.turn(car, setup, u, v, right, grip, dt)
    local curve, lock = reach(setup, u, grip)
    local slide = u > 4 and atan2(v + car.turn * setup.tail, u) or 0
    local target = max(-Steering.stop, min(Steering.stop, right * lock + Feel.counter * beyond(slide, Tyre.peak) + setup.steer))
    local step = dt * max(1.1, lock * (right == 0 and 9 or 6.5))
    car.steer = max(car.steer - step, min(car.steer + step, target))
    local rate = -u * math.tan(right * curve) / setup.base
    local bound = 0.96 * setup.front * grip * 9.81 / max(3, abs(u))
    return max(-bound, min(bound, rate)) - Feel.catch * beyond(slide, Feel.drift)
end

return Steering
