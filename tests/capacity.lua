local Server = require("engine.server")
local Session = require("engine.client.session")
local Game = require("games.linden")
local Signal = require("tests.signal")
local Protocol = require("engine.protocol")

local ip = "127.0.0.1"
local server = Server.new(Game, {host = ip, port = 0})
local config = {host = ip, port = server.host:port()}
local clients, received = {}, {}
local capacity = Game.capacity
for i = 1, capacity do
    config.name = ("Visitor%09d"):format(i)
    clients[i] = Session.new(Game, config)
    received[i] = 0
end

local function waitFor(condition)
    local deadline = clock.now() + 5
    repeat
        server:poll(1)
        server:update()
        local complete = true
        for i, peer in ipairs(clients) do
            peer:poll(function(id, gain, packet)
                assert(id ~= peer.id and gain > 0 and opus.valid(packet))
                received[i] = received[i] + 1
            end)
            assert(not peer.closed, peer.status)
            if not condition(i, peer) then complete = false end
        end
        if complete then return end
    until clock.now() > deadline
    error("Full lobby did not converge")
end

waitFor(function(_, peer) return peer.count == capacity end)
assert(server.sim.count == capacity and not server.sim:join(capacity + 1, "Extra"))
local packet = opus.Encoder.new():encode(Signal.frame(34))
for _, peer in ipairs(clients) do
    local state = server.sim.players[peer.id]
    assert(#Protocol.snapshot(server.sim, state) < 1200, "Spawn snapshot must fit in one datagram")
    for _, other in ipairs(clients) do assert(peer.players[other.id]) end
    peer:voice(packet)
    peer.host:flush()
end
waitFor(function(i) return received[i] == capacity - 1 end)

local last = clients[capacity].id
local isolated = server.sim.players[last]
isolated.x, isolated.z = 1400, 1400
waitFor(function(_, peer)
    if peer.id == last then return peer.players[clients[1].id] == nil end
    return not peer.players[last]
end)
local departed = table.remove(clients)
departed:close("leave")
waitFor(function(_, peer) return peer.count == capacity - 1 end)
config.name = "Back"
clients[capacity] = Session.new(Game, config)
waitFor(function(_, peer)
    local replacement = peer.players[last]
    return peer.count == capacity and replacement and replacement.name == "Back"
end)
for _, peer in ipairs(clients) do peer:close("complete") end
print(("Full lobby, %d clients and %d voice deliveries"):format(capacity, capacity * (capacity - 1)))
