local Game = require("games.linden")
local Server = require("engine.server")
local Session = require("engine.client.session")
local disk = require("tests.smartphone.storage").new()
local host, server, active = "127.0.0.1", nil, {}

local function restart()
    server = Server.new(Game, {host = host, port = 0, characters = true, profiles = disk:open()})
end

local function await(condition)
    local untilTime = clock.now() + 4
    repeat
        server:poll(1)
        server:update()
        for client in pairs(active) do client:poll() end
        if condition() then return end
    until clock.now() > untilTime
    error("Persistent smartphone network timeout")
end

local function connect(account, name)
    local client = Session.new(Game, {host = host, port = server.host:port(), name = account})
    active[client] = true
    await(function() return client.profile and client.players[client.id] end)
    if name then
        assert(not client.profile.created and not client.inbox.number)
        client:action("start 24 " .. client.profile.code .. " " .. name)
    end
    await(function() return client.profile.created and client.inbox.ownerName end)
    assert(client.inbox.ownerName == client.profile.name)
    local player = server.sim.players[client.id]
    player.x, player.z = client.id/3, 5
    return client, client.inbox
end

local function drop(client)
    local id = client.id
    active[client] = nil
    client:close("Test disconnect")
    await(function() return not server.sim.players[id] end)
end

restart()
local a, one = connect("priv_A", "Alma Nord")
local b, two = connect("priv_a", "Ben Jäger")
local first, second = one.number, two.number
a:action("app offer " .. b.id)
await(function() return two.invite end)
assert(two.invite.name == "Alma Nord" and two.invite.number ~= first)
b:action("app agree " .. two.invite.number)
await(function() return one.contacts[second] and two.contacts[first] end)
a:action("app group Nachtfähre")
await(function() return one.rooms[1] end)
local id = one.rooms[1].number
drop(b)
await(function() return not one.contacts[second].slot end)
a:action("app invite " .. id .. " " .. second)
a:action("app text " .. second .. " Nachrichten vom Kai")
await(function() return one.rooms[1].outgoing[second] and #one.contacts[second].history == 1 end)
drop(a)
restart()
b, two = connect("priv_a")
await(function() return two.contacts[first] and two.contacts[first].history[1] and two.groups[id] end)
assert(two.number == second and not two.contacts[first].slot and two:unread() == 2)
assert(two.contacts[first].history[1].text == "Nachrichten vom Kai")
assert(two.groups[id].inviter == "Alma Nord")
b:action("app accept " .. id)
await(function() return two.groups[id].members end)
local text = string.rep("ö", 180)
b:action("app text " .. id .. " " .. text)
await(function() return #two.groups[id].history == 1 end)
drop(b)
restart()
a, one = connect("priv_A")
await(function() return one.groups[id] and one.groups[id].history[1] end)
assert(one.number == first and #one.groups[id].members == 2)
assert(one.groups[id].history[1].text == text and one.groups[id].history[1].author == "Ben Jäger")
assert(one:unread() == 1)
a:action("app seen " .. id .. " 1")
a:action("app text " .. second .. " Schon gelesen")
await(function() return #one.contacts[second].history == 2 end)
drop(a)
restart()
a, one = connect("priv_A")
await(function() return one.groups[id] and one.groups[id].history[1] end)
assert(one:unread() == 0 and one.groups[id].history[1].text == text)
drop(a)
disk:close({"priv_A", "priv_a"})
