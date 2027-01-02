local Brittle = require("games.linden.brittle")
local Chassis = require("games.linden.vehicles.chassis")
local Collision = require("games.linden.vehicles.collision")
local Damage = require("games.linden.vehicles.damage")
local Dynamics = require("games.linden.vehicles.dynamics")
local Feel = require("games.linden.vehicles.dynamics.feel")
local Gravity = require("games.linden.gravity")
local Hinges = require("games.linden.vehicles.doors.hinges")
local Power = require("games.linden.vehicles.power")
local Route = require("games.linden.klint.expressway.route")
local Zones = require("games.linden.vehicles.damage.zones")
local abs, cos, max, min, sin, sqrt = math.abs, math.cos, math.max, math.min, math.sin, math.sqrt
local Impact = {}

-- Loaded on the first blow, since a car that turns over moves by the rules in this file.
local function Upset()
    return require("games.linden.vehicles.dynamics.upset")
end

-- The stretch of a box that faces a direction, measured along the tangent. One corner is a point, a flat side is long.
local function face(x, z, c, s, w, d, nx, nz)
    local a, b = w * (nx*c - nz*s), d * (nx*s + nz*c)
    local reach, tx, tz = abs(a) + abs(b), -nz, nx
    local low, high = math.huge, -math.huge
    for i = -1, 1, 2 do
        for j = -1, 1, 2 do
            if i*a + j*b > reach - 0.08 then
                local t = (x + i*w*c + j*d*s)*tx + (z - i*w*s + j*d*c)*tz
                low, high = min(low, t), max(high, t)
            end
        end
    end
    return low, high, x*nx + z*nz + reach
end

-- The middle of the stretch on which both boxes touch.
local function point(car, hit)
    local spec, nx, nz = car.spec, hit.nx, hit.nz
    local low, high, reach = face(car.x, car.z, cos(car.yaw), sin(car.yaw), spec.halfWidth, spec.halfLength, nx, nz)
    local other, box = hit.other, hit.box
    local from, to = low, high
    if other then
        from, to = face(other.x, other.z, cos(other.yaw), sin(other.yaw), other.spec.halfWidth, other.spec.halfLength, -nx, -nz)
        from, to = -to, -from
    elseif box then
        from, to = face(box.x, box.z, box.cos or 1, box.sin or 0, box.w/2, box.d/2, -nx, -nz)
        from, to = -to, -from
    end
    local t = (max(low, from) + min(high, to)) / 2
    return nx*reach - nz*t, nz*reach + nx*t
end

-- How a push at one place moves a body. The arms turn a push into spin, seen from above with yaw growing to the left.
local function body(car, px, pz)
    local mass = car.setup and car.setup.mass or Power.mass(car)
    local spec = car.spec
    local inertia = mass * (spec.halfLength^2 + spec.halfWidth^2) / 3
    local vx, vz = Collision.motion(car)
    return {vx = vx, vz = vz, turn = car.turn or 0, car = car, mass = mass, inertia = inertia, ax = px - car.x, az = pz - car.z}
end

local function give(a, nx, nz)
    local arm = nx * a.az - nz * a.ax
    return 1 / a.mass + arm * arm / a.inertia
end

local function push(a, jx, jz)
    local car = a.car
    car.vx, car.vz = car.vx + jx / a.mass, car.vz + jz / a.mass
    car.turn = car.turn + (jx * a.az - jz * a.ax) / a.inertia
end

local function relative(a, b)
    local x, z = a.vx + a.turn * a.az, a.vz - a.turn * a.ax
    if b then x, z = x - b.vx - b.turn * b.az, z - b.vz + b.turn * b.ax end
    return x, z
end

local function spring(car)
    car.speed = Dynamics.velocity(car)
end

-- A cycle or a parked car only knows its speed along its heading until something hits it.
function Impact.loosen(car)
    if car.vx then return end
    car.vx, car.vz = Collision.motion(car)
    car.turn, car.push, car.pull, car.spin = 0, 0, 0, 0
end

-- Bend the door that the blow meets. The normal points out of the car.
local function dent(car, px, pz, nx, nz)
    Hinges.strike(car, Zones.facing(car, nx, nz), (px - car.x) * sin(car.yaw) + (pz - car.z) * cos(car.yaw))
end

-- Exchange momentum where the bodies touch, first along the normal, then along the scraped side. The driver's own
-- forecast changes only the car it steers.
local function bump(fleet, car, hit)
    local nx, nz, other = hit.nx, hit.nz, hit.other
    local px, pz = point(car, hit)
    local a, b = body(car, px, pz), other and body(other, px, pz)
    local vx, vz = relative(a, b)
    local closing = vx*nx + vz*nz
    if closing <= 0 then return end
    local mobility = give(a, nx, nz) + (b and give(b, nx, nz) or 0)
    if not fleet.foretold then
        local own, theirs = Damage.impact(car, hit, closing, 1 / mobility, a.mass, b and b.mass)
        if own then dent(car, px, pz, nx, nz) end
        if theirs then dent(other, px, pz, -nx, -nz) end
    end
    local normal = (1 + Feel.bounce) * closing / mobility
    local tx, tz = -nz, nx
    local slip = vx*tx + vz*tz
    local along = slip / (give(a, tx, tz) + (b and give(b, tx, tz) or 0))
    along = max(-Feel.scrape * normal, min(Feel.scrape * normal, along))
    local jx, jz = nx*normal + tx*along, nz*normal + tz*along
    push(a, -jx, -jz)
    Upset().blow(fleet.world, car, -jx, -jz)
    spring(car)
    if b and not fleet.foretold then
        Impact.loosen(other)
        push(b, jx, jz)
        Upset().blow(fleet.world, other, jx, jz)
        spring(other)
        if not other.driver then fleet.loose[other] = true end
    end
end

-- Knock somebody over. They weigh a fraction of the car and slow it a little.
local function strike(fleet, car, hit)
    local closing = car.vx * hit.nx + car.vz * hit.nz
    if closing <= 0 then return end
    local mass = car.setup and car.setup.mass or Power.mass(car)
    local down = Gravity.strike(fleet.world, hit.person, hit.nx * closing, hit.nz * closing, car)
    local loss = down and closing * 80 / (80 + mass) or closing
    car.vx, car.vz = car.vx - loss * hit.nx, car.vz - loss * hit.nz
    if down then hit.gap = 0 end
    spring(car)
end

-- What still stands in the way after the small street furniture has given way.
local function obstacle(fleet, car, x, y, z, yaw)
    while true do
        local blocked, hit = Collision.blocked(fleet, car, x, y, z, yaw)
        if not (hit and hit.box and hit.box.brittle) then return blocked, hit end
        Brittle.strike(fleet, car, hit)
        spring(car)
    end
end

-- Water and the edge of the map end the drive at once. Everything else gives way or turns the car aside.
local function settle(fleet, car, x, z, yaw, height)
    car.yaw = yaw
    for _ = 1, 5 do
        local y = height or Route.surface(fleet.world, car, x, z)
        local blocked, hit = obstacle(fleet, car, x, y, z, yaw)
        if not blocked then
            car.x, car.y, car.z = x, y, z
            return true
        end
        if not hit then return false end
        local fromX, fromZ = car.x, car.z
        if hit.person then
            strike(fleet, car, hit)
        else
            car.x, car.z = x, z
            bump(fleet, car, hit)
            car.x, car.z = fromX, fromZ
        end
        x, z = x - hit.nx * (hit.gap + 0.004), z - hit.nz * (hit.gap + 0.004)
    end
    return false
end

-- A car without a driver has its handbrake on. It slides until the tyres have used up the push.
function Impact.coast(fleet, car, dt)
    if car.tumbling then return Upset().roll(fleet, car, dt) end
    local speed = sqrt(car.vx^2 + car.vz^2)
    local left = max(0, speed - 5.5 * dt)
    if left == 0 then
        Dynamics.stop(car)
        car.vx = nil
        return false
    end
    car.vx, car.vz = car.vx * left / speed, car.vz * left / speed
    car.turn = car.turn * max(0, 1 - 3.5 * dt)
    spring(car)
    Impact.move(fleet, car, car.x + car.vx * dt, car.z + car.vz * dt, Chassis.angle(car.yaw + car.turn * dt))
    return true
end

-- Move a car to a new place or as close to it as the surroundings allow. In the air it brings its own height.
function Impact.move(fleet, car, x, z, yaw, height)
    local before = car.yaw
    if settle(fleet, car, x, z, yaw, height) then return end
    car.yaw, car.y = before, height or car.y
    Dynamics.stop(car)
end

return Impact
