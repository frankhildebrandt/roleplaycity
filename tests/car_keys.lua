local Game = require("games.linden")
local Simulation = require("engine.simulation")
local World = require("engine.world")
local Chassis = require("games.linden.vehicles.chassis")
local sim = Simulation.new(Game)
local world, fleet = sim.world, sim.world.vehicles
local owner, guest = sim:join(1, "Nora"), sim:join(2, "Emil")

local function beside(player, car)
    player.x, player.z = Chassis.point(car, -car.spec.halfWidth - 0.47, car.spec.seatZ)
end

local function act(player, action) return Game.action(world, player, sim.players, action) end

-- What a client within sight reads about the car.
local copy = World.new(Game.layout)
Game.prepare(copy)
local sender, receiver, tick = Game.replication.sender(world), Game.replication.receiver(copy), 0
local function seen(player, car)
    local packet
    tick = tick + 3
    sender:step(tick, {player}, function(_, data) packet = data end)
    assert(packet and receiver:receive(packet))
    receiver:update(1)
    return copy.vehicles.list[car.id]
end

local public = {}
for _, car in ipairs(fleet.list) do
    if not car.job and not car.keeper and car.spec.halfWidth < 1.2 and not car.spec.cycle and not car.spec.cab then
        beside(owner, car)
        if fleet:nearest(owner) == car and not world:blocked(owner.x, owner.z, Game.radius) then public[#public+1] = car end
    end
    if #public == 2 then break end
end
local car, second = public[1], public[2]
assert(second, "Two public cars needed")

-- Only the driver turns the key. A switched-off engine neither drives nor lights the road.
beside(owner, car)
assert(not act(owner, "ignition") and not act(owner, "latch"), "No key before the first drive")
assert(act(owner, "ride") and car.driver == owner.id and not car.off)
assert(act(owner, "ignition") and car.off and seen(owner, car).off)
local x, z = car.x, car.z
for _ = 1, 120 do
    sim:input(owner, {x = 0, z = -1})
    sim:step()
end
assert((car.x - x)^2 + (car.z - z)^2 < 0.01, "Drove without an engine")
assert(act(owner, "ignition") and not car.off and not seen(owner, car).off)

-- A locked car lets its driver out, keeps others out and opens again with the same key.
assert(act(owner, "latch") and car.locked and act(owner, "ride") and not owner.state.car)
owner.x = owner.x + 40
beside(guest, car)
guest.state.ragdoll = nil
assert(seen(guest, car).locked and select(3, fleet:nearest(guest)) == "locked")
assert(not act(guest, "ride") and not act(guest, "latch") and car.locked)
guest.x = guest.x + 40
beside(owner, car)
assert(not act(owner, "ride") and act(owner, "latch") and not car.locked)

-- Driving another car hands the old one back unlocked.
assert(act(owner, "latch") and car.locked)
beside(owner, second)
assert(act(owner, "ride") and second.driver == owner.id and not car.locked and not car.holder)
assert(act(owner, "latch"))
sim:leave(owner.id)
assert(not second.locked and not second.driver, "A disconnect must open the car")

-- X gets up from a gesture and leaves somebody at the wheel alone.
beside(guest, car)
assert(act(guest, "ride") and not act(guest, "cancel") and guest.state.car)
assert(act(guest, "ride") and act(guest, "wave"))
assert(act(guest, "cancel") and (guest.state.wave or 0) == 0)
print("car keys: ignition, lock, hand-over and cancel")
