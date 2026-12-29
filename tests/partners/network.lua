local Game = require("games.linden")
local Profiles = require("engine.profiles")
local Server = require("engine.server")
local Session = require("engine.client.session")
local choices = require("games.linden.partners.choices")
local address, active = "127.0.0.1", {}
local server = Server.new(Game, {host = address, port = 0, characters = true, profiles = Profiles.temporary(Game.capacity)})

local function await(condition)
    local deadline = clock.now() + 4
    repeat
        server:poll(1)
        server:update()
        for client in pairs(active) do client:poll() end
        if condition() then return end
    until clock.now() > deadline
    error("Partner network timeout")
end

local function join(name)
    local client = Session.new(Game, {host = address, port = server.host:port(), name = name})
    active[client] = true
    await(function() return client.profile and client.players[client.id] end)
    if not client.profile.created then
        client:action("start 24 " .. client.profile.code .. " " .. name .. " West")
        await(function() return client.profile.created end)
    end
    return client, server.sim.players[client.id]
end

local function leave(client)
    local id = client.id
    active[client] = nil
    client:close("Test disconnect")
    await(function() return not server.sim.players[id] end)
end

local function inventory(client)
    local before = client.inbox.economy
    client:action("app econ view")
    await(function() return client.inbox.economy ~= before end)
    return client.inbox.economy.state
end

-- The third client sees the same phase over snapshot deltas, never the invitation or the receipt.
local a, giver = join("Nora")
local b, receiver = join("Emil")
local c, spectator = join("Lea")
giver.x, giver.z, receiver.x, receiver.z, spectator.x, spectator.z = 0, 5, 1, 5, 0, 7
local placed = server.sim.tick
await(function() return a.tick > placed and b.tick > placed and c.tick > placed end)
local view = {id = a.id, players = a.players, tick = a.tick, replication = {world = server.sim.world}, inbox = a.inbox}
local person = assert(choices(view)[1])
assert(person.id == b.id)
local request = person.offer .. "give pocket water " .. inventory(a).revision
a:action(request)
await(function() return a.inbox.partners.current and b.inbox.partners.current end)
local key = b.inbox.partners.current.key
assert(not c.inbox.partners.current and not c.players[a.id].state.partner)
b:action("app partners accept " .. key)
await(function() return c.players[a.id].state.partner and c.players[b.id].state.partner end)
local first, second = c.players[a.id].state.partner, c.players[b.id].state.partner
assert(first.lead and first.peer == b.id and not second.lead and second.peer == a.id)
assert(first.action == "water" and second.action == first.action and second.start == first.start)
assert(not first.passed and not second.passed and giver.economy.pocket.water == 1 and receiver.economy.pocket.water == 1)
await(function()
    return a.inbox.partners.receipt == key and b.inbox.partners.receipt == key and c.players[a.id].state.partner.passed
end)
assert(c.players[b.id].state.partner.passed and not c.inbox.partners.receipt and not c.inbox.economy)
assert(not inventory(a).pocket.water and inventory(b).pocket.water == 2)

-- A committed item survives an immediate disconnect. The observer stops rendering both roles.
leave(b)
await(function() return not a.inbox.partners.current and not c.players[a.id].state.partner end)
b = join("Emil")
assert(inventory(b).pocket.water == 2 and not inventory(a).pocket.water)
leave(a)
leave(b)
leave(c)
