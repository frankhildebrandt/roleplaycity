package.path = "./?.lua;./?/init.lua;" .. package.path

local World = require("engine.world")
local Collision = require("games.linden.vehicles.collision")
local Damage = require("games.linden.vehicles.damage")
local models = require("games.linden.vehicles.catalog")
local world = World.new({size = 32, extent = 1, generate = function() end})
local cell = world.grid:at(0, 0)
local fleet = {world = world}
local pi = math.pi

local function vehicle(speed, yaw, kind)
    return {x = 0, y = 0, z = 0, yaw = yaw or 0, speed = speed, spec = models[kind or 1]}
end

local function close(a, b)
    return math.abs(a-b) < 1e-8
end

local function contact(car, other)
    fleet.list = {car, other}
    local blocked, hit = Collision.blocked(fleet, car, car.x, 0, car.z, car.yaw)
    assert(blocked and hit and hit.other == other and close(hit.nx^2 + hit.nz^2, 1))
    return hit
end

-- Place a thin wall one centimetre inside the footprint, including at a glancing angle.
local function wall(car, angle)
    local c, s = math.cos(car.yaw+angle), math.sin(car.yaw+angle)
    local reach = car.spec.halfWidth*math.abs(math.sin(angle)) + car.spec.halfLength*math.abs(math.cos(angle))
    cell.solids = {{x = -s*reach, z = -c*reach, w = 12, d = 0.02, cos = c, sin = s}}
    local hit = contact(car)
    assert(close(hit.nx, -s) and close(hit.nz, -c))
    return hit
end

local function crash(speed, angle, mass, kind)
    local car = vehicle(speed, 0.63, kind)
    Damage.impact(car, wall(car, angle or 0), speed, mass)
    return car
end

assert(not crash(2.5).damage and not crash(-2, pi).damage)
assert(not crash(20, 1.5).damage and not crash(-10).damage, "Scrape or separating contact")
assert(not crash(5, pi/3).damage and crash(30, pi/3).damage == 1)

-- Heading must not change the result at either exact speed threshold.
for i = 0, 3600 do
    local yaw = i*pi/1800
    local slow, fast = vehicle(2.5, yaw), vehicle(15, yaw)
    assert(not Damage.impact(slow, wall(slow, 0), slow.speed))
    assert(Damage.impact(fast, wall(fast, 0), fast.speed) and fast.damage == 1)
end

local light, medium, wreck = crash(5), crash(10), crash(15)
assert(light.damage < medium.damage and medium.damage < 1)
assert(close(medium.damage, (10^2 - 2.5^2)/(15^2 - 2.5^2)))
assert(crash(10, 0, 2400).damage > crash(10, 0, 1100).damage)
assert(wreck.damage == 1 and wreck.speed == 0 and wreck.dents == 15)
assert(close(crash(20, pi/3).damage, medium.damage))
assert(crash(20, pi/3).dents == 256*medium.dents)
assert(crash(20, -pi/3).dents == 4096*medium.dents)
assert(crash(-10, pi).dents == 16*medium.dents)

-- A consumed event and holding the throttle against the wall cannot charge another accident.
local car = vehicle(10)
local hit = wall(car, 0)
assert(Damage.impact(car, hit, car.speed) and car.speed == 0)
assert(not Damage.impact(car, hit, 10))
for _ = 1, 120 do assert(not Damage.impact(car, wall(car, 0), 0.1)) end
assert(car.damage == medium.damage and car.dents == medium.dents)
car.speed = -10
assert(Damage.impact(car, wall(car, pi), car.speed))
assert(close(car.damage, 2*medium.damage) and car.dents % 16 == medium.dents and car.dents > 16)
car.speed = 15
assert(Damage.impact(car, wall(car, 0), car.speed) and car.damage == 1 and car.dents % 16 == 15)
Damage.repair(car)
assert(car.damage == 0 and car.dents == 0 and car.speed == 0)

-- No penalty for a pedestrian or a virtual map boundary.
cell.solids = {}
world.players = {{state = {}, x = 0, z = 0}}
local blocked, person = Collision.blocked(fleet, car, 0, 0, 0, 0)
assert(blocked and not person and not Damage.impact(car, person, 20))
world.players = nil
local edge, border = Collision.blocked(fleet, car, world.grid.edge, 0, 0, 0)
assert(edge and not border)
world.terrain = {blocked = function() return true end}
local water, shore = Collision.blocked(fleet, car, 0, 0, 0, 0)
assert(water and not shore)
world.terrain = nil

local function pair(speed, otherSpeed, yaw, mass, otherMass, kind)
    local a, b = vehicle(speed), vehicle(otherSpeed, yaw, kind)
    local depth = b.spec.halfLength*math.abs(math.cos(yaw)) + b.spec.halfWidth*math.abs(math.sin(yaw))
    b.z = -a.spec.halfLength-depth+0.01
    local first, second = Damage.impact(a, contact(a, b), speed, mass, otherMass)
    assert(first == (a.damage ~= nil) and second == (b.damage ~= nil))
    return a, b
end

local a, b = pair(14, 13, 0)
assert(not a.damage and not b.damage)
a, b = pair(12, 14, 0)
assert(not a.damage and not b.damage)
a, b = pair(14, 4, 0)
assert(close(a.damage, medium.damage / 4) and a.damage == b.damage and b.speed == 4)
assert(a.dents < 16 and b.dents == a.dents*16)
a, b = pair(15, 15, pi)
assert(a.damage == 1 and b.damage == 1 and a.speed == 0 and b.speed == 0)
assert(a.dents == 15 and b.dents == 15)
assert(not Damage.impact(b, contact(b, a), b.speed))
a, b = pair(12, 0, pi/2, 1350, 9800, 9)
assert(a.damage > b.damage and b.damage > 0 and a.dents < 16 and b.dents == 256)
local heavy, small = pair(12, 0, -pi/2, 9800, 1350)
assert(close(heavy.damage, b.damage) and close(small.damage, a.damage))
assert(small.dents >= 4096 and small.dents % 4096 == 0)
for kind = 12, 15 do
    local cycle = crash(models[kind].limit, 0, nil, kind)
    assert(cycle.speed == 0 and cycle.damage == 1 and cycle.dents == 15)
    a, b = pair(12, 0, 0, 1350, 140, kind)
    assert(a.damage > 0 and a.damage < 0.01 and b.damage == 1 and b.dents == 240)
end
print("PASS vehicle damage | normal energy, both bodies, parking, sides, repeated contact and repair")
require("tests.vehicle_damage_render")
