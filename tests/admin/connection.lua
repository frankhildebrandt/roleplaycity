local Connection = require("games.linden.admin.connection")
local Game = require("games.linden")
local Server = require("engine.server")
local Session = require("engine.client.session")
local Traffic = require("engine.client.traffic")

local function read(traffic, players, online)
    local values = {}
    local view = {me = {id = 1}, players = players or {{id = 1}}, online = online or 1, traffic = traffic}
    for _, row in ipairs(Connection(view)) do values[row[1]] = row[2] end
    return values
end

-- Fixed counters give exact rates, also across the 32-bit overflow and after an abrupt stop.
local sent, packets, ping = 2^32 - 1024, 2^32 - 5, nil
local fake = {traffic = function(_, id)
    assert(id == 1)
    return sent % 2^32, packets % 2^32, 4 * sent % 2^32, 2 * packets % 2^32, ping, ping and 4
end}
local meter = Traffic.new(fake)
assert(read(meter).Netzwerk == "wird gemessen" and read(meter).Ping == "wird gemessen")
for i = 0, 8 do
    meter:update(i / 4)
    meter:update(i / 4 + 0.1)
    sent, packets, meter.snapshots = sent + 512, packets + 5, meter.snapshots + 7
end
ping = 23
meter:update(2.25)
local values = read(meter, {{id = 1}, [5] = {id = 5}, [9] = {id = 9}}, 12)
assert(values.Netzwerk == "Up 2.0 · Down 8.0 KB/s · 20 / 40 Pakete/s", values.Netzwerk)
assert(values.Ping == "23 ms · Schwankung 4 ms", values.Ping)
assert(values.Spieler == "2 andere · 12 online · 28 Snapshots/s", values.Spieler)
for i = 10, 14 do meter:update(i / 4) end
assert(read(meter).Netzwerk == "Up 0.0 · Down 0.0 KB/s · 0 / 0 Pakete/s", read(meter).Netzwerk)

-- A client from before the counters still knows the players. The laboratory has no connection at all.
local older = Traffic.new({})
older:update(1)
older:update(1.25)
values = read(older)
assert(not values.Netzwerk and not values.Ping and values.Spieler == "0 andere · 1 online · 0 Snapshots/s")
assert(#Connection({me = {id = 1}}) == 0)

local address = "127.0.0.1"
local server = Server.new(Game, {host = address, port = 0})
local clients = {}
local function connect(name)
    return Session.new(Game, {host = address, port = server.host:port(), name = name})
end

local function await(condition)
    local deadline = clock.now() + 4
    repeat
        server:poll(1)
        server:update()
        for _, client in ipairs(clients) do
            client:poll()
            client.host:flush()
        end
        if condition() then return end
    until clock.now() >= deadline
    error("Connection test timeout")
end

local function rows(client)
    return read(client.traffic, client.players, client.count)
end

-- What one end sends the other end receives. Datagrams still on their way settle while the server pauses.
local function compare()
    await(function()
        local sentBytes, sentPackets, bytes, count = server.host:traffic(0)
        local up, packetsUp, down, packetsDown = 0, 0, 0, 0
        for _, client in ipairs(clients) do
            local a, b, c, d = client.host:traffic(1)
            up, packetsUp, down, packetsDown = up + a, packetsUp + b, down + c, packetsDown + d
        end
        return up > 0 and up == bytes and packetsUp == count and down == sentBytes and packetsDown == sentPackets
    end)
end

clients = {connect("Anna"), connect("Ben")}
local a, b = unpack(clients)
assert(not a.traffic.ping and rows(a).Ping == "wird gemessen")
await(function() return a.count == 2 and b.count == 2 and a.traffic.ping and a.traffic.rates end)
assert(a.traffic.ping < 200, a.traffic.ping)
local started = clock.now()
await(function() return clock.now() > started + 1.3 end)
assert(rows(a).Spieler:find("^1 andere · 2 online"), rows(a).Spieler)
assert(a.traffic.rates.up > 0 and a.traffic.rates.down > 0 and a.traffic.rates.snapshots >= 5)
compare()

-- Out of range the other player leaves the stream but stays online.
local far = server.sim.players[b.id]
local x = far.x
far.x = x + 2 * Game.visibility
await(function() return rows(a).Spieler:find("^0 andere · 2 online") end)
far.x = x
await(function() return rows(a).Spieler:find("^1 andere · 2 online") end)

-- A new connection measures from zero.
local before = a.host:traffic(1)
a:close("Test complete")
await(function() return b.count == 1 end)
local _, _, _, _, ping = a.host:traffic(1)
assert(not ping)
clients[1] = connect("Anna")
a = clients[1]
assert(a.host:traffic(1) < before and not a.traffic.rates and not a.traffic.ping and a.traffic.snapshots == 0)
await(function() return a.count == 2 and a.traffic.ping and a.traffic.rates end)
for _, client in ipairs(clients) do client:close("Test complete") end
