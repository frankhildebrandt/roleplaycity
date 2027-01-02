local Look = require("games.linden.character.look")
local Layer = require("games.linden.tattoos.layer")
local Journal = require("games.linden.tattoos.journal")
local Studios = require("games.linden.tattoos.studios")
local Stream = require("games.linden.tattoos.stream")
local Service = {update=Stream.update}

-- A new identity or a clear always invalidates old requests, even at the same layer count.
local function renew(exchange, player)
    exchange.generation = (exchange.generation or 0)+1
    player.book.token = exchange.generation
    exchange.painted[player.id] = player.ink and player or nil
    Stream.send(exchange, player, player)
end

function Service.join(exchange, player)
    exchange.painted = exchange.painted or {}
    player.readers = {}
    if not player.book then assert(Journal.load(player)) end
    renew(exchange, player)
end

local function forget(exchange, player)
    for id, viewer in pairs(exchange.sim.players) do
        if viewer.readers and viewer.readers[player.id] then
            exchange.send(id, "inkx " .. player.id .. " " .. viewer.readers[player.id].token)
            viewer.readers[player.id] = nil
        end
    end
    exchange.painted[player.id] = nil
end

function Service.leave(exchange, player)
    forget(exchange, player)
    player.readers = nil
end

function Service.change(exchange, player, code)
    local sim, book = exchange.sim, player.book
    if sim.players[player.id] ~= player or not book or not player.readers then return end
    local function reply(status)
        exchange.send(player.id, "studio " .. book.token .. " " .. status)
    end
    if sim.tick < (player.nextInk or 0) then return reply("busy") end
    player.nextInk = sim.tick + 30
    if (player.managed and not player.created) or player.guest or not Studios.ready(player) then return reply("denied") end
    -- One visit may commit a whole page of stencils at once. All of them are stored, or none.
    if #code > 32 + Layer.batch*Layer.bytes then return reply("invalid") end
    local token, count, site, layers = code:match("^(%d+) (%d+) ([1-9]%d?) (%S+)$")
    if site and not Studios.get(tonumber(site)) then return reply("invalid") end
    if not site then token, count = code:match("^(%d+) (%d+) erase ALL$") end
    if not token then return reply("invalid") end
    if tonumber(token) ~= book.token or tonumber(count) ~= book.count then return reply("stale") end
    if site then
        if Studios.at(player) ~= tonumber(site) then return reply("denied") end
        if not Layer.page(layers, Look.decode(player.state.look).body) then return reply("invalid") end
    elseif not Studios.clinic(player) or not player.ink then
        return reply("denied")
    end
    if not Journal.commit(sim.profiles, player, layers) then return reply("error") end
    if layers then
        exchange.painted[player.id] = player
        Stream.send(exchange, player, player)
    else
        forget(exchange, player)
        renew(exchange, player)
    end
    reply("saved")
end

function Service.receive(inbox, data)
    local token, status = data:match("^studio (%d+) (%a+)$")
    if token then
        inbox.studio, inbox.studioToken = status, tonumber(token)
        return true
    end
    return Stream.receive(inbox, data)
end

return Service
