package.path = "./?.lua;./?/init.lua;" .. package.path

local Game = require("games.linden")
local World = require("engine.world")
local Fleet = require("games.linden.vehicles")
local Chassis = require("games.linden.vehicles.chassis")
local Levels = require("games.linden.levels")
local Route = require("games.linden.klint.expressway.route")
local world = World.new(Game.layout)
Game.updateDoors(world, {}, 0, Game.radius)
local fleet = Fleet.new(world)
local forward = {x = 0, z = -1}

local function close(a, b)
    return math.abs(a-b) < 0.00001
end

local function approach(car, id)
    local p = Game.spawn(id or 1, "Gast")
    p.x, p.z = Chassis.point(car, -1.48, 0)
    return p
end

require("tests.vehicle_parking")(world)
world.vehicles = fleet
for id = 1, Game.capacity do
    local p = Game.spawn(id, "Gast")
    assert(not fleet:blocked(p.x, p.z, Game.radius), "Car occupies spawn " .. id)
end
local car, a = fleet.list[1], Game.spawn(1, "Alex")
assert(not fleet:use(a, {a}))
local door = approach(car)
assert((a.x-door.x)^2 + (a.z-door.z)^2 < 15^2)
world:move(a, door.x-a.x, door.z-a.z, Game.radius)
assert(close(a.x, door.x) and close(a.z, door.z), "No direct walk from spawn")
local b = approach(car, 2)
local players = {a, b}
for _, key in ipairs({"floor", "sitting", "bed", "ragdoll", "carry", "activity"}) do
    local before = a.state[key]
    a.state[key] = 1
    assert(not fleet:use(a, players))
    a.state[key] = before
end
assert(fleet:use(a, players))
car.speed = 1
assert(not fleet:use(a, players), "Exit allowed at threshold")
car.speed = -1
assert(not fleet:use(a, players), "Exit allowed in reverse at threshold")
car.speed = 0
b.state.car = car.id
assert(not fleet:step(b, forward, 1) and not fleet:leave(b) and not fleet:use(b, players))
b.state.car = nil
assert(car.driver == a.id and car.speed == 0)
car.speed = -0.99
assert(fleet:use(a, players) and (a.x-b.x)^2 + (a.z-b.z)^2 >= (2*Game.radius)^2)
assert(car.speed == 0)

-- Match the simulation's normalized controls, wheel rotation and gear change.
assert(fleet:use(b, players))
local x, z = car.x, car.z
fleet:step(b, forward, 1)
-- The driven wheels may spin a little at the launch, never turn less than the road.
local launch, way = car.speed, car.x-x
assert(launch > 3 and launch < 7 and way > 0.4*launch and way < 0.6*launch and close(car.z, z))
assert(Chassis.angle(-way / Chassis.radius - car.wheel) >= -1e-6)
assert(car.gear == 1 and car.rpm > 1000 and car.energy < 1)
local sx, sz = Chassis.point(car, Chassis.seatX, Chassis.seatZ)
assert(close(b.x, sx) and close(b.z, sz) and close(b.yaw, car.yaw) and b.speed == 0)
fleet:step(b, {x = 0, z = 0}, 0.25)
assert(car.speed > 0 and car.speed < launch)
local reverse = {x = 0, z = 1}
fleet:step(b, reverse, 0.2)
assert(car.speed > 0 and car.speed < 0.7*launch)
local braked = car.x
fleet:step(b, reverse, 2)
assert(car.x < braked and car.speed < 0)
local yaw = car.yaw
fleet:step(b, {forward = -1, right = 1}, 0.15)
assert(car.yaw > yaw and car.steer > 0)
fleet:step(b, nil, 2)
assert(car.speed == 0 and car.steer == 0)
fleet:step(b, forward, 0.5)
assert(car.speed > 0)
fleet:step(b, nil, 1.5)
assert(car.speed == 0, "Expired input must brake")
assert(fleet:leave(b) and not fleet:leave(b))

-- Two drivers can park directly above one another and still select their own door.
local street, deck = fleet.list[25], fleet.list[26]
local function parkOn(car, y)
    car.x, car.y, car.z, car.yaw = 340, y, 12170.3, -math.pi/2
end
local asphalt = require("games.linden.klint.sidewalk").road
parkOn(street, asphalt)
parkOn(deck, 9)
local below, above = approach(street), approach(deck, 2)
local pair = {below, above}
above.state.floor = 3
assert(Game.action(world, above, pair, "ride") and above.state.car == deck.id)
assert(Game.action(world, below, pair, "ride") and below.state.car == street.id)
for _ = 1, 240 do
    for _, driver in ipairs(pair) do assert(fleet:step(driver, forward, 1/60)) end
end
assert(street.speed > 14 and deck.speed > 14 and street.y == asphalt and deck.y == 9)
assert(street.y == world:height(street.x, street.z))
assert(below.state.floor == 0 and above.state.floor == 3)

-- A reconnect uses the last safe door position on the driver's own carriageway.
local function cloverleaf()
    local cars = Fleet.new(world)
    world.vehicles = cars
    local lower, upper = cars.list[25], cars.list[26]
    lower.x, lower.y, lower.z, lower.yaw = 29.4, 2, 12171, 0
    upper.x, upper.y, upper.z, upper.yaw = 29.4, 9, 12171, -math.pi/2
    local drivers = {approach(lower), approach(upper, 2)}
    for i, car in ipairs({lower, upper}) do
        local p = drivers[i]
        local level = i == 1 and Route.lower or Route.level
        p.state.floor = level
        local view = Levels.view(world, level)
        assert(view:height(p.x, p.z) == car.y and not view:blocked(p.x, p.z, Game.radius))
        assert(Game.action(world, p, drivers, "ride") and p.state.car == car.id)
        assert(p.state.floor == level)
        local restored = Game.spawn(p.id, "Gast")
        assert(Game.profile.restore(world, restored, {}, Game.profile.encode(p), Game.radius))
        assert(restored.state.floor == level and cars:nearest(restored) == nil)
        assert(close(restored.x, p.standing.x) and close(restored.z, p.standing.z))
        assert(Game.action(world, p, drivers, "ride") and cars:nearest(p) == car)
        assert(Game.action(world, p, drivers, "ride"))
    end
    for _ = 1, 150 do
        for _, p in ipairs(drivers) do assert(cars:step(p, forward, 1/60)) end
        assert(lower.speed > 0 and upper.speed > 0 and lower.y == 2 and upper.y == 9)
    end
end
cloverleaf()

require("tests.vehicle_collision")
require("tests.vehicle_render")
require("tests.vehicle_plates")
print("PASS vehicles | 44 bays, spawn, seats, gears, steering, collision and mesh reuse")
