local Game = require("games.linden")
local Homes = require("games.linden.housing.homes")
local Money = require("games.linden.economy.money")
local Server = require("engine.server")
local Session = require("engine.client.session")
local Profiles = require("engine.profiles")
local address = "127.0.0.1"
local server = Server.new(Game, {host = address, port = 0, characters = true, profiles = Profiles.temporary(Game.capacity)})

local function connect(name)
    return Session.new(Game, {host = address, port = server.host:port(), name = name})
end
local a, b = connect("Mira"), connect("Paul")

local function await(reason, condition)
    local deadline = clock.now()+3
    repeat
        server:poll(1)
        server:update()
        a:poll()
        b:poll()
        assert(not a.closed, a.status)
        if condition() then return end
    until clock.now() > deadline
    error("Housing network timeout on " .. reason)
end

local function state(client)
    return client.inbox.housing.homes.backbord
end

local function at(client, x, z)
    local p = server.sim.players[client.id]
    p.x, p.z = Homes.point(Homes[1].site, x, z)
    server.sim.interest:update(p)
    server.sim.world.occupants:update(p)
end

local function send(command)
    a:action("app housing backbord " .. state(a).revision .. " " .. command)
end

-- Use managed characters, real number exchange, reliable private replies and the shared door snapshot.
await("join", function() return a.profile and b.profile and a.count == 2 end)
a:action("start 25 " .. a.profile.code .. " Mira West")
b:action("start 30 " .. b.profile.code .. " Paul Nord")
await("creation", function() return state(a) and state(b) and state(a).role == "free" and state(b).role == "free" end)
local owner = server.sim.players[a.id]
at(a, -.42, -1.3)
at(b, .42, -1.3)
a:action("app offer " .. b.id)
await("offer", function() return b.inbox.invite end)
b:action("app agree " .. b.inbox.invite.number)
await("agreement", function() return a.inbox.contacts[b.inbox.number] and b.inbox.contacts[a.inbox.number] end)
send("rent")
await("rent", function() return state(a).role == "owner" and state(b).role == "occupied" end)
assert(owner.economy.bank == Money.bank-Homes[1].rent and state(b).expires == 0)
at(a, -3.3, -3.05)
at(b, -1.3, -3.05)
send("set 1 chair")
await("furniture", function() return state(b).items[1] == "chair" and state(a).items[1] == "chair" end)
b:action("use")
await("bell", function() return #state(a).rings == 1 end)
send("admit " .. state(a).rings[1].ticket)
local door = server.sim.service.housing.doors.backbord
await("entry", function() return state(b).role == "guest" and b.open[door.id] and a.open[door.id] end)
send("grant " .. b.inbox.number)
await("grant", function() return state(b).role == "key" and #state(a).keys == 1 end)
assert(#state(b).keys == 0)
at(b, -6.82, -6.60)
local tick = server.sim.tick
await("position", function() return server.sim.tick >= tick+8 end)
b:close("Reconnect")
await("leave", function() return server.sim.count == 1 end)
b = connect("Paul")
await("rejoin", function() return b.profile and b.profile.created and state(b) and state(b).role == "key" end)
local peer = server.sim.players[b.id]
assert(Homes.at(peer.x, peer.z) == Homes[1])
send("revoke " .. state(a).keys[1].ticket)
await("revoke", function() return state(b).role == "occupied" and #state(a).keys == 0 end)
assert(not Homes.at(peer.x, peer.z))
send("quit")
await("release", function() return state(a).role == "free" and state(b).role == "free" end)
assert(not state(b).items[1] and not Homes.at(owner.x, owner.z))
assert(owner.economy.bank == Money.bank-Homes[1].rent)
at(b, .4, -1.15)
b:action("app housing backbord " .. state(b).revision .. " buy")
await("purchase", function() return state(b).paid and state(a).role == "occupied" end)
assert(state(b).paid == Homes[1].price and not state(a).paid and peer.economy.bank == Money.bank-state(b).paid)
b:action("app housing backbord " .. state(b).revision .. " sell")
await("sell", function() return state(b).role == "free" and state(a).role == "free" end)
assert(peer.economy.bank == Money.bank)
a:close("Complete")
b:close("Complete")
print("PASS housing loopback, two sessions, creation, phone, rent, bell, furniture, reconnect and eviction")
