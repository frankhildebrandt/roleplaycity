local Dynamics = require("games.linden.vehicles.dynamics")
local Feel = require("games.linden.vehicles.dynamics.feel")
local Setup = require("games.linden.vehicles.dynamics.setup")
local Tumble = require("games.linden.vehicles.dynamics.tumble")
local Chassis = require("games.linden.vehicles.chassis")
local abs, atan, cos, max, min, sin = math.abs, math.atan, math.cos, math.max, math.min, math.sin
local gravity, travel = 9.81, 0.1      -- metres the wheels follow the road before they hang free
local Upset = {}

-- The rise of the road between two spots of the car.
local function tilt(world, car, x, z)
    local a = Tumble.ground(world, car, Chassis.point(car, x, z))
    local b = Tumble.ground(world, car, Chassis.point(car, -x, -z))
    return atan((a - b) / (2 * math.sqrt(x*x + z*z)))
end

-- Without a pitch the car leaves the road as it lies on it.
local function launch(world, car, rise, pitching, rolling, pitch)
    pitch = pitch or tilt(world, car, 0, -car.spec.axle)
    local roll = tilt(world, car, car.spec.track, 0)
    local c, s = cos(car.yaw), sin(car.yaw)
    Tumble.start(car, pitch, roll, rise, pitching * c + rolling * s, rolling * c - pitching * s)
end

-- The body keeps its upward motion where the road falls away. It leaves the road once the wheels hang free, and the nose
-- follows the arc of the flight.
local function crest(world, car, dt)
    local climb = car.climb or 0
    local fall = (car.rise or climb) - gravity * dt
    car.hover = max(0, (car.hover or 0) + (fall - climb) * dt)
    if car.hover == 0 then
        car.rise = (car.rise or climb) + (climb - (car.rise or climb)) * min(1, dt / 0.06)
        return false
    end
    car.rise = fall
    if car.hover < travel then return false end
    local hover = car.hover
    local pace = max(12, abs(car.speed))
    launch(world, car, fall, (car.speed < 0 and 0.9 or -0.9) * gravity / pace, 0, atan(fall / pace) * (car.speed < 0 and -1 or 1))
    car.base, car.y = car.y, car.y + hover
    return true
end

-- A car that slides sideways against a kerb turns over it. Slow ones only rock.
local function kerb(world, car, setup, dt)
    local _, aside = Dynamics.velocity(car)
    if abs(aside) < 5 then return false end
    local x, z = Chassis.point(car, (aside > 0 and 1 or -1) * car.spec.track, 0)
    local step = Tumble.ground(world, car, x, z) - Tumble.ground(world, car, x - car.vx * dt, z - car.vz * dt)
    if step < 0.06 or step > 0.5 then return false end
    local lost = 0.35 * aside
    local c, s = cos(car.yaw), sin(car.yaw)
    car.vx, car.vz = car.vx - lost * c, car.vz + lost * s
    launch(world, car, 0.12 * abs(lost), 0, -lost * setup.lever * 3 / (car.spec.halfWidth^2 + car.spec.height^2 / 4))
    return true
end

-- Tyres that dig in hold more than the car can stand.
local function dig(world, car, setup)
    local _, aside = Dynamics.velocity(car)
    if abs(car.pull) * setup.lever < gravity * setup.track or abs(aside) < 3 then return false end
    launch(world, car, 0, 0, car.pull > 0 and 0.5 or -0.5)
    return true
end

-- Call after each tick on the road. Returns whether the car has left it.
function Upset.watch(world, car, dt)
    if not car.vx then return false end
    local setup = Setup.read(car)
    return crest(world, car, dt) or kerb(world, car, setup, dt) or dig(world, car, setup)
end

-- A car without a driver rolls until it lies still or somebody has put it back on its wheels.
function Upset.roll(fleet, car, dt)
    if car.righting then return Tumble.right(fleet.world, car, dt) end
    Tumble.step(fleet, car, {gas = 0, right = 0, hand = true}, dt)
    return not Tumble.stranded(car)
end

-- A blow meets the car below its centre of mass. It lifts and turns the body, hard ones throw it into the air. Nose
-- and tail fold up and take half of the turn away.
function Upset.blow(world, car, jx, jz)
    if car.spec.cycle then return end
    local setup, spec = Setup.read(car), car.spec
    local depth, tall = Feel.undercut * setup.lever, spec.height^2 / 4
    local c, s = cos(car.yaw), sin(car.yaw)
    local right, back = (jx*c - jz*s) / setup.mass, (jx*s + jz*c) / setup.mass
    local pitching = -0.5 * depth * back * 3 / (spec.halfLength^2 + tall)
    local rolling = depth * right * 3 / (spec.halfWidth^2 + tall)
    local rise = min(3.2, Feel.toss * math.sqrt(right*right + back*back))
    if car.tumbling then
        car.wx, car.wz = car.wx + pitching*c + rolling*s, car.wz + rolling*c - pitching*s
        car.rise, car.still = car.rise + rise, 0
    elseif abs(pitching) > 0.7 or abs(rolling) > 1.5 then
        launch(world, car, rise, pitching, rolling)
    end
end

return Upset
