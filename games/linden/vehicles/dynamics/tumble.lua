local Chassis = require("games.linden.vehicles.chassis")
local Damage = require("games.linden.vehicles.damage")
local Feel = require("games.linden.vehicles.dynamics.feel")
local Hinges = require("games.linden.vehicles.doors.hinges")
local Impact = require("games.linden.vehicles.dynamics.impact")
local Rotation = require("games.linden.character.animation.rotation")
local Route = require("games.linden.klint.expressway.route")
local Setup = require("games.linden.vehicles.dynamics.setup")
local Zones = require("games.linden.vehicles.damage.zones")
local abs, cos, max, min, sin, sqrt = math.abs, math.cos, math.max, math.min, math.sin, math.sqrt
local gravity, slices = 9.81, 4
local Tumble = {}

-- Everything that can touch the ground, in the frame of the car: four wheels, the floor and the roof, which is
-- narrower and shorter than the floor.
local function build(spec)
    local points = {}
    local function add(x, y, z, zone)
        points[#points+1] = {x = x, y = y, z = z, zone = zone}
    end
    for side = -1, 1, 2 do
        for sign = -1, 1, 2 do
            add(side * spec.track, 0, sign * spec.axle)
        end
    end
    local long = spec.height > 2.2
    for side = -1, 1, 2 do
        for sign = -1, 1, 2 do
            local bumper = sign < 0 and Zones.front or Zones.rear
            add(side * 0.92 * spec.halfWidth, 0.3, sign * 0.97 * spec.halfLength, bumper)
            add(side * 0.95 * spec.halfWidth, 0.52 * spec.height, sign * 0.8 * spec.halfLength, side < 0 and Zones.left or Zones.right)
            add(side * (long and 0.92 or 0.72) * spec.halfWidth, spec.height, (long and sign * 0.95 or 0.12 + sign * 0.3) * spec.halfLength, Zones.roof)
        end
    end
    return points
end

local shapes = setmetatable({}, {__mode = "k"})

local function shape(spec)
    shapes[spec] = shapes[spec] or build(spec)
    return shapes[spec]
end

-- The ground below a car in the air. It remembers its road, so a jump on a bridge does not end below it.
local road = {}

local function ground(world, car, x, z)
    road.y = car.base or car.y
    return Route.surface(world, road, x, z)
end

Tumble.ground = ground

-- Leave the road with the given height above it. The turning rates point along the axes of the world.
function Tumble.start(car, pitch, roll, rise, wx, wz)
    car.tumbling, car.pitch, car.roll, car.rise = true, pitch, roll, rise
    car.wx, car.wz, car.still, car.hover = wx, wz, 0, 0
    car.burning, car.spin, car.suspension = false, 0, nil
end

function Tumble.stop(car)
    car.tumbling, car.pitch, car.roll, car.rise, car.wx, car.wz = nil, nil, nil, nil, nil, nil
    car.still, car.righting, car.hover, car.low, car.base = nil, nil, 0, nil, nil
end

-- How far the lowest corner lies below the reference point of the car. On its wheels that is nothing.
function Tumble.reach(car)
    local lowest = 0
    for _, p in ipairs(shape(car.spec)) do
        local _, y = Chassis.turn(car.pitch, car.roll, p.x, p.y, p.z)
        lowest = min(lowest, y)
    end
    return lowest
end

-- Turn a torque in the world into a change of the rates. The body resists least around its long axis.
local function spin(b, tx, ty, tz)
    local i, q = b.inverse, b.back
    local x, y, z = Rotation.apply(q, tx, ty, tz)
    return Rotation.apply(b.q, x * i[1], y * i[2], z * i[3])
end

-- Push at one point and return how fast that point gives way along the push for one newton second.
local function push(b, rx, ry, rz, jx, jy, jz)
    b.vx, b.vy, b.vz = b.vx + jx / b.mass, b.vy + jy / b.mass, b.vz + jz / b.mass
    local x, y, z = spin(b, ry*jz - rz*jy, rz*jx - rx*jz, rx*jy - ry*jx)
    b.wx, b.wy, b.wz = b.wx + x, b.wy + y, b.wz + z
end

local function yield(b, rx, ry, rz, nx, ny, nz)
    local x, y, z = spin(b, ry*nz - rz*ny, rz*nx - rx*nz, rx*ny - ry*nx)
    return 1 / b.mass + (y*rz - z*ry)*nx + (z*rx - x*rz)*ny + (x*ry - y*rx)*nz
end

local function speed(b, rx, ry, rz)
    return b.vx + b.wy*rz - b.wz*ry, b.vy + b.wz*rx - b.wx*rz, b.vz + b.wx*ry - b.wy*rx
end

-- Friction of one contact. A wheel rolls along the car and holds across it, bodywork scrapes in every direction.
local function drag(b, p, rx, ry, rz, normal, grip, locked)
    local vx, _, vz = speed(b, rx, ry, rz)
    local ax, az = b.sx, b.sz                                    -- the axle, pointing to the right
    local across, along = vx*ax + vz*az, -vx*az + vz*ax
    local hold, roll = grip, locked and grip or 0.02
    if p.zone then hold, roll = Feel.scratch, Feel.scratch end
    local side = max(-hold * normal, min(hold * normal, -across / yield(b, rx, ry, rz, ax, 0, az)))
    local ahead = max(-roll * normal, min(roll * normal, -along / yield(b, rx, ry, rz, -az, 0, ax)))
    push(b, rx, ry, rz, ax*side - az*ahead, 0, az*side + ax*ahead)
end

-- Hard blows crumple the body where it lands, or bend the suspension of the wheel that takes them.
local function hurt(b, car, p, closing, mass)
    if b.quiet or closing < (p.zone and 1.6 or 6.5) then return end
    local zone = p.zone or (p.x < 0 and Zones.left or Zones.right)
    Damage.blow(car, zone, b.mass, 0.5 * mass * (closing^2 - (p.zone and 1.6 or 6.5)^2) * (p.zone and Feel.rollover or 1))
    Hinges.strike(car, zone, p.z)
end

-- Hold one point above the ground. Return whether it touches.
local function touch(b, world, car, p, dt, locked)
    local rx, ry, rz = Rotation.apply(b.q, p.x, p.y - b.lever, p.z + b.ahead)
    local x, y, z = b.x + rx, b.y + ry, b.z + rz
    local depth = ground(world, car, x, z) - y
    if depth <= 0 then return false end
    local nx, ny, nz = b.nx, b.ny, b.nz
    local vx, vy, vz = speed(b, rx, ry, rz)
    local closing = -(vx*nx + vy*ny + vz*nz)
    local lift = min(1.5, 0.12 / dt * max(0, depth - 0.01))
    local mass = 1 / yield(b, rx, ry, rz, nx, ny, nz)
    local normal = mass * max(0, closing * (1 + (p.zone and closing > 1 and Feel.bounce or 0)) + lift)
    if normal == 0 then return true end
    hurt(b, car, p, closing, mass)
    push(b, rx, ry, rz, nx*normal, ny*normal, nz*normal)
    drag(b, p, rx, ry, rz, normal, b.grip, locked)
    return true
end

-- Gather the motion of the centre of mass, which lies above the road and a little ahead of the middle.
local function gather(world, car, quiet)
    local setup, spec = Setup.read(car), car.spec
    local q = Rotation.euler({}, car.pitch, car.yaw, car.roll)
    local lever, ahead = setup.lever, setup.ahead
    local x, y, z = Rotation.apply(q, 0, lever, -ahead)
    local m, tall = setup.mass, spec.height^2 / 4
    local dx = ground(world, car, car.x + 0.6, car.z) - ground(world, car, car.x - 0.6, car.z)
    local dz = ground(world, car, car.x, car.z + 0.6) - ground(world, car, car.x, car.z - 0.6)
    local n = 1 / sqrt(1 + (dx*dx + dz*dz) / 1.44)
    return {
        q = q, back = Rotation.inverse({}, q), mass = m, lever = lever, ahead = ahead, quiet = quiet,
        x = car.x + x, y = car.y + y, z = car.z + z, vx = car.vx, vy = car.rise, vz = car.vz,
        wx = car.wx, wy = car.turn, wz = car.wz, nx = -dx / 1.2 * n, ny = n, nz = -dz / 1.2 * n,
        inverse = {3 / (m * (spec.halfLength^2 + tall)), 1 / setup.inertia, 3 / (m * (spec.halfWidth^2 + tall))},
        sx = cos(car.yaw), sz = -sin(car.yaw), grip = setup.front,
    }
end

-- Turn by the rates of one slice, written as a quaternion.
local function turn(b, dt)
    local rate = sqrt(b.wx^2 + b.wy^2 + b.wz^2)
    if rate < 1e-6 then return end
    local q = Rotation.around({}, b.wx / rate, b.wy / rate, b.wz / rate, rate * dt)
    Rotation.multiply(b.q, q, b.q)
    Rotation.inverse(b.back, b.q)
end

local function slice(b, world, car, points, dt, locked)
    b.vy = b.vy - gravity * dt
    b.x, b.y, b.z = b.x + b.vx * dt, b.y + b.vy * dt, b.z + b.vz * dt
    turn(b, dt)
    local wheels, body = 0, 0
    for _, p in ipairs(points) do
        if touch(b, world, car, p, dt, locked) then
            if p.zone then body = body + 1 else wheels = wheels + 1 end
        end
    end
    local calm = 1 - (body > 0 and 1.6 or 0.12) * dt
    b.wx, b.wy, b.wz = b.wx * calm, b.wy * calm, b.wz * calm
    return wheels, body
end

-- Upright on its wheels and no longer rocking, the car drives on. The springs take up the rest of the fall.
local function landed(b, car, wheels, body, fall)
    local _, up = Rotation.apply(b.q, 0, 1, 0)
    if wheels < 2 or body > 0 or up * b.ny < 0.9 or abs(b.wx) + abs(b.wz) > 1.4 then return false end
    Tumble.stop(car)
    car.thud = min(4, max(0, -fall))
    return true
end

-- A wreck that lies still stops the calculation until somebody touches it.
local function rests(b, car, contacts, dt)
    local slow = contacts > 1 and b.vx^2 + b.vy^2 + b.vz^2 < 0.08 and b.wx^2 + b.wy^2 + b.wz^2 < 0.08
    car.still = slow and (car.still or 0) + dt or 0
    if car.still < 0.4 then return false end
    car.vx, car.vz, car.rise, car.turn, car.wx, car.wz, car.speed = 0, 0, 0, 0, 0, 0, 0
    return true
end

-- One tick in the air, on the side or on the roof. Walls and other cars stop the body along the ground as usual.
function Tumble.step(fleet, car, input, dt)
    local world = fleet.world
    car.gear, car.boost, car.rpm = 0, 0, car.damage >= 1 and 0 or car.rpm * (1 - 2 * dt)
    if car.vx == 0 and car.vz == 0 and car.rise == 0 and car.wx == 0 and car.wz == 0 and (car.still or 0) >= 0.4 then return end
    local b, points = gather(world, car, fleet.foretold), shape(car.spec)
    local locked = input.brake or input.hand or input.gas ~= 0 and car.speed * input.gas < 0
    local wheels, body, fall = 0, 0, b.vy
    for _ = 1, slices do
        local before = b.vy
        local w, c = slice(b, world, car, points, dt / slices, locked)
        if w > wheels then fall = before end
        wheels, body = max(wheels, w), max(body, c)
    end
    car.vx, car.vz, car.rise, car.wx, car.turn, car.wz = b.vx, b.vz, b.vy, b.wx, b.wy, b.wz
    local pitch, yaw, roll = Rotation.angles(b.q)
    local x, y, z = Rotation.apply(b.q, 0, b.lever, -b.ahead)
    car.pitch, car.roll = pitch, roll
    local settled = landed(b, car, wheels, body, fall)
    Impact.move(fleet, car, b.x - x, b.z - z, yaw, not settled and b.y - y or nil)
    car.speed = -car.vx * sin(car.yaw) - car.vz * cos(car.yaw)
    if not settled then
        car.base = ground(world, car, car.x, car.z)
        rests(b, car, wheels + body, dt)
        car.low = Tumble.reach(car)
    end
end

-- Whether a car lies there and needs a hand. Only the side that calculates it knows how long it has been still.
function Tumble.stranded(car)
    return car.tumbling and not car.righting and car.speed == 0 and (car.still or 1) >= 0.4
end

-- Somebody pushes the car back on its wheels.
function Tumble.right(world, car, dt)
    local left = max(0, 1 - 2.6 * dt / max(0.02, abs(car.roll) + abs(car.pitch)))
    car.pitch, car.roll = car.pitch * left, car.roll * left
    car.low = Tumble.reach(car)
    car.y = ground(world, car, car.x, car.z) - car.low
    if left > 0 then return true end
    Tumble.stop(car)
    car.vx, car.thud = nil, 1.2
    return false
end

return Tumble
