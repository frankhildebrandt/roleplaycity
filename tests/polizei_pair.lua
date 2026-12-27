-- Exercise the same station on the island and in the standalone model showcase.
local Server = require("engine.server")
local Client = require("engine.client")
local Session = require("engine.client.session")
local island = arg[1] == "check3d"
local Game = require(island and "games.linden" or "games.polizei")
local output = island and "build/stadtwache-" or arg[1] .. "/"
local Signal = require("tests.signal")
local host = "127.0.0.1"
local server = Server.new(Game, {host = host, port = 0})
local port = server.host:port()
local client = Client.new(Game, {name = "Nora", hidden = true, slot = 0, host = host, port = port})
window.limit(0)
local width, height = 1440, 900
local scale = window.size() / window.renderSize()
window.minimum(320, 200)
window.resize(math.floor(width*scale + .5), math.floor(height*scale + .5))
client:connect()
local a = client.session
local b = Session.new(Game, {name = "Karim", host = host, port = port})

local function capture(name, time)
    assert(client:poll(1/60))
    client:render(time, output .. name .. ".png")
end

local sound = opus.Encoder.new():encode(Signal.frame(18))

local function await(success, onA, onB)
    local deadline = clock.now() + 4
    repeat
        server:poll(1)
        server:update()
        a:poll(onA)
        b:poll(onB)
        assert(not a.closed and not b.closed)
        if success() then return end
    until clock.now() >= deadline
    error("Police demo session timed out")
end

local function conversation(minimum)
    local heard = {}
    local function listen(expected)
        return function(id, gain, bytes)
            assert(id == expected and gain > minimum and bytes == sound)
            heard[id] = true
        end
    end
    a:voice(sound)
    b:voice(sound)
    await(function() return heard[a.id] and heard[b.id] end, listen(b.id), listen(a.id))
end

await(function() return a.count == 2 and b.count == 2 end)
local sim = server.sim
local site = sim.world.objects.polizeiSites[1]
local west, east = sim.players[a.id], sim.players[b.id]
if island then
    assert(client:poll(1/60))
    client:render(0)
    a:action("travel:stadt")
    b:action("travel:stadt")
    await(function()
        return math.abs(a.players[a.id].x - site.x) < 1 and math.abs(b.players[b.id].x - site.x) < 1
           and sim.tick >= west.nextAction and sim.tick >= east.nextAction
    end)
end
capture("ankunft", 1)
if island then assert(client.camera.pitch < -0.2) end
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
conversation(.9)
await(function() return sim.tick >= west.nextAction and sim.tick >= east.nextAction end)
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
print("PASS two clients, entry, blocked closure, seated behind a grille, inside release and exit")

gate = sim.world.objects.polizeiDoors[4]
west.x, west.z = gate.x + .86, gate.z + .54
east.x, east.z = gate.x + .91, gate.z
use(a, west, opened)
assert(client:poll(1))
client.style.scenery.update(client.world)
assert(gate.object.z < gate.z - 1.77)
walk(-1, 0, function() return east.x <= gate.x - .86 end)
use(b, east, closed)
use(b, east, opened)
walk(1, 0, function() return east.x >= gate.x + .83 end)
use(b, east, closed)
assert(client:poll(1))
client.style.scenery.update(client.world)
assert(client.world:blocked(gate.x, gate.z, Game.radius) and gate.object.z == gate.z)
print("PASS exterior entry, inside release and exit on two sessions")

local function seatedVoice()
    west.x, west.z, west.state.floor = site.x + 3.425, site.z - 1.571, 1
    west.state.mode, east.state.mode = 3, 3
    await(function() return a.players[a.id].state.floor == 1 and a.players[a.id].state.mode == 3 end)
    local function checkVoice()
        assert(west.state.mode == 3 and client.style.view(client).mode == Game.voice.modes[3])
        conversation(.5)
    end
    checkVoice()
    use(a, west, function() return b.players[a.id].state.sitting and a.players[a.id].state.sitting end)
    checkVoice()
    use(a, west, function() return not a.players[a.id].state.sitting and not b.players[a.id].state.sitting end)
    checkVoice()
    print("PASS bidirectional voice and selected range before, during and after sitting on the WC")
end

local function landing()
    west.x, west.z, west.state.floor = site.x - 5.18, site.z - 2.814, 3
    await(function() return a.players[a.id].state.floor == 3 end)
    client.camera.lastX, client.camera.lastZ = west.x, west.z
    client.camera.yaw, client.camera.pitch = -.052, -.331
    capture("aufstieg", 3.5)
    local motion = client.scene.avatars[a.id].motion
    local base = sim.world:height(west.x, west.z)
    assert(math.abs(motion.ground - base - .75) < .002)
    assert(math.abs(client.camera.eye.y - motion.ground - motion.eyeY) < .002)
end

east.x, east.z = site.x - 5.18, site.z - .92
for floor = 1, 2 do
    walk(0, -1, function() return east.z <= site.z - 5.17 end)
    await(function() return a.players[b.id].state.floor == floor + 2 end)
    if floor == 1 then landing() end
    walk(-1, 0, function() return east.x <= site.x - 6.90 end)
    walk(0, 1, function() return east.z >= site.z - .92 end)
    await(function() return a.players[b.id].state.floor == floor end)
    if floor == 1 then
        seatedVoice()
        if island then sim.environment:setWeather("rain", 0) end
        walk(1, 0, function() return east.x >= site.x - 5.18 end)
    end
end
print("PASS both stair landings and storeys over the network")
local function crossedFloor() error("Voice crossed between storeys") end
sim:voice(east, sound, crossedFloor)
sim:voice(west, sound, crossedFloor)
if island then
    assert(a.environment.weather[2] == 1 and b.environment.weather[2] == 1)
end
require("tests.polizei_briefing")(server, client, b, capture)
client:close()
b:close("OK")
return client
