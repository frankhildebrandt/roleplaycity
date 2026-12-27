local Chassis = require("games.linden.vehicles.chassis")
local Collision = require("games.linden.vehicles.collision")
local Lanes = require("games.linden.island.lanes")
local abs, min, max = math.abs, math.min, math.max
local sin, cos, tan = math.sin, math.cos, math.tan
local limits = {main = 20, street = 14, ["local"] = 18, trail = 8}

local function approach(value, target, step)
    return max(value - step, min(value + step, target))
end

-- Protocol.readMove normalizes diagonals. Restore full pedal travel while steering.
local function controls(move)
    if not move then return 0, 0, true end
    local right, gas = move.right or move.x or 0, move.forward or -(move.z or 0)
    if right*right + gas*gas >= 0.999 then
        local scale = max(abs(right), abs(gas))
        right, gas = right / scale, gas / scale
    end
    return right, gas, move.run
end

local function limit(x, z)
    local verge, lane = Lanes.nearest(x, z)
    if verge > 1 then return 6 end
    local road = lane.road
    if road.speed and road.speed < 40 then return limits.street end
    return limits[road.kind]
end

-- Opposite throttle brakes first. A short hold at zero lets the driver stop without reversing.
local function speed(car, gas, brake, dt)
    local v = car.speed
    if brake or gas == 0 then
        car.shift = nil
        return approach(v, 0, dt * (brake and 10 or 1.65 + 0.08*abs(v)))
    end
    if v*gas < 0 then
        local nextSpeed = approach(v, 0, 8.5 * dt)
        if nextSpeed == 0 then car.shift = 0.18 end
        return nextSpeed
    end
    if car.shift then
        car.shift = car.shift - dt
        if car.shift > 0 then return 0 end
        car.shift = nil
    end
    local target = gas * (gas > 0 and limit(car.x, car.z) or 5)
    return approach(v, target, dt * (gas > 0 and 4.2 or 3.2))
end

-- Advance the rear axle, then rotate the centre about it. Tighter turns belong to low speeds.
local function advance(fleet, car, right, gas, brake, dt)
    local lock = Chassis.lock(car.speed)
    car.steer = approach(car.steer, right * lock, lock * dt * (right == 0 and 5 or 3.6))
    local nextSpeed = speed(car, gas, brake, dt)
    local distance = (nextSpeed + car.speed) * dt / 2
    if distance == 0 then return end
    local turn = -distance * tan(car.steer) / (2 * Chassis.axle)
    local mid, yaw = car.yaw + turn/2, Chassis.angle(car.yaw + turn)
    local x = car.x - sin(mid)*distance + Chassis.axle * (sin(car.yaw) - sin(yaw))
    local z = car.z - cos(mid)*distance + Chassis.axle * (cos(car.yaw) - cos(yaw))
    local y = fleet.world:height(x, z)
    if Collision.blocked(fleet, car, x, y, z, yaw) then
        car.speed = 0
        return
    end
    car.x, car.y, car.z, car.yaw, car.speed = x, y, z, yaw, nextSpeed
    car.wheel = Chassis.angle(car.wheel - distance / Chassis.radius)
end

return function(fleet, car, move, dt)
    local right, gas, brake = controls(move)
    local steps = math.max(1, math.ceil(dt * 60))
    for _ = 1, steps do advance(fleet, car, right, gas, brake, dt / steps) end
end
