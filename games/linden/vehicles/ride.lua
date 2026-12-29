local Power = require("games.linden.vehicles.power")
local Suspension = require("games.linden.vehicles.suspension")
local Air = require("games.linden.vehicles.air")
local Ride = {}

-- Acceleration from the final movement includes braking and crash impulses.
function Ride.update(world, car, dt, last, side)
    local mass = Power.spec(car).mass
    local forward = dt > 0 and (car.speed - last) / dt or 0
    local turn = car.speed^2 * math.tan(car.steer) / (2 * car.spec.axle)
    return Suspension.step(world, car, dt, mass, forward, turn + (side or 0) / mass)
end

-- Keep the pitch of the road independent of the pitch of the sprung body.
function Ride.grade(world, car)
    local s = car.suspension
    if not s or s.x ~= car.x or s.z ~= car.z then
        s = Suspension.step(world, car, 0, Power.spec(car).mass)
    end
    local slope = 0
    for _, w in ipairs(s.wheels) do slope = slope + w.front * w.ground end
    return slope / (#s.wheels * car.spec.axle)
end

-- The rendered chassis follows interpolated tyre contacts, including after the last packet.
function Ride.observe(world, cars, dt)
    for _, car in pairs(cars) do
        if car.driver and car.spec then
            local _, side = Air.forces(car, world.environment)
            Ride.update(world, car, dt, car.previousSpeed or car.speed, side)
            car.previousSpeed = car.speed
        else
            car.previousSpeed, car.suspension = nil, nil
        end
    end
end

return Ride
