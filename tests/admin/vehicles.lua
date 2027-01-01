local Fixture = require("tests.admin.fixture")
local Game = require("games.linden")
local World = require("engine.world")
local Posture = require("games.linden.posture")
local Parking = require("games.linden.vehicles.parking")
local Collision = require("games.linden.vehicles.collision")
local Catalog = require("games.linden.vehicles.catalog")
local Packet = require("games.linden.replication.packet")
local f, p = Fixture()
local sim, world = f.sim, f.sim.world
local fleet = world.vehicles
local sender = Game.replication.sender(world)
local count = #sender.records
assert(count == #Parking + #world.dynamic.list)
assert(not fleet.reserve and #fleet.list == #Parking)

local function observer()
    local copy = World.new(Game.layout)
    Game.prepare(copy)
    return Game.replication.receiver(copy)
end

local receivers = {observer()}
local packets, users = {}, {p}
local function sync()
    sim.tick = sim.tick + 3
    sender:step(sim.tick, users, function(id, data, reliable)
        assert(#data <= 1024 and receivers[id]:receive(data))
        if id == 1 then packets[#packets+1] = {data = data, reliable = reliable} end
    end)
    for _, receiver in ipairs(receivers) do receiver:update(0.5) end
end

-- Every model is reachable. A replacement has a real network identity, never an off-map placeholder.
sync()
assert(#packets == 0)
local old
for kind, spec in ipairs(Catalog) do
    f:admin(p, "vehicle " .. kind, "parked")
    local car = p.admin.car
    assert(car.id > #Parking and car.id <= Posture.maxCar and car.spec == spec and fleet:nearest(p) == car)
    assert(not Collision.blocked(fleet, car, car.x, car.y, car.z, car.yaw))
    assert(not fleet:blocked(p.x, p.z, Game.radius))
    sync()
    local copy = receivers[1].world.vehicles.list[car.id]
    assert(car.energy == 1 and car.damage == 0 and car.gear == 0 and car.rpm == 0)
    assert(copy.energy == 1 and copy.damage == 0 and copy.dents == 0)
    assert(copy.spec == car.spec and math.abs(copy.x-car.x) < 0.001 and math.abs(copy.z-car.z) < 0.001)
    assert(#sender.records == count + 1 and packets[#packets].reliable)
    if old then
        assert(not fleet.list[old.id] and not receivers[1].world.vehicles.list[old.id])
    end
    old = car
end
for id, spot in ipairs(Parking) do
    assert(fleet.list[id].x == spot.x and fleet.list[id].z == spot.z)
end

-- Reuse the normal seat, driving and tuning paths. Another participant cannot take the car.
local guest = f:join(2, "West")
guest.x, guest.z = p.x, p.z
assert(not fleet:nearest(guest))
guest.x, guest.z = 8, 10
old.energy, old.damage, old.dents = 0.63, 0.24, 0x3210
users[2], receivers[2] = guest, observer()
sync()
assert(receivers[2].cars[old.id].spec == old.spec)
for _, receiver in ipairs(receivers) do
    local copy = receiver.cars[old.id]
    assert(copy.energy == old.energy and copy.damage == old.damage and copy.dents == old.dents)
end
assert(fleet:use(p, sim.players))
f:admin(p, "vehicle 5", "busy")
f:admin(p, "flight noclip", "busy")
sync()
assert(receivers[2].cars[old.id].driver == p.id)
for _ = 1, 24 do fleet:step(p, {x=0, z=-1}, 1/60) end
assert(old.speed > 0)
sync()
local late = packets[#packets].data
for _, receiver in ipairs(receivers) do
    local copy = receiver.cars[old.id]
    assert(copy.speed > 0 and copy.gear == old.gear and math.abs(copy.rpm - old.rpm) <= 2.5)
end

f:roles(p, {})
sync()
assert(not p.state.car and not p.standing and not p.admin and not fleet.list[old.id])
assert(not receivers[1].cars[old.id] and not receivers[2].cars[old.id] and #sender.records == count)
assert(not receivers[1]:receive(late))
assert(not receivers[1]:receive(Packet.batch(sim.tick+3, {Packet.remove(1)})[1]))
assert(receivers[1].cars[1] and not receivers[1].cars[old.id])

-- A failed search must leave the previous parked vehicle intact.
f:roles(p, {leadership = true})
p.x, p.z = -0.5, 6.35
f:admin(p, "vehicle 2", "parked")
sync()
local id = p.admin.car.id
p.x, p.z = 0, -4
f:admin(p, "vehicle 9", "space")
assert(p.admin.car.id == id and fleet.list[id])
Game.replication.receiver(receivers[1].world)
assert(not receivers[1].world.vehicles.list[id])
sim:leave(p.id)
assert(not fleet.list[id])

-- Fill just one category. A freed ID must be reusable without affecting another owner's car.
local keepers = {}
for index, name in ipairs({"Beta", "Gamma", "Delta"}) do
    local owner = f:join(index+2, name)
    owner.x, owner.z, owner.yaw = index*18-90, 12, 0
    f:roles(owner, {leadership=true})
    keepers[index] = owner
end
local first, second, waiting = unpack(keepers)
local Extra = require("games.linden.admin.fleet")
local stored = {}
for id = #Parking + 10 + 2*#Catalog, Posture.maxCar, #Catalog do
    stored[#stored+1] = Extra.add(fleet, id, {x = 0, y = 0, z = 5000+id, yaw = 0})
end
f:admin(first, "vehicle 10", "parked")
f:admin(second, "vehicle 10", "parked")
local one, two = first.admin.car, second.admin.car
assert(one.id ~= two.id and fleet:nearest(first) == one and fleet:nearest(second) == two)
f:admin(waiting, "vehicle 10", "unavailable")
for _, car in ipairs(stored) do Extra.remove(fleet, car) end
f:roles(first, {})
assert(not fleet.list[one.id] and fleet.list[two.id] == two)
f:admin(waiting, "vehicle 10", "parked")
assert(waiting.admin.car.id == one.id and waiting.admin.car ~= one and fleet.list[two.id] == two)
f:admin(second, "vehicle 10", "parked")
assert(second.admin.car ~= two and second.admin.car.id == two.id)

-- A closer public driver's door takes precedence. Keep the existing grant until E is unambiguous.
local public, current = fleet.list[1], waiting.admin.car
waiting.x, waiting.z = require("games.linden.vehicles.chassis").point(public,
    public.spec.halfWidth+0.4, public.spec.seatZ)
assert(fleet:nearest(waiting) == public)
f:admin(waiting, "vehicle 5", "space")
assert(waiting.admin.car == current)
