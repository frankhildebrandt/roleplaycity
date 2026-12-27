local Ink = require("games.linden.tattoos.codec")
local Studios = require("games.linden.tattoos.studios")
local Service = {}

local function announce(exchange, player, code)
    local message = "ink " .. player.id .. " " .. code
    for id in pairs(exchange.sim.players) do exchange.send(id, message) end
end

-- Keep designs out of the movement snapshots. Only joins and confirmed edits send them.
function Service.join(exchange, player)
    if player.ink and player.ink ~= "" then announce(exchange, player, player.ink) end
    for id, other in pairs(exchange.sim.players) do
        if id ~= player.id and other.ink and other.ink ~= "" then
            exchange.send(player.id, "ink " .. id .. " " .. other.ink)
        end
    end
end

function Service.leave(exchange, player)
    if player.ink and player.ink ~= "" then announce(exchange, player, "") end
end

-- An edit is atomic. Never show an uncommitted design to observers.
function Service.change(exchange, player, code)
    local sim, state = exchange.sim, player.state
    local function reply(status)
        exchange.send(player.id, "studio " .. status)
    end
    if sim.tick < (player.nextInk or 0) then return reply("busy") end
    player.nextInk = sim.tick + 30
    if (player.managed and not player.created) or state.car or state.bed or state.sitting or state.ragdoll
        or state.lift or state.carry or state.activity or not Studios.at(player) then return reply("denied") end
    if not Ink.valid(code) then return reply("invalid") end
    local previous = player.ink
    player.ink = code
    if sim.profiles and not sim.profiles:save(player) then
        player.ink = previous
        return reply("error")
    end
    announce(exchange, player, code)
    reply("saved")
end

function Service.receive(inbox, data)
    local status = data:match("^studio (%a+)$")
    if status then
        inbox.studio = status
        return true
    end
    local id, code = data:match("^ink (%d+) (.*)$")
    if id then
        id = tonumber(id)
        if id >= 1 and id <= 128 and Ink.valid(code) then
            inbox.ink[id] = code ~= "" and code or nil
        end
        return true
    end
end

return Service
