local Game = require("games.linden")
local Server = require("engine.server")
local Session = require("engine.client.session")
local rack = require("games.linden.diving.stations")[1]
local host = "127.0.0.1"
local server = Server.new(Game, {host = host, port = 0})
local function connect(name)
    return Session.new(Game, {host = host, port = server.host:port(), name = name})
end
local a, b = connect("Nora"), connect("Max")
local function await(check, command)
    local deadline = clock.now() + 4
    repeat
        if command then a:move(unpack(command)) end
        server:poll(1)
        server:update()
        a:poll()
        b:poll()
        assert(not a.closed and not b.closed)
        if check(a.players[a.id], b.players[a.id]) then return end
    until clock.now() > deadline
    error("Timed out waiting for the two dive sessions")
end

await(function(p, q) return p and q and a.count == 2 and b.count == 2 end)
local diver, buddy = server.sim.players[a.id], server.sim.players[b.id]
diver.x, diver.z = rack.x-1.6, rack.z
buddy.x, buddy.z = rack.x-1.6, rack.z+2
await(function(p, q) return p and q and q.x > 3200 end)
a:action("use")
await(function(p, q) return p.state.tank == 1 and q.state.tank == 1 end)
local target = rack.site.dive
diver.x, diver.z = target.x-4, target.z
buddy.x, buddy.z = target.x-4, target.z+4
await(function(p, q) return p.state.depth and q.state.depth end, {1, 0, false, false})
await(function(p, q)
    return p.state.depth > 0.6 and q.state.depth > 0.6 and q.state.stroke == 1 and q.speed > 0 and q.state.air == 1
end, {1, 0, false, true})
a:action("travel:kai")
await(function(p, q) return p.state.depth > 1 and q.state.depth > 1 end, {0, 0, false, true})
await(function(p, q) return not p.state.stroke and not q.state.stroke and p.speed == 0 and q.speed == 0 end,
    {0, 0, false, false})
assert(math.abs(diver.state.depth - b.players[a.id].state.depth) <= 0.006)
assert(diver.state.tank < 1 and a.players[a.id].state.look == b.players[a.id].state.look)
buddy.x, buddy.z = diver.x, diver.z+1.36
buddy.state.depth, buddy.state.air = diver.state.depth, 0.18
await(function() return (a.players[b.id].state.air or 1) <= 0.2 end)
a:action("use")
await(function(p, q)
    return p.state.tank <= 0.9 and q.state.tank == p.state.tank
        and a.players[b.id].state.air > 0.6 and b.players[b.id].state.air > 0.6
end)
await(function(p, q) return p.state.stroke == -1 and q.state.stroke == -1 end, {0, 0, true, true})
await(function(p, q) return p.state.depth == 0 and q.state.depth == 0 end, {0, 0, true, true})
assert(diver.state.tank < 1 and diver.state.air == 1)
a:close("Done")
b:close("Done")
