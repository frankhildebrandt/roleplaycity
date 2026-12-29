package.path = "./?.lua;./?/init.lua;" .. package.path

local Game = require("games.linden")
local World = require("engine.world")
local Fleet = require("games.linden.vehicles")
local Chassis = require("games.linden.vehicles.chassis")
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
assert(fleet:use(a, players) and not fleet:use(b, players))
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
-- Still air opposes the moving car, reducing launch speed by about 2 mm/s.
assert(car.speed > 4.19 and car.speed < 4.2 and math.abs(car.x-x-2.1) < 0.001 and close(car.z, z))
assert(close(car.wheel, Chassis.angle(-(car.x-x) / Chassis.radius)))
assert(car.gear == 1 and car.rpm > 1700 and car.rpm < 1900 and car.energy < 1)
local sx, sz = Chassis.point(car, Chassis.seatX, Chassis.seatZ)
assert(close(b.x, sx) and close(b.z, sz) and close(b.yaw, car.yaw) and b.speed == 0)
fleet:step(b, {x = 0, z = 0}, 0.25)
assert(car.speed > 0 and car.speed < 4.2)
local reverse = {x = 0, z = 1}
fleet:step(b, reverse, 0.5)
assert(car.speed == 0)
local stopped = car.x
fleet:step(b, reverse, 0.6)
assert(car.x < stopped and car.speed < 0)
local yaw = car.yaw
fleet:step(b, {forward = -1, right = 1}, 0.15)
assert(car.yaw > yaw and car.steer > 0)
fleet:step(b, {x = 0, z = -1, run = true}, 0.4)
assert(car.speed == 0 and car.steer == 0)
fleet:step(b, forward, 0.5)
assert(car.speed > 0)
fleet:step(b, nil, 1)
assert(car.speed == 0, "Expired input must brake")
assert(fleet:leave(b) and not fleet:leave(b))

require("tests.vehicle_collision")
require("tests.vehicle_render")
print("PASS vehicles | 24 bays, spawn, seats, gears, steering, collision and mesh reuse")
