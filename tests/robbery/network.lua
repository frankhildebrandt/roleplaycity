-- A victim closes the connection in the middle of a robbery over the real network, and comes back to what was left.
local Carried = require("games.linden.economy.carried")
local Economy = require("games.linden.economy.service")
local Game = require("games.linden")
local Holdings = require("tests.holdings")
local Kit = require("tests.luggage")
local Profiles = require("engine.profiles")
local Record = require("games.linden.economy.record")
local Server = require("engine.server")
local Session = require("engine.client.session")
local Surrender = require("games.linden.robbery.surrender")
local address = "127.0.0.1"
local server = Server.new(Game, {host = address, port = 0, characters = true, profiles = Profiles.temporary(Game.capacity)})
local clients = {}

local function await(condition, label)
    local deadline = clock.now() + 20
    repeat
        server:poll(1)
        server:update()
        for client in pairs(clients) do client:poll() end
        if condition() then return end
    until clock.now() > deadline
    error("Timeout: " .. label)
end

-- Returns the client and the figure on the server. The first visit creates it.
local function join(name, x, z)
    local client = Session.new(Game, {host = address, port = server.host:port(), name = name})
    clients[client] = true
    await(function() return client.profile and client.players[client.id] end, name .. " joins")
    if not client.profile.created then
        client:action("start 24 " .. Holdings.basic(client.profile.code) .. " " .. name .. " West")
        await(function() return client.profile.created end, name .. " is created")
    end
    local player = server.sim.players[client.id]
    player.x, player.z, player.yaw, player.state.floor = x, z, 0, 0
    server.sim.interest:update(player)
    return client, player
end

local function pocket(player, goods)
    local draft = Record.copy(player.economy)
    draft.pocket = Kit.fill("pocket", goods)
    assert(Economy.commit(server.sim, player, draft))
end

local function count(...)
    local total = 0
    for _, player in ipairs({...}) do total = total + Carried.count(player.economy, "haze") end
    return total
end

local robberies = server.sim.service.robbery
local robber, ben = join("Ben", -108, 81.2)
local victim, ida = join("Ida", -108, 80)
pocket(ben, {})
pocket(ida, {haze = 5})
victim:action("emote:10")
await(function() return ida.state.emote == 10 end, "the raised hands")
robber:action("app raid search " .. ida.id)
await(function() return robberies.robbers[ben.number] and robberies.robbers[ben.number].searched end, "the search")
for _ = 1, 20 do server:update() end
robber:action("app raid take " .. ida.id .. " pocket haze")
await(function() return server.sim.service.police:working(ben) end, "the theft")
local slot = ida.id
victim:close("Gone")
clients[victim] = nil
await(function() return ida.absent end, "the lost connection")
assert(server.sim.players[slot] == ida and robber.players[slot])

-- ENet gives the next connection the slot of the lost one. The figure stays, and the stranger gets another number.
local stranger, ria = join("Ria", 200, 200)
assert(server.sim.players[slot] == ida and ida.absent and ria.id ~= slot and stranger.id == ria.id and not ria.absent)
assert(server.sim.service.police:working(ben) or count(ben) == 5)
await(function() return count(ben) == 5 end, "the loot")
assert(count(ida) == 0)

-- The world is full, and a stranger gets the number of Ida. She stays until somebody may really come in.
local function knock(data)
    server:handle("connect", slot)
    assert(server.sim.players[slot] == ida)
    if data then server:handle("data", slot, require("engine.protocol").events, data) end
end
knock()
server:handle("data", slot, require("engine.protocol").movement, "x")
server:handle("disconnect", slot)
assert(server.sim.players[slot] == ida and not server.pending[slot])
server.admissions = {name = function() end, refresh = function() end}
knock()
assert(not server.pending[slot])
server.admissions = {name = function() return "Tom" end, allows = function() return false end, refresh = function() end}
knock("join nonsense")
assert(server.sim.players[slot] == ida and not server.pending[slot])
server.admissions = nil
local knocks = server.sim.count

-- The world is still full, so Ida gets her own number back and takes over from her figure with raised hands.
local taken = {}
for id = 1, Game.capacity do
    if id ~= slot and not server.host.slots[id] then server.host.slots[id], taken[#taken + 1] = 0, id end
end
local again, back = join("Ida", -108, 80)
for _, id in ipairs(taken) do server.host.slots[id] = nil end
assert(server.sim.count == knocks and back.id == slot and Surrender.is(back.state))
assert(back ~= ida and not back.absent and count(back) == 0 and count(ben, back) == 5)
local figures = 0
for _, player in pairs(server.sim.players) do figures = figures + (player.name == "Ida" and 1 or 0) end
assert(figures == 1)
for client in pairs(clients) do client:close("Test complete") end
assert(again and server.sim:flush())
