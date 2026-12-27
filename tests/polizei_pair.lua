-- Two local sessions use the real demo protocol and synthetic voice. No microphone.
local Server = require("engine.server")
local Client = require("engine.client")
local Session = require("engine.client.session")
local Game = require("games.polizei")
local Signal = require("tests.signal")
local host = "127.0.0.1"
local server = Server.new(Game, {host = host, port = 0})
local port = server.host:port()
local client = Client.new(Game, {name = "Nora", hidden = true, slot = 0, host = host, port = port})
window.limit(0)
window.resize(1440, 900)
client:connect()
local a = client.session
local b = Session.new(Game, {name = "Karim", host = host, port = port})

local function capture(name, time)
    assert(client:poll(1/60))
    client:render(time, arg[1] .. "/" .. name .. ".png")
end

local sound = opus.Encoder.new():encode(Signal.frame(18))
local heard = false
local function receive(id, gain, bytes)
    assert(id == a.id and gain > 0.9 and bytes == sound)
    heard = true
end

local function await(success)
    local deadline = clock.now() + 4
    repeat
        server:poll(1)
        server:update()
        a:poll()
        b:poll(receive)
        assert(not a.closed and not b.closed)
        if success() then return end
    until clock.now() >= deadline
    error("Police demo session timed out")
end

await(function() return a.count == 2 and b.count == 2 end)
capture("ankunft", 1)
local site, sim = Game.sites.stadt, server.sim
local west, east = sim.players[a.id], sim.players[b.id]
west.x, west.z = site.x - 6.61, site.z - 9.04
east.x, east.z = site.x - 3.08, site.z - 9.07
client:action("use")
b:action("use")
await(function() return a.players[b.id].state.sitting and b.players[a.id].state.sitting end)
assert(west.yaw < 0 and east.yaw > 0 and math.abs(west.z - east.z) < 0.01)
local function head(player)
    return {x = player.x, z = player.z, y = sim.world:height(player.x, player.z) + 1.2}
end
assert(sim.world:trace(head(west), head(east)) == 1, "Conversation blocked")
client:action("camera")
capture("sitzblick", 2)
assert(client.camera.inside and client.camera.seated == 1)
a:voice(sound)
await(function() return heard and sim.tick >= west.nextAction and sim.tick >= east.nextAction end)
client:action("use")
b:action("use")
await(function() return not a.players[b.id].state.sitting and not b.players[a.id].state.sitting end)
print("PASS local conversation, two occupied chairs, voice and standing")

local gate = sim.world.objects.polizeiDoors[2]
west.x, west.z = gate.x + .44, gate.z + 1.12
east.x, east.z = gate.x - .21, gate.z + .86

local function walk(x, z, arrived)
    await(function()
        b:move(x, z, false)
        return arrived()
    end)
    b:move(0, 0, false)
    await(function() return east.speed == 0 end)
end

local function use(session, player, done)
    await(function() return sim.tick >= player.nextAction end)
    session:action("use")
    await(done)
end

local function opened() return a.open[gate.id] and b.open[gate.id] end
local function closed() return not a.open[gate.id] and not b.open[gate.id] end

await(function() return sim.tick >= west.nextAction and sim.tick >= east.nextAction end)
assert(sim.world:blocked(gate.x, gate.z, Game.radius))
use(a, west, opened)
assert(client:poll(1))
client.style.scenery.update(client.world)
assert(not client.world:blocked(gate.x, gate.z, Game.radius) and gate.object.x > gate.x + 1.32)
walk(0, -1, function() return east.z <= gate.z + .04 end)
local start = sim.tick
use(a, west, function() return sim.tick > start + 15 end)
assert(sim.world.open[gate.id] and opened(), "Door closed on Karim")
walk(0, -1, function() return east.z <= gate.z - .91 end)
use(b, east, closed)
assert(client:poll(1))
client.style.scenery.update(client.world)
assert(client.world:blocked(gate.x, gate.z, Game.radius) and gate.object.x == gate.x)
walk(1, 0, function() return east.x >= gate.x + .63 end)
walk(0, -1, function() return east.z <= gate.z - 2.385 end)
use(b, east, function() return a.players[b.id].state.sitting and b.players[b.id].state.sitting end)
assert(math.abs(east.x - (site.x + 1.963)) < .01 and math.abs(east.z - (site.z - 16.35)) < .01)
use(a, west, opened)
assert(client:poll(1))
client.style.scenery.update(client.world)
client.camera.yaw, client.camera.pitch = -.19, .16
capture("zellenblick", 3)
use(a, west, closed)
use(b, east, function() return not a.players[b.id].state.sitting and not b.players[b.id].state.sitting end)
walk(0, 1, function() return east.z >= gate.z - 1 end)
walk(-1, 0, function() return east.x <= gate.x + .1 end)
use(b, east, opened)
walk(0, 1, function() return east.z >= gate.z + .65 end)
use(a, west, closed)
assert(client:poll(1))
client.style.scenery.update(client.world)
assert(not client.world.open[gate.id] and gate.object.x == gate.x)
client:close()
b:close("OK")
print("PASS two clients, entry, blocked closure, seated behind a grille, inside release and exit")
return client
