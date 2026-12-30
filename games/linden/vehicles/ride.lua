local Power = require("games.linden.vehicles.power")
local Suspension = require("games.linden.vehicles.suspension")
local Air = require("games.linden.vehicles.air")
local Flames = require("games.linden.vehicles.custom.flames")
local Slide = require("games.linden.vehicles.slide")
local Ride = {}

-- Acceleration from the final movement includes braking and crash impulses. A sliding car turns faster or slower than
-- its front wheels point.
function Ride.update(world, car, dt, last, side)
    if car.tumbling then
        car.suspension = nil
        return
    end
    local mass = Power.spec(car).mass
    local forward = dt > 0 and (car.speed - last) / dt or 0
    local turn = car.turn and -car.turn * car.speed or car.speed^2 * math.tan(car.steer) / (2 * car.spec.axle)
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

-- The body follows its springs, and the picture its nitrous oxide: "rush" rises and falls within half a second.
local function follow(world, car, dt)
    local _, side = Air.forces(car, world.environment)
    local rush = car.rush or 0
    car.rush = rush + ((car.burning and 1 or 0) - rush) * (1 - math.exp(-6 * dt))
    Flames.watch(car)
    Ride.update(world, car, dt, car.previousSpeed or car.speed, side)
    car.previousSpeed = car.speed
end

-- The rendered chassis follows interpolated tyre contacts, including after the last packet. The driver's own car moves
-- later in the frame and takes care of itself.
function Ride.observe(world, cars, dt, own)
    for _, car in pairs(cars) do
        if (car.driver or car.tumbling or car.load) and car.spec then
            if car ~= own then
                Slide.observe(car, dt)
                follow(world, car, dt)
            end
        elseif car.previousSpeed or car.suspension or car.passed then
            car.previousSpeed, car.suspension = nil, nil
            Slide.forget(car)
        end
    end
end

Ride.follow = follow

return Ride
