local World = require("engine.world")
local Look = require("games.linden.character.look")
local Fleet = require("games.linden.vehicles")
local Chassis = require("games.linden.vehicles.chassis")
local Collision = require("games.linden.vehicles.collision")
local world = World.new({size = 48, extent = 1, generate = function() end})
local fleet = Fleet.new(world)
local car, other = fleet.list[1], fleet.list[2]
fleet.list = {car}
car.x, car.z, car.yaw = 0, 0, 0
local cell = world.grid:at(0, 0)
local p = {id = 1, x = -1.5, z = 0, yaw = 0, state = {look = Look.encode(Look.neutral())}}
local forward = {x = 0, z = -1}

local function blocked(x, z, yaw)
    return Collision.blocked(fleet, car, x, 0, z, yaw or 0)
end

-- A wall can separate the driver from a car even inside the interaction radius.
local wall = {x = -1.12, z = 0, w = 0.02, d = 8, h = 2}
cell.solids = {wall}
assert(not fleet:use(p, {p}))
p.x = 1.5
assert(fleet:use(p, {p}) and fleet:use(p, {p}) and p.x > 0)
assert(fleet:use(p, {p}))
cell.solids = {wall, {x = 1.12, z = 0, w = 0.02, d = 8, h = 2},
                {x = 0, z = 2.19, w = 4, d = 0.05, h = 2}, {x = 0, z = -2.19, w = 4, d = 0.05, h = 2}}
assert(not fleet:use(p, {p}) and p.state.car == car.id, "Teleported out of a closed garage")
assert(fleet:leave(p) and not car.driver and not p.state.car)

-- A thin rotating door uses its live pose. A lintel and a paving slab leave room to drive.
local door = {x = 0, z = 0, w = 4, d = 0.01, y = 0, h = 2.05, volume = true, id = 17}
cell.solids = {door, {x = 0, z = 0, w = 8, d = 8, y = 1.7, h = 1, volume = true},
                {x = 0, z = 0, w = 8, d = 8, y = -1, h = 1.02, volume = true}}
assert(blocked(0, 0))
world.open[17] = true
assert(not blocked(0, 0))
local pose = setmetatable({x = 1.75, z = 0, cos = 0, sin = 1}, {__index = door})
world.poses = {[door] = pose}
assert(not blocked(0, 0) and blocked(0, 0, math.pi/2))
pose.x = 0.94
assert(blocked(0, 0))

-- A diagonal obstacle dents the car and turns it aside. Head-on at full tilt it is a wreck until somebody repairs it.
cell.solids = {{x = 0, z = -7, w = 14, d = 0.01, h = 1, cos = math.cos(0.43), sin = math.sin(0.43)}}
assert(fleet:use(p, {p}))
car.speed = 20
fleet:step(p, forward, 0.5)
assert(car.damage > 0 and car.damage < 1 and car.dents > 0 and car.turn ~= 0)
assert(car.speed < 15 and not Collision.blocked(fleet, car, car.x, car.y, car.z, car.yaw))
fleet:step(p, nil, 5)
require("games.linden.vehicles.damage").repair(car)
cell.solids = {{x = 0, z = -7, w = 14, d = 0.01, h = 1}}
car.x, car.z, car.yaw, car.vx, car.vz, car.turn = 0, 0, 0, 0, -32, 0
fleet:step(p, forward, 0.3)
fleet:step(p, nil, 2)
assert(car.speed == 0 and car.z < -1 and car.z > -5 and not blocked(car.x, car.z))
local z = car.z
fleet:step(p, {x = 0, z = 1}, 0.5)
assert(math.abs(car.z-z) < 0.01 and car.speed == 0 and car.damage == 1 and car.dents > 0 and car.rpm == 0)
require("games.linden.vehicles.damage").repair(car)
fleet:step(p, {x = 0, z = 1}, 0.5)
assert(car.z > z and car.speed < 0)
fleet:step(p, nil, 1)
car.x, car.z, car.yaw = 0, z, 0

-- A water boundary must stop the front bumper before the centre reaches it.
cell.solids = {}
world.terrain = {height = function() return 0 end, blocked = function(_, v) return v < -10 end}
car.speed = 0
fleet:step(p, forward, 3)
assert(car.speed == 0 and car.z < -7.8 and car.z-Chassis.halfLength >= -10)
assert(blocked(0, world.grid.edge - 1) and blocked(world.grid.edge, 0))

-- Other cars are oriented obstacles even while unoccupied. Pedestrians can pass the flanks. A parked car gives way to
-- a firm push and comes to rest again on its own.
world.terrain = nil
other.x, other.z, other.yaw = 0, -14, math.pi/2
fleet.list[2] = other
assert(fleet:blocked(1.95, -14, 0.32) and not fleet:blocked(0, -12.6, 0.32))
assert(blocked(0, -11.01) and not other.damage or other.damage == 0)
for _ = 1, 120 do
    fleet:step(p, forward, 1/60)
    fleet:settle(1/60)
end
assert(other.z < -14.05 and fleet.loose[other] and not blocked(car.x, car.z, car.yaw))
for _ = 1, 240 do
    fleet:step(p, nil, 1/60)
    fleet:settle(1/60)
end
assert(car.speed == 0 and other.speed == 0 and not next(fleet.loose))

-- A driver cannot claim a second seat. E at the occupied door offers a ride, and never claims the neighbour.
other.x, other.z, other.yaw = car.x + 3.4, car.z, 0
local visitor = {id = 2, state = {look = p.state.look}, x = car.x + 1.45, z = car.z}
assert(fleet:use(visitor, {p, visitor}) and visitor.state.car == car.id and visitor.state.seat == 2 and not other.driver)
assert(fleet:leave(visitor) and car.driver == p.id)
for seat = 2, 4 do car.riders[seat] = {id = 10 + seat, state = {look = p.state.look}} end
visitor.x, visitor.z = car.x + 1.45, car.z
assert(not fleet:use(visitor, {p, visitor}) and not other.driver, "The full car is the closest one")
for seat = 2, 4 do car.riders[seat] = nil end
visitor.x, visitor.id = car.x + 1.95, p.id
assert(not fleet:use(visitor, {p, visitor}) and not other.driver)
visitor.id = 2
assert(fleet:use(visitor, {p, visitor}) and other.driver == visitor.id)

-- A body reaching the door can block an exit even if its centre is farther away.
world.occupants = {}
function world.occupants:occupied(actor, x, z, y, radius)
    assert(actor == visitor and radius == 0.32 and y == 0)
    return x < other.x
end
assert(fleet:use(visitor, {p, visitor}) and visitor.x > other.x)
