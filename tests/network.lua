local Server = require("engine.server")
local Session = require("engine.client.session")
local Game = require("games.linden")
local Signal = require("tests.signal")

local address = "127.0.0.1"
local server = Server.new(Game, {host = address, port = 0})
local function connect(name)
    return Session.new(Game, {host = address, port = server.host:port(), name = name})
end
local a, b = connect("Anna"), connect("Ben")
local sent = opus.Encoder.new():encode(Signal.frame(24))
local received = 0
local function receive(id, gain, bytes)
    assert(id == a.id and gain > 0.5 and bytes == sent)
    received = received + 1
end

local function await(condition)
    local deadline = clock.now() + 3
    repeat
        server:poll(1)
        server:update()
        a:poll()
        b:poll(receive)
        assert(not a.closed, a.status)
        if condition() then return end
    until clock.now() >= deadline
    error("Network timeout")
end

await(function() return a.count == 2 and b.count == 2 end)
assert(a.id ~= b.id and a.players[b.id].name == "Ben")
a:voice(sent)
a:action("wave")
a:move(0, -1, false)
local before = a.players[a.id].z
await(function() return received == 1 and b.players[a.id].state.wave > 0 and b.players[a.id].z < before end)
local first, second = server.sim.players[a.id], server.sim.players[b.id]
first.x, first.z, second.x, second.z = -2.1, -2.6, -5.4, -2.6
a:move(0, 0, false)
await(function() return server.sim.tick >= first.nextAction and first.speed == 0 end)
a:action("use")
b:action("use")
await(function() return a.players[b.id].state.sitting and b.players[a.id].state.sitting end)
assert(first.yaw > 0 and second.yaw < 0 and first.state.sitting and second.state.sitting)
a:voice(sent)
await(function() return received == 2 end)
local departed = b.id
b:close("Test complete")
await(function() return a.count == 1 and not a.players[departed] end)
a:close("Test complete")
