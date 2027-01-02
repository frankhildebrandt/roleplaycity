local Air = require("games.linden.vehicles.air")
local Chassis = require("games.linden.vehicles.chassis")
local Collision = require("games.linden.vehicles.collision")
local Damage = require("games.linden.vehicles.damage")
local Gravity = require("games.linden.gravity")
local Power = require("games.linden.vehicles.power")
local Ride = require("games.linden.vehicles.ride")
local Route = require("games.linden.klint.expressway.route")
local cos, max, min, sin, tan = math.cos, math.max, math.min, math.sin, math.tan

-- A cycle leans into its bends and falls over instead of sliding, so whatever it hits ends the ride.
local function stop(fleet, car, hit, speed)
    if hit and hit.person then
        Gravity.strike(fleet.world, hit.person, -sin(car.yaw) * speed, -cos(car.yaw) * speed, car)
    elseif hit then
        local other, closing = hit.other, -speed * (hit.nx * sin(car.yaw) + hit.nz * cos(car.yaw))
        if other then
            local vx, vz = Collision.motion(other)
            closing = closing - vx * hit.nx - vz * hit.nz
        end
        if not fleet.foretold then
            Damage.impact(car, hit, closing, nil, Power.mass(car), other and Power.mass(other))
        end
    end
    car.speed, car.slip, car.gear = 0, 0, 0
    if car.damage == 1 then car.rpm = 0 end
end

-- Keep the wheels on their arc. The rear one goes first, then the frame turns about it.
return function(fleet, car, input, dt)
    local spec, gas, brake = car.spec, input.gas, input.brake or input.hand
    car.vx = nil
    local lock = Chassis.lock(car.speed) * min(1, spec.axle / Chassis.axle)
    local turning = lock * dt * (input.right == 0 and 5 or 3.6)
    car.steer = max(car.steer - turning, min(car.steer + turning, input.right * lock))
    local last = car.speed
    local wind, side = Air.forces(car, fleet.world.environment)
    local speed = Power.step(car, gas, brake, spec.limit, dt, Ride.grade(fleet.world, car), wind)
    local drift = Air.slip(car, dt, side, Power.mass(car)) * dt
    local distance = (speed + last) * dt / 2
    if distance == 0 then return end
    local turn = -distance * tan(car.steer) / (2 * spec.axle)
    local mid, yaw = car.yaw + turn/2, Chassis.angle(car.yaw + turn)
    local x = car.x - sin(mid)*distance + spec.axle * (sin(car.yaw) - sin(yaw)) + cos(mid)*drift
    local z = car.z - cos(mid)*distance + spec.axle * (cos(car.yaw) - cos(yaw)) - sin(mid)*drift
    local y = Route.surface(fleet.world, car, x, z)
    local blocked, hit = Collision.blocked(fleet, car, x, y, z, yaw)
    if blocked then return stop(fleet, car, hit, (last + speed)/2) end
    car.x, car.y, car.z, car.yaw, car.speed = x, y, z, yaw, speed
    car.wheel = Chassis.angle(car.wheel - distance / spec.radius)
    if spec.crank then car.crank = Chassis.angle(car.crank - distance / (2.5 * spec.radius)) end
end
