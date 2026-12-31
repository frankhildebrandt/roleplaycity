local Air = require("games.linden.vehicles.air")
local Chassis = require("games.linden.vehicles.chassis")
local Drivetrain = require("games.linden.vehicles.dynamics.drivetrain")
local Feel = require("games.linden.vehicles.dynamics.feel")
local Ground = require("games.linden.vehicles.dynamics.ground")
local Route = require("games.linden.klint.expressway.route")
local Setup = require("games.linden.vehicles.dynamics.setup")
local Steering = require("games.linden.vehicles.dynamics.steering")
local Tyre = require("games.linden.vehicles.dynamics.tyre")
local abs, cos, max, min, sin, sqrt = math.abs, math.cos, math.max, math.min, math.sin, math.sqrt
local gravity, wheels = 9.81, 95      -- the rotating parts of the drive weigh as much as this many kg at the tyre
local Dynamics = {}

-- The speed along the nose and to the right. Yaw grows to the left, so turning right is a negative rate.
function Dynamics.velocity(car)
    local c, s = cos(car.yaw), sin(car.yaw)
    return -car.vx * s - car.vz * c, car.vx * c - car.vz * s
end

function Dynamics.stop(car)
    car.vx, car.vz, car.turn, car.push, car.pull, car.spin, car.speed = 0, 0, 0, 0, 0, 0, 0
end

-- Rise over run between the axles.
local function grade(world, car)
    local spec, s, c = car.spec, sin(car.yaw), cos(car.yaw)
    local dx, dz = s * spec.axle, c * spec.axle
    return (Route.surface(world, car, car.x - dx, car.z - dz) - Route.surface(world, car, car.x + dx, car.z + dz))
        / (2 * spec.axle)
end

-- The load on both axles in newtons. Braking and downforce press on the nose, thrust on the tail. A high body leans on
-- the outer tyres in a bend, and a tyre with twice the load holds less than twice as much.
local function loads(car, setup, u)
    local weight, air = setup.mass * gravity, 0.6125 * u * u
    local transfer = setup.mass * car.push * setup.lever / setup.base
    local lean = min(1, abs(car.pull) * setup.lever / (gravity * setup.track))
    local share = 1 - 0.17 * lean * lean
    local nose = max(0.12 * weight, weight * setup.tail / setup.base - transfer) + air * setup.lift.front
    local tail = max(0.12 * weight, weight * setup.nose / setup.base + transfer) + air * setup.lift.rear
    return nose * share, tail * share
end

-- Tyres that turn faster than the road lose some push and most of their hold on the side. Driven wheels gain speed from
-- the torque the road does not take. The traction control eases off once they spin visibly, and keeps some grip for the
-- side while the axle already leans on it.
local function traction(car, limit, drive, slip, dt)
    if drive == 0 then
        car.spin = car.spin * 0.6
        return 0, 1 - 0.55 * min(1, car.spin / 7)
    end
    local lean = Feel.assist * min(1, slip / Tyre.peak)
    local push = min(abs(drive), limit * sqrt(1 - lean * lean) * (lean > 0.2 and 0.97 or 2))
    if car.spin > 2.2 then push = min(push, 0.9 * limit) end
    local hold = car.spin > 0.6 and 0.88 or 0.97
    local taken = min(push, hold * limit)
    if car.spin > 0.05 then taken = max(taken, min(hold * limit, push + car.spin * wheels / dt)) end
    car.spin = max(0, min(18, car.spin + (push - taken) * dt / wheels))
    return drive < 0 and -taken or taken, 1 - 0.55 * min(1, car.spin / 7)
end

-- One slice of motion on two axles. Positive forces push along the nose and to the right. Each axle brakes with the
-- share of the load it carries, so that the nose bites when the tail gets light.
local function slice(car, setup, demand, resist, aside, grip, wish, dt)
    local u, v = Dynamics.velocity(car)
    local nose, tail = loads(car, setup, u)
    nose, tail = nose * setup.front * grip, tail * setup.rear * grip
    local cd, sd = cos(car.steer), sin(car.steer)
    local front, back = v - car.turn * setup.nose, v + car.turn * setup.tail
    local driven, behind = demand.drive * setup.drive, demand.hand and 0 or demand.drive * (1 - setup.drive)
    local loose, trail = 1, 1
    if demand.drive ~= 0 or car.spin > 0 then
        local pace = abs(u) + 0.5
        if setup.drive < 0.5 then behind, trail = traction(car, tail, behind, abs(back) / pace, dt)
        else driven, loose = traction(car, nose, driven, abs(front*cd - u*sd) / pace, dt) end
    end
    local m, share = 0.5 * setup.mass, nose / (nose + tail)
    local ax, ay = Tyre.axle(nose, u*cd + front*sd, front*cd - u*sd, driven, demand.brake * share + demand.drag * setup.drive,
                             false, m, 0.8 / (1/setup.mass + setup.nose^2/setup.inertia), dt)
    local bx, by = Tyre.axle(tail, u, back, behind, demand.brake * (1 - share) + demand.drag * (1 - setup.drive),
                             demand.hand, m, 0.8 / (1/setup.mass + setup.tail^2/setup.inertia), dt)
    ay, by = ay * loose, by * trail
    local side = ax*sd + ay*cd
    local fu = ax*cd - ay*sd + bx + resist
    local fv = side + by + aside
    local moment = by * setup.tail - side * setup.nose
    if not demand.hand then moment = moment + setup.inertia * Feel.stability * grip * (wish - car.turn) end
    local pu, pv = fu / setup.mass, fv / setup.mass
    local c, s = cos(car.yaw), sin(car.yaw)
    car.vx, car.vz = car.vx + (pv*c - pu*s) * dt, car.vz - (pu*c + pv*s) * dt
    car.turn = car.turn + moment / setup.inertia * dt
    car.push, car.pull = car.push + (pu - car.push) * 0.3, car.pull + (pv - car.pull) * 0.3
end

-- Without a foot on the pedal a crawling car comes to rest, also on a slope.
local function rests(car, gas, u, v)
    return gas == 0 and abs(u) < 0.3 and abs(v) < 0.3 and abs(car.turn) < 0.15
end

-- Advance the motion by one tick and return the place and heading it leads to. Nothing here looks for obstacles.
-- The state is complete, so a client that starts from the same numbers arrives at the same place.
function Dynamics.step(world, car, input, dt)
    local setup = Setup.read(car)
    local u, v = Dynamics.velocity(car)
    if rests(car, input.gas, u, v) then
        Dynamics.stop(car)
        Drivetrain.idle(car, setup, dt)
        car.steer = car.steer * max(0, 1 - 8 * dt)
        if input.right ~= 0 then Steering.turn(car, setup, 0, 0, input.right, 1, dt) end
        return car.x, car.z, car.yaw
    end
    local grip, soft = Ground.read(world, car.x, car.z)
    if grip < 1 and setup.wet ~= 0 then grip = grip * (1 + setup.wet) end
    grip = grip * (1 - 6 * (car.hover or 0))
    local slope = grade(world, car)
    car.climb = slope * u
    local drag, wind = Air.forces(car, world.environment, setup.area)
    local climb = -setup.mass * gravity * slope / sqrt(1 + slope * slope)
    local rolling = -max(-1, min(1, 2 * u)) * soft * setup.mass * gravity
    wind = wind - v / (abs(v) + 0.5) * min(1.1, max(0, soft - 0.02) * abs(v)) * setup.mass * gravity
    local demand = Drivetrain.demand(car, setup, input, u, climb + rolling, dt)
    local wish = Steering.turn(car, setup, u, v, input.right, grip, dt)
    local x, z, yaw = car.x, car.z, car.yaw
    local distance = 0
    for _ = 1, 2 do
        slice(car, setup, demand, drag + climb + rolling, wind, grip, wish, dt / 2)
        local c, s = cos(car.yaw), sin(car.yaw)
        local swing = car.turn * setup.ahead
        x, z = x + (car.vx + swing * c) * dt / 2, z + (car.vz - swing * s) * dt / 2
        car.yaw = car.yaw + car.turn * dt / 2
    end
    yaw, car.yaw = Chassis.angle(car.yaw), yaw
    u = -car.vx * sin(yaw) - car.vz * cos(yaw)
    Drivetrain.consume(car, demand, (car.speed + u) / 2 * dt, setup, dt)
    distance = (abs(u) + car.spin) * dt * (u < 0 and -1 or 1)
    car.speed = u
    return x, z, yaw, distance
end

return Dynamics
