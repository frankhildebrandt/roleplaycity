local nearby = require("games.linden.social.nearby")
local Offers = {}

-- Only unmanaged sessions use the connection name as the public role name.
local function display(exchange, player)
    if exchange.phone then return player.characterName end
    return player.characterName or player.name
end

local function clear(sender, recipient)
    sender.offer, sender.expires, recipient.invite, recipient.ticket = nil, nil, nil, nil
end

function Offers.withdraw(exchange, sender, reason)
    local recipient = sender.offer
    if not recipient then return end
    clear(sender, recipient)
    local players = exchange.sim.players
    if players[sender.id] == sender then exchange.send(sender.id, "withdraw " .. reason) end
    if players[recipient.id] == recipient then exchange.send(recipient.id, "withdraw " .. reason) end
end

-- A short-lived ticket lets the recipient decide without seeing the caller's number.
function Offers.send(exchange, player, id)
    local sim, send = exchange.sim, exchange.send
    local peer = sim.players[tonumber(id)]
    if not nearby(sim.world, player, peer) then return send(player.id, "error far") end
    if not peer.number or exchange.sessions[peer.id] ~= peer then return send(player.id, "error offline") end
    if peer.economy and peer.economy.rest > 0 then return send(player.id, "error busy") end
    if player.invite or player.offer or peer.invite or peer.offer or player.contacts[peer.number] then
        return send(player.id, "error pending")
    end
    if exchange.phone then
        local err = exchange.phone:exchange(player, peer, false)
        if err then return send(player.id, "error " .. err) end
    end
    exchange.ticket = exchange.ticket + 1
    peer.ticket = exchange.phone and "0" .. exchange.ticket or player.number
    player.offer, player.expires, peer.invite = peer, sim.tick + 30 * 60, player
    send(player.id, "offered")
    send(peer.id, "invite " .. peer.ticket .. " " .. display(exchange, player))
end

local function connect(exchange, a, b, groups)
    a.contacts[b.number] = b
    exchange.send(a.id, ("contact %s %d %s"):format(b.number, b.id, display(exchange, b)))
    for _, id in ipairs(groups) do exchange.send(a.id, "inroom " .. id .. " " .. b.number) end
end

function Offers.reply(exchange, player, ticket, accepted)
    local sender, sim = player.invite, exchange.sim
    if not sender or sender.offer ~= player or player.ticket ~= ticket then return end
    if not accepted then return Offers.withdraw(exchange, sender, "declined") end
    if sim.players[sender.id] ~= sender then return Offers.withdraw(exchange, sender, "offline") end
    if sim.tick >= sender.expires then return Offers.withdraw(exchange, sender, "timeout") end
    if not nearby(sim.world, player, sender) then return Offers.withdraw(exchange, sender, "far") end
    local err, groups = nil, {}
    if exchange.phone then
        err, groups = exchange.phone:exchange(player, sender, true)
        if err then return Offers.withdraw(exchange, sender, err) end
    end
    clear(sender, player)
    connect(exchange, player, sender, groups)
    connect(exchange, sender, player, groups)
end

return Offers
