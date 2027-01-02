-- Slipping somebody in front a single thing, without the table of a trade and hardly noticed by others. An offer names the
-- thing and the person and moves nothing. Only after they accepted, at the moment the hands meet, the server checks
-- everything again and books both figures together. Until then every end leaves the thing where it is, and both learn the
-- reason. A finished trade borrows the same movement.
local Codec = require("games.linden.economy.codec")
local Combat = require("games.linden.combat")
local Consume = require("games.linden.consume")
local Exhibits = require("games.linden.police.exhibits")
local Luggage = require("games.linden.economy.luggage")
local Reach = require("games.linden.handover.reach")
local Record = require("games.linden.economy.record")
local Transfer = require("games.linden.handover.transfer")
-- Seconds: an offer stays open, the hands meet after the consent, they are back again, and the pause before the next offer.
local Service = {wait = 15, contact = 0.9, length = 1.9, pause = 3}
Service.__index = Service
local right, left = Luggage.places.right, Luggage.places.left

function Service.new(exchange)
    return setmetatable({exchange = exchange, sim = exchange.sim, active = {}}, Service)
end

local function send(self, player, message)
    if self.sim.players[player.id] == player then self.exchange.send(player.id, "pass " .. message) end
end

local function finish(self, pair, reason)
    self.active[pair] = nil
    for _, player in ipairs({pair.from, pair.to}) do
        local s = player.state
        player.handover, s.pass, s.passLeft, s.passPeer, s.passGood, s.passed, s.passOpen = nil, nil, nil, nil, nil, nil, nil
        if not pair.booked then send(self, player, "end " .. reason) end
    end
end

-- Take the thing out of a draft of the giver. Returns their side, or nothing and the reason if it is not the same any more.
local function pack(self, pair)
    local draft = Record.copy(pair.from.economy)
    local _, thing = Transfer.find(draft, pair.key, pair.slot)
    if not thing or pair.mark and Codec.encode(thing) ~= pair.mark then return nil, "changed" end
    local serials = self.exchange.police.firearms:serials(pair.from, draft)
    local package = Transfer.take(draft, serials, pair.key, pair.slot, pair.count)
    if not package then return nil, "changed" end
    return {player = pair.from, draft = draft, packages = {package}}
end

local function able(self, player)
    return Reach.free(player) and player.economy.rest == 0 and not self.exchange.police:working(player)
end

-- What keeps the two from standing hand in hand right now.
local function hindered(self, pair, slack)
    local players = self.sim.players
    if players[pair.from.id] ~= pair.from or players[pair.to.id] ~= pair.to then return "offline" end
    if not Reach.to(self.sim.world, pair.from, pair.to, slack) then return "far" end
    if not pair.started and not (able(self, pair.from) and able(self, pair.to)) then return "busy" end
end

-- Whether a fall, a phone, cuffs or a shot came in between. The movement itself does not count.
local function broken(self, player)
    local pass = player.state.pass
    player.state.pass = nil
    local free = able(self, player) and not player.state.weapon
    player.state.pass = pass
    return not free
end

-- Nothing changes hands without the consent of the other one. To slip something unasked, accept the pair here instead.
local function ask(self, pair, title)
    send(self, pair.from, ("sent %d %d %s"):format(pair.to.id, Service.wait, title))
    send(self, pair.to, ("asked %d %d %s"):format(pair.from.id, Service.wait, title))
end

-- An offer names the person, the place of the thing and the units, zero for all of them.
local function offer(self, player, data)
    local id, key, slot, count = data:match("^offer (%d%d?%d?) ([%w_%-]+) ([1-9]%d?%d?) (%d%d?%d?)$")
    if not id then return "invalid" end
    if self.sim.tick < (player.nextHandover or 0) then return "wait" end
    local peer = self.sim.players[tonumber(id)]
    if not peer or not peer.created then return "offline" end
    if player.handover or peer.handover or player.trade or peer.trade then return "busy" end
    local pair = {from = player, to = peer, key = key, slot = tonumber(slot), count = tonumber(count)}
    local reason = hindered(self, pair)
    if reason then return reason end
    local side, changed = pack(self, pair)
    if not side then return changed end
    local _, thing, seen = Transfer.find(player.economy, key, pair.slot)
    pair.mark, pair.seen, pair.ends = Codec.encode(thing), seen, self.sim.tick + Service.wait * 60
    self.active[pair], player.handover, peer.handover = true, pair, pair
    player.nextHandover = self.sim.tick + Service.pause * 60
    ask(self, pair, Exhibits.title(side.packages[1]))
end

-- The hand that already holds the thing, otherwise a free one, the right one first.
local function lefthanded(player, pair)
    local slots = player.economy.worn.slots
    if player == pair.from and pair.key == "worn" and (pair.slot == left or pair.slot == right) then return pair.slot == left end
    return slots[right] ~= nil and slots[left] == nil
end

-- Turn to each other, unless a seat decides where somebody looks. What was in a pocket or a bag stays a neutral parcel.
local function reach(self, pair, player, peer, role)
    Combat.holster(player)
    Consume.stop(self.exchange, player)
    local s = player.state
    if not s.sitting then player.yaw = math.atan2(player.x - peer.x, player.z - peer.z) end
    s.pass, s.passPeer, s.passLeft, s.passed = role, peer.id, lefthanded(player, pair) or nil, nil
    s.passGood, s.passOpen = pair.seen and pair.good or nil, pair.booked
end

local function begin(self, pair)
    pair.started, self.active[pair] = self.sim.tick, true
    reach(self, pair, pair.from, pair.to, 1)
    reach(self, pair, pair.to, pair.from, 2)
end

-- Only the movement of what two people have already exchanged. "good" is a thing that everybody saw before.
function Service:show(from, to, good)
    local pair = {from = from, to = to, booked = true, good = good, seen = good ~= nil}
    from.handover, to.handover = pair, pair
    begin(self, pair)
end

local function accept(self, pair)
    local reason, side = hindered(self, pair), nil
    if not reason then side, reason = pack(self, pair) end
    if side and not Transfer.try(side, Transfer.open(pair.to)) then reason = "full" end
    if reason then return finish(self, pair, reason) end
    pair.good = side.packages[1].good
    begin(self, pair)
    send(self, pair.from, "begin")
    send(self, pair.to, "begin")
end

-- The hands meet. Everything that may have changed since the consent counts again.
local function meet(self, pair)
    if not pair.booked then
        local side, changed = pack(self, pair)
        if not side then return changed end
        local reason = Transfer.book(self.exchange, side, Transfer.open(pair.to))
        if reason then return reason end
    end
    pair.passed, pair.from.state.passed, pair.to.state.passed = true, true, true
end

local function advance(self, pair)
    local elapsed = (self.sim.tick - pair.started) / 60
    if pair.passed then
        if elapsed >= Service.length then finish(self, pair, "done") end
        return
    end
    local reason = hindered(self, pair, Reach.slack)
        or (broken(self, pair.from) or broken(self, pair.to)) and "busy"
        or elapsed >= Service.contact and meet(self, pair)
    if reason then finish(self, pair, reason) end
end

function Service:update()
    for pair in pairs(self.active) do
        if pair.started then advance(self, pair)
        elseif self.sim.tick >= pair.ends then finish(self, pair, "timeout")
        elseif not Reach.to(self.sim.world, pair.from, pair.to, Reach.slack) then finish(self, pair, "far") end
    end
end

-- Whoever leaves ("offline") or collapses ("busy") ends a handover. After the hands met only the movement is missing.
function Service:interrupt(player, reason)
    local pair = player.handover
    if pair then finish(self, pair, pair.passed and "done" or reason) end
end

-- Both may break off until the hands have met.
function Service:cancel(player)
    local pair = player.handover
    if not pair or pair.passed then return false end
    finish(self, pair, "cancelled")
    return true
end

function Service:receive(player, data)
    if self.sim.players[player.id] ~= player or not player.created then return end
    local pair = player.handover
    if data == "cancel" then return self:cancel(player) end
    if data == "accept" or data == "decline" then
        if not pair or pair.to ~= player or pair.started then return end
        if data == "accept" then return accept(self, pair) end
        return finish(self, pair, "declined")
    end
    local reason = offer(self, player, data)
    if reason then send(self, player, "refused " .. reason) end
end

return Service
