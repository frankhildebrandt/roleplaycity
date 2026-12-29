local Offers = require("games.linden.social.offers")
local Text = require("games.linden.social.text")
local Rules = require("games.linden.social.phone.rules")
local Calls = require("games.linden.social.calls")
local Ink = require("games.linden.tattoos.service")
local Economy = require("games.linden.economy.service")
local Life = require("games.linden.life")
local Exchange = {}
Exchange.__index = Exchange

function Exchange.new(sim, send)
    local self = setmetatable({sim = sim, send = send, calls = Calls.new(send), serial = 4100,
        ticket = 0, sessions = {}}, Exchange)
    if sim.game.id == "linden" then sim.world.exchange = self end
    if sim.profiles then self.phone = require("games.linden.social.phone").new(self) end
    Life.install(self)
    return self
end

-- Only a completed profile gets a subscription. Unmanaged sessions keep connection-local numbers.
function Exchange:join(player)
    if self.sim.players[player.id] ~= player then return end
    if self.sessions[player.id] == player then return player.number end
    self.sessions[player.id] = player
    player.number, player.contacts = nil, {}
    player.credits, player.refill = 6, self.sim.tick
    if self.phone then
        self.phone:join(player)
    else
        self.serial = self.serial + 1
        player.number = tostring(self.serial)
        self.send(player.id, "number " .. player.number)
    end
    Ink.join(self, player)
    if self.sim.game.id == "linden" then Economy.join(self, player) end
    Life.event(self, "join", player)
    return player.number
end

function Exchange:interrupt(player)
    self.calls:finish(player, "offline")
    Offers.withdraw(self, player.invite or player, "offline")
end

function Exchange:leave(player)
    if self.sim.players[player.id] ~= player or self.sessions[player.id] ~= player then return end
    self.sessions[player.id] = nil
    Life.event(self, "leave", player)
    Ink.leave(self, player)
    self:interrupt(player)
    if self.phone then self.phone:leave(player) end
    for _, peer in pairs(player.contacts or {}) do
        if self.sim.players[peer.id] == peer and peer.contacts[player.number] == player then
            peer.contacts[player.number] = nil
            self.send(peer.id, "gone " .. player.number)
        end
    end
    player.contacts = {}
end

-- Send only to the two participants, including an authoritative echo to the author.
function Exchange:deliver(player, peer, payload)
    self.send(player.id, "post " .. peer.number .. " me " .. payload)
    self.send(peer.id, "post " .. player.number .. " them " .. payload)
end

-- Only acknowledge explicit locker use. A held key must not generate a stream of notices.
function Exchange:result(player, action, accepted)
    if action ~= "duty" or (not accepted and self.sim.tick < (player.nextNotice or 0)) then return end
    player.nextNotice = self.sim.tick + 60
    self.send(player.id, "duty " .. (accepted and (player.state.duty or 0) or "denied"))
end

function Exchange:receive(player, data)
    if self.sim.players[player.id] ~= player or self.sessions[player.id] ~= player then return end
    if data:sub(1, 4) == "ink " then return Ink.change(self, player, data:sub(5)) end
    if player.economy and player.economy.rest > 0 then return end
    if Life.request(self, player, data) then return end
    if data:sub(1, 5) == "econ " and self.sim.game.id == "linden" then
        return Economy.receive(self, player, data:sub(6))
    end
    if data == "roof" and self.sim.game.id == "linden" then
        return require("games.linden.replication.garage").toggle(self.sim.world, player, self.sim.tick)
    end
    local device = data:match("^device ([012])$")
    if device then
        player.device = device ~= "0" and tonumber(device) or nil
        if not Calls.line(player) then player.state.device = player.device end
        return
    end
    if not player.number then return self.send(player.id, "error storage") end
    local action, number = data:match("^(%a+) (%d+)$")
    if action == "hang" then return self.calls:hang(player, number) end
    if action == "pick" then return self.calls:accept(player, number) end
    if action == "agree" or action == "decline" then
        return Offers.reply(self, player, number, action == "agree")
    end
    if data == "cancel" then return Offers.withdraw(self, player, "cancelled") end

    local dest, text = data:match("^text (g?%d+) (.*)$")
    local function reject(reason)
        local event = dest and "failed " .. dest .. " " or "error "
        self.send(player.id, event .. reason)
    end
    local tick = self.sim.tick
    local reading = self.phone and data:sub(1,5) == "seen "
    local cost = reading and 0.1 or 1
    player.credits = math.min(6, player.credits + (tick - player.refill) / 30)
    player.refill = tick
    if player.credits < cost then return reject("wait") end
    player.credits = player.credits - cost
    if action == "offer" then return Offers.send(self, player, number) end
    if dest and self.phone then
        if not (Rules.number(dest) or Rules.group(dest)) or not Text.valid(text) then return reject("invalid") end
        local err = self.phone:text(player, dest, Text.trim(text))
        if err then reject(err) end
        return
    end
    if not dest and action ~= "pin" and action ~= "call" then
        if self.phone then
            local err = self.phone:command(player, data)
            if err then reject(err) end
        end
        return
    end
    local peer = player.contacts[dest or number]
    if not peer or self.sim.players[peer.id] ~= peer or peer.contacts[player.number] ~= player then
        return reject("offline")
    end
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
    local key, id = Calls.line(player)
    local peer = self.sim.players[id]
    if key and peer and peer.call == player.call and self.sim.players[player.id] == player then return key, id end
end

function Exchange:update()
    Life.event(self, "update", self.sim.tick)
    for _, player in pairs(self.sim.players) do
        Ink.update(self, player)
        if self.phone then self.phone:update(player) end
        if player.offer and self.sim.tick >= player.expires then Offers.withdraw(self, player, "timeout") end
        local call = player.call
        if call and call.expires and self.sim.tick >= call.expires then self.calls:finish(player, "missed") end
    end
end

return Exchange
