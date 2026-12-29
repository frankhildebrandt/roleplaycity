local Chassis = require("games.linden.vehicles.chassis")
local Fleet = require("games.linden.vehicles")
local Game = require("games.linden")
local Windows = require("games.linden.vehicles.windows")
local World = require("engine.world")
local symbols = require("games.linden.symbols")

local function island()
    local world = World.new(Game.layout)
    world.vehicles, world.dynamic = Fleet.new(world), {list = {}, hidden = {}, visit = function() end}
    return world
end

local world, client = island(), island()
local fleet = world.vehicles
local car = fleet.list[15]
local driver, passenger = Game.spawn(1, "Nora"), Game.spawn(2, "Emil")
local function board(p, target, door)
    local spec = target.spec
    p.x, p.z = Chassis.point(target, spec.doors[door].side*(spec.halfWidth+0.445), spec.doors[door].z)
    assert(fleet:use(p) and p.state.car == target.id)
end

-- Six independent switches on the van. Windowless seats and bystanders have no override.
board(driver, car, 1)
board(passenger, car, 2)
for i = 2, 6 do
    if i > 2 then assert(fleet:change(passenger, i)) end
    assert(Game.action(world, passenger, {}, "window") and car.windows == 2^i-2)
end
assert(fleet:change(passenger, 7) and not fleet:window(passenger))
assert(fleet:window(driver) and car.windows == 63)
assert(not Game.action(world, driver, {}, "window:2"))
assert(fleet:leave(passenger) and not fleet:window(passenger) and car.windows == 63)
board(passenger, fleet.list[17], 1)
assert(not fleet:window(passenger) and not fleet:change(passenger))
assert(fleet:leave(passenger))
board(passenger, fleet.list[11], 2)
assert(not fleet:window(passenger) and fleet:leave(passenger))
assert(fleet:leave(driver))
fleet:updateWindows(0.52)
assert(not car.panes and not next(fleet.panes))

local sender, receiver = Game.replication.sender(world), Game.replication.receiver(client)
local remote = client.vehicles.list[car.id]
local observers, messages = {{x = 0, z = 0}}, {}
local function send(id, data, reliable)
    assert(reliable and data:sub(1,5) == "obj G" and #data < 256)
    messages[id] = data
end

-- A late observer receives the parked van with its windows already lowered.
sender:step(0, observers, send)
assert(receiver:receive(messages[1]) and remote.windows == 63 and not remote.panes)
assert(Windows.drop(remote, 3) == 1)
sender:step(3, observers, error)

-- Toggle without any motion packet. Do not rebuild paint meshes for a window event.
local fit = remote.fit
board(passenger, car, 2)
assert(fleet:window(passenger) and fleet:leave(passenger))
sender:step(6, observers, send)
local closing = messages[1]
assert(receiver:receive(closing) and remote.windows == 61 and remote.fit == fit)
fleet:updateWindows(0.26)
receiver:update(0.26)
assert(Windows.drop(remote, 1) == 1 and Windows.drop(remote, 2) == 0.5 and Windows.drop(car, 2) == 0.5)
board(passenger, car, 2)
assert(fleet:window(passenger) and fleet:leave(passenger))
observers[2] = {x = 5000, z = 0}
sender:step(9, observers, send)
assert(receiver:receive(messages[1]) and not receiver:receive(closing))
assert(Windows.drop(remote, 2) == 0.5)
fleet:updateWindows(0.3)
receiver:update(0.3)
assert(not remote.panes and not car.panes and remote.windows == 63)
local late = island()
assert(Game.replication.receiver(late):receive(messages[2]) and late.vehicles.list[15].windows == 63)
assert(not late.vehicles.list[15].panes)

-- Even a valid first row cannot commit ahead of a duplicate, a missing or an impossible mask.
local valid = symbols[car.id].."00000000"
for _, bad in ipairs({valid, valid:sub(1,-2), symbols[17].."00000001", symbols[1].."0000000G",
                      symbols[12].."00000004", symbols[11].."00000002", symbols[21].."0000000_"}) do
    assert(not receiver:receive("obj G12 "..valid..bad) and remote.windows == 63)
end
assert(receiver:receive("obj G12 "..valid) and remote.windows == 0 and remote.panes)
Game.replication.receiver(client)
assert(remote.windows == 0 and not remote.panes and not remote.open)
print("PASS windows | six switches, late joining, parked changes, reversal, validation and reconnect")
