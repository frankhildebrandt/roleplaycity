-- Two clients over a real connection: the stretcher comes out, somebody lies down on it, and the horns sound.
local Actors = require("engine.client.actors")
local Chassis = require("games.linden.vehicles.chassis")
local Game = require("games.linden")
local Numbers = require("games.linden.aid.litter.numbers")
local Server = require("engine.server")
local Session = require("engine.client.session")
local World = require("engine.world")
require("games.linden.aid.litter.draw")
local address = "127.0.0.1"
local server = Server.new(Game, {host = address, port = 0})

local function connect(name)
    local session = Session.new(Game, {host = address, port = server.host:port(), name = name})
    local world = World.new(Game.layout)
    Game.prepare(world)
    session.replication = Game.replication.receiver(world)
    return {session = session, world = world, actors = Actors.new()}
end

local a, b = connect("Nora"), connect("Emil")
local last = clock.now()

local function await(condition, label, seconds)
    local deadline = clock.now() + (seconds or 4)
    repeat
        server:poll(1)
        server:update()
        local now = clock.now()
        for _, client in ipairs({a, b}) do
            client.session:poll()
            assert(not client.session.closed, client.session.status)
            client.session.replication:update(now - last, client.session.players)
            client.actors:update(client.session.players, now - last)
            client.world.litters:follow(client.actors.visible, now)
        end
        last = now
        if condition() then return end
    until clock.now() >= deadline
    error("Timeout: " .. label)
end

local car
for _, other in pairs(server.sim.world.vehicles.list) do if other.kind == 17 and other.z < 0 then car = other end end

local function admit(client, name, u, v, duty)
    local player = server.sim.players[client.session.id]
    if not player.created then
        local look = require("tests.holdings").basic(player.state.look)
        assert(Game.characters.request(server.sim, player, "start 29 " .. look .. " " .. name .. " West") == "saved")
        player = server.sim.players[client.session.id]
    end
    player.x, player.z = Chassis.point(car, u, v)
    player.yaw, player.state.duty = car.yaw, duty
    server.sim.interest:update(player)
    server.sim.world.occupants:update(player)
    return player
end

await(function() return a.session.count == 2 and b.session.count == 2 end, "both clients see each other")
local back = car.spec.halfLength
local medic, patient = admit(a, "Nora", 0.3, back + 0.9, 8), admit(b, "Emil", 3, back + 1.2)
await(function()
    local me = a.session.players[a.session.id]
    return me.state.duty and Game.interaction(a.world, me, a.session.players) == "unload"
end, "the hint at the rear doors")
a.session:action("use")
local seen = b.world.vehicles.list[car.id]
await(function()
    local litter = b.world.litters.list[1]
    return litter and litter.stage == "out" and seen.litterAway and (seen.gate or 0) > 0.5
end, "the open doors")
await(function()
    local litter = b.world.litters.list[1]
    return litter.stage == "push" and litter.known
end, "the stretcher on the road")
local function apart(litter, truth) return math.sqrt((litter.x - truth.x)^2 + (litter.z - truth.z)^2) end
local truth = server.sim.world.litters.list[1]
await(function() return apart(b.world.litters.list[1], truth) < 0.05 end, "the same place on both ends")
assert(math.abs(b.world.litters.list[1].y - truth.y) < 0.05)
await(function()
    local me = a.session.players[a.session.id]
    return Game.interaction(a.world, me, a.session.players) == "load"
end, "the hint to load it")

-- Away from the doors the key puts it down, and the other person lies down on it.
server.sim.world.litters:release(truth)
await(function() return b.world.litters.list[1].stage == "free" end, "the parked stretcher")
patient.x, patient.z = truth.bed:point(0.75, 0)
server.sim.interest:update(patient)
server.sim.world.occupants:update(patient)
await(function()
    local me = b.session.players[b.session.id]
    local verb, bed = Game.interaction(b.world, me, b.session.players)
    return verb == "rest" and bed.litter ~= nil
end, "the hint to lie down")
b.session:action("use")
await(function()
    local other = a.session.players[b.session.id]
    return other.state.bed == Numbers.beds + 1 and a.world.litters.list[1].taken
end, "somebody on the stretcher")
assert(#a.world.litters:beds() == 1 and a.world.litters:occupied(a.world.litters.list[1]))

-- The driver switches the blue lights, then the horns. They travel with the other rare states of a car.
require("games.linden.vehicles.riders").board(car, medic, 1)
medic.standing = {x = medic.x, z = medic.z, yaw = 0, floor = 0}
for stage = 1, 3 do
    await(function() return a.session.players[a.session.id].state.car == car.id end, "the driver")
    a.session:action("app roof")
    await(function() return (seen.horn or 0) == stage % 3 end, "the horns at stage " .. stage)
end
car.horn = 2
server.sim.world.vehicles:leave(medic)
assert(car.horn == 1, "The horns go on without a driver")

-- Somebody who comes later sees the same.
local late = connect("Mila")
await(function()
    late.session:poll()
    local litter = late.world.litters.list[1]
    return litter and litter.stage == "free" and litter.taken and late.world.vehicles.list[car.id].horn == 1
end, "the stretcher for a newcomer")
for _, client in ipairs({late, a, b}) do client.session:close("Test complete") end
