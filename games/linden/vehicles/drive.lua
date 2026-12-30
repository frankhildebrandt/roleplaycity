local Chassis = require("games.linden.vehicles.chassis")
local Collision = require("games.linden.vehicles.collision")
local Lanes = require("games.linden.island.lanes")
local Klint = require("games.linden.klint.plan").bounds
local Garage = require("games.linden.klint.kcpd.ramp")
local Route = require("games.linden.klint.expressway.route")
local Power = require("games.linden.vehicles.power")
local Damage = require("games.linden.vehicles.damage")
local Air = require("games.linden.vehicles.air")
local Ride = require("games.linden.vehicles.ride")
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

local function limit(car)
    local x, z = car.x, car.z
    if z >= Klint.top and z <= Klint.bottom and x >= Klint.left and x <= Klint.right then
        if Garage.layer(x, car.y, z) then return 6 end
        return Route.onDeck(x, car.y, z) and limits.main or limits.street
    end
    local verge, lane = Lanes.nearest(x, z)
    if verge > 1 then return 6 end
    local road = lane.road
    if road.speed and road.speed < 40 then return limits.street end
    return limits[road.kind]
end

-- Transfer only the closing component of a collision into lasting damage.
local function stop(car, hit, speed, mass)
    local other = hit and hit.other
    Damage.impact(car, hit, speed, mass, other and Power.spec(other).mass)
    car.speed, car.slip, car.gear = 0, 0, 0
    if car.damage == 1 then car.rpm = 0 end
end

-- Advance the rear axle, then rotate the centre about it. Tighter turns belong to low speeds.
local function advance(fleet, car, right, gas, brake, dt)
    local spec = car.spec
    local lock = Chassis.lock(car.speed) * min(1, spec.axle / Chassis.axle)
    car.steer = approach(car.steer, right * lock, lock * dt * (right == 0 and 5 or 3.6))
    local mass, last = Power.spec(car).mass, car.speed
    local wind, side = Air.forces(car, fleet.world.environment)
    local grade = Ride.grade(fleet.world, car)
    local nextSpeed = Power.step(car, gas, brake, limit(car), dt, grade, wind)
    local drift = Air.slip(car, dt, side, mass) * dt
    local distance = (nextSpeed + car.speed) * dt / 2
    if distance == 0 then
        Ride.update(fleet.world, car, dt, last)
        return
    end
    local turn = -distance * tan(car.steer) / (2 * spec.axle)
    local mid, yaw = car.yaw + turn/2, Chassis.angle(car.yaw + turn)
    local x = car.x - sin(mid)*distance + spec.axle * (sin(car.yaw) - sin(yaw))
    local z = car.z - cos(mid)*distance + spec.axle * (cos(car.yaw) - cos(yaw))
    x, z = x + cos(mid)*drift, z - sin(mid)*drift
    local y = Route.surface(fleet.world, car, x, z)
    local blocked, hit = Collision.blocked(fleet, car, x, y, z, yaw)
    if blocked then
        stop(car, hit, (last + nextSpeed)/2, mass)
        Ride.update(fleet.world, car, dt, last, side)
        return
    end
    car.x, car.y, car.z, car.yaw, car.speed = x, y, z, yaw, nextSpeed
    Ride.update(fleet.world, car, dt, last, side)
    local renter = car.keeper
    if renter and renter.rental == car then
        local lease = renter.economy.lease
        lease.meters = lease.meters + math.abs(distance)
    end
    car.wheel = Chassis.angle(car.wheel - distance / spec.radius)
    if spec.crank then car.crank = Chassis.angle(car.crank - distance / (2.5 * spec.radius)) end
end

-- The brake lamps show the foot on the pedal, not the loss of speed. Coasting, a slope, a speed limit and a vehicle
-- that waits without input keep them dark.
local function braking(car, move, gas, brake)
    return car.speed * gas < 0 or (brake and (move ~= nil or car.speed ~= 0)) or false
end

return function(fleet, car, move, dt)
    local right, gas, brake = controls(move)
    car.braking = braking(car, move, gas, brake)
    local steps = math.max(1, math.ceil(dt * 60))
    for _ = 1, steps do advance(fleet, car, right, gas, brake, dt / steps) end
end
