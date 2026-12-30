local nearby = require("games.linden.social.nearby")
local Text = require("games.linden.social.text")
local Calls = require("games.linden.social.calls")
local Ink = require("games.linden.tattoos.service")
local Economy = require("games.linden.economy.service")
local Whitelist = require("games.linden.klint.airport.whitelist")
local Combat = require("games.linden.combat")
local Exchange = {}
Exchange.__index = Exchange

function Exchange.new(sim, send)
    local self = setmetatable({sim = sim, send = send, calls = Calls.new(send), serial = 4100}, Exchange)
    if sim.game.id == "linden" then sim.world.exchange = self end
    return self
end

-- Phone numbers belong to a connection. A recycled ENet slot never inherits a conversation.
function Exchange:join(player)
    self.serial = self.serial + 1
    player.number, player.contacts = tostring(self.serial), {}
    player.credits, player.refill = 6, self.sim.tick
    self.send(player.id, "number " .. player.number)
    Ink.join(self, player)
    if self.sim.game.id == "linden" then Economy.join(self, player) end
end

local function withdraw(self, sender, recipient, reason)
    sender.offer, recipient.invite = nil, nil
    self.send(sender.id, "withdraw " .. reason)
    self.send(recipient.id, "withdraw " .. reason)
end

function Exchange:interrupt(player)
    self.calls:finish(player, "offline")
    if player.offer then withdraw(self, player, player.offer, "offline") end
    if player.invite then withdraw(self, player.invite, player, "offline") end
end

function Exchange:leave(player)
    Ink.leave(self, player)
    self:interrupt(player)
    for _, peer in pairs(player.contacts) do
        peer.contacts[player.number] = nil
        self.send(peer.id, "gone " .. player.number)
    end
end

function Exchange:offer(player, id)
    local peer = self.sim.players[tonumber(id)]
    if not nearby(self.sim.world, player, peer) then return self.send(player.id, "error far") end
    if peer.economy and peer.economy.rest > 0 then return self.send(player.id, "error busy") end
    if player.invite or player.offer or peer.invite or peer.offer or player.contacts[peer.number] then
        return self.send(player.id, "error pending")
    end
    player.offer, player.expires, peer.invite = peer, self.sim.tick + 30 * 60, player
    self.send(player.id, "offered")
    self.send(peer.id, "invite " .. player.number .. " " .. (player.characterName or player.name))
end

function Exchange:agree(player, number)
    local sender = player.invite
    if not sender or sender.number ~= number then return end
    if not nearby(self.sim.world, player, sender) then return withdraw(self, sender, player, "far") end
    sender.offer, player.invite = nil, nil
    local function connect(a, b)
        a.contacts[b.number] = b
        self.send(a.id, ("contact %s %d %s"):format(b.number, b.id, b.characterName or b.name))
    end
    connect(player, sender)
    connect(sender, player)
end

-- Send only to the two participants, including an authoritative echo to the author.
function Exchange:deliver(player, peer, payload)
    self.send(player.id, "post " .. peer.number .. " me " .. payload)
    self.send(peer.id, "post " .. player.number .. " them " .. payload)
end

-- Only acknowledge explicit locker use. A held key must not generate a stream of notices.
function Exchange:result(player, action, accepted)
    if action ~= "duty" and action ~= "vest" then return end
    if not accepted and self.sim.tick < (player.nextNotice or 0) then return end
    player.nextNotice = self.sim.tick + 60
    if accepted and require("games.linden.duty.kcpd").kit(player) then
        self.send(player.id, "kcpd " .. player.state.duty .. " " .. (player.state.vest or 0))
    else
        self.send(player.id, "duty " .. (accepted and (player.state.duty or 0) or "denied"))
    end
end

function Exchange:receive(player, data)
    if data:sub(1, 4) == "ink " then return Ink.change(self, player, data:sub(5)) end
    if player.economy and player.economy.rest > 0 then return end
    if data:sub(1, 5) == "econ " and self.sim.game.id == "linden" then
        return Economy.receive(self, player, data:sub(6))
    end
    if data:sub(1, 4) == "arm " and self.sim.game.id == "linden" then return Combat.receive(self, player, data:sub(5)) end
    if data == "roof" and self.sim.game.id == "linden" then
        return require("games.linden.replication.garage").toggle(self.sim.world, player, self.sim.tick)
    end
    local signal = data:match("^signal ([123])$")
    if signal and self.sim.game.id == "linden" then
        return require("games.linden.vehicles.blinkers").toggle(self.sim.world, player, tonumber(signal))
    end
    local device = data:match("^device ([012])$")
    if device then
        player.device = device ~= "0" and tonumber(device) or nil
        if not Calls.line(player) then player.state.device = player.device end
        return
    end
    local loud = data:match("^speaker ([01])$")
    if loud then return self.calls:loud(player, loud == "1") end
    local action, number = data:match("^(%a+) (%d+)$")
    if action == "hang" then return self.calls:hang(player, number) end
    if action == "pick" then return self.calls:accept(player, number) end
    if action == "decline" and player.invite and player.invite.number == number then
        return withdraw(self, player.invite, player, "declined")
    end
    if data == "cancel" and player.offer then return withdraw(self, player, player.offer, "cancelled") end
    if action == "agree" then return self:agree(player, number) end

    local dest, text = data:match("^text (%d+) (.+)$")
    local function reject(reason)
        local event = dest and "failed " .. dest .. " " or "error "
        self.send(player.id, event .. reason)
    end
    local tick = self.sim.tick
    player.credits = math.min(6, player.credits + (tick - player.refill) / 30)
    player.refill = tick
    if player.credits < 1 then return reject("wait") end
    player.credits = player.credits - 1
    if action == "offer" then return self:offer(player, number) end
    if not dest and action ~= "pin" and action ~= "call" then return end
    local peer = player.contacts[dest or number]
    if not peer then return reject("offline") end
    if dest then
        if not Text.valid(text) then return reject("invalid") end
        return self:deliver(player, peer, "text " .. Text.trim(text))
    elseif action == "pin" then
        local x, z = math.floor(player.x + 0.5), math.floor(player.z + 0.5)
        return self:deliver(player, peer, ("pin %d %d"):format(x, z))
    end
    if peer.economy and peer.economy.rest > 0 then return reject("busy") end
    self.calls:dial(player, peer, tick)
end

function Exchange:line(player)
    return Calls.line(player)
end

function Exchange:update()
    if self.sim.game.id == "linden" then Whitelist.update(self) end
    for _, player in pairs(self.sim.players) do
        Ink.update(self, player)
        if player.offer and self.sim.tick >= player.expires then withdraw(self, player, player.offer, "timeout") end
        local call = player.call
        if call and call.expires and self.sim.tick >= call.expires then self.calls:finish(player, "missed") end
    end
end

return Exchange
