-- A trade between two people in front of each other. After the consent both lay things, parts of stacks, bags and cash on a
-- common table and take them back. Every change gives the table a new number and lifts both confirmations. The server books
-- exactly the table that both have confirmed, and only if both records can be written together. Every other end leaves
-- everything where it is.
local Money = require("games.linden.economy.money")
local Reach = require("games.linden.handover.reach")
local Side = require("games.linden.trade.side")
local Transfer = require("games.linden.handover.transfer")
local Wire = require("games.linden.records.wire")
-- Seconds: a request stays open, a changed table rests before anybody can confirm it, and the pause before the next request.
local Service = {wait = 20, settle = 1, pause = 3, burst = 8, refill = 8}
Service.__index = Service

function Service.new(exchange)
    return setmetatable({exchange = exchange, sim = exchange.sim, active = {}}, Service)
end

local function send(self, player, message)
    if self.sim.players[player.id] == player then self.exchange.send(player.id, "trade " .. message) end
end

local function both(self, trade, message)
    send(self, trade.from, message)
    send(self, trade.to, message)
end

local function finish(self, trade, reason)
    self.active[trade], trade.from.trade, trade.to.trade = nil, nil, nil
    both(self, trade, "end " .. reason)
end

local function other(trade, player)
    return trade.sides[player == trade.from and trade.to or trade.from]
end

local function bit(value) return value and 1 or 0 end

-- Both sides as this person sees them. Only the own rows say where a thing comes from.
local function describe(trade, player)
    local mine, theirs = trade.sides[player], other(trade, player)
    local rows = {("table %d %d %d %d %d"):format(trade.stamp, bit(mine.ready), bit(theirs.ready), mine.cash, theirs.cash)}
    for _, row in ipairs(mine.rows) do rows[#rows + 1] = Wire.row("mine", row.good, row.count or 1, row.title, row.key, row.slot) end
    for _, row in ipairs(theirs.rows) do rows[#rows + 1] = Wire.row("theirs", row.good, row.count or 1, row.title) end
    return table.concat(rows, "\n")
end

local function show(self, trade)
    send(self, trade.from, describe(trade, trade.from))
    send(self, trade.to, describe(trade, trade.to))
end

-- Another table needs two new confirmations.
local function changed(self, trade)
    trade.stamp, trade.changed = trade.stamp + 1, self.sim.tick
    trade.sides[trade.from].ready, trade.sides[trade.to].ready = false, false
    show(self, trade)
end

local function able(self, player)
    return Reach.free(player) and player.economy.rest == 0 and not self.exchange.police:working(player)
end

local function ask(self, player, id)
    if self.sim.tick < (player.nextTrade or 0) then return "wait" end
    local peer = self.sim.players[tonumber(id)]
    if not peer or not peer.created then return "offline" end
    if player.trade or peer.trade or player.handover or peer.handover then return "busy" end
    if not Reach.to(self.sim.world, player, peer) then return "far" end
    if not able(self, player) or not able(self, peer) then return "busy" end
    local trade = {from = player, to = peer, ends = self.sim.tick + Service.wait * 60}
    self.active[trade], player.trade, peer.trade = true, trade, trade
    player.nextTrade = self.sim.tick + Service.pause * 60
    send(self, player, ("sent %d %d"):format(peer.id, Service.wait))
    send(self, peer, ("asked %d %d"):format(player.id, Service.wait))
end

local function open(self, trade)
    if not able(self, trade.from) or not able(self, trade.to) then return finish(self, trade, "busy") end
    local firearms = self.exchange.police.firearms
    trade.sides = {[trade.from] = Side.new(trade.from, firearms), [trade.to] = Side.new(trade.to, firearms)}
    trade.stamp = 0
    send(self, trade.from, "open " .. trade.to.id)
    send(self, trade.to, "open " .. trade.from.id)
    changed(self, trade)
end

-- Everybody around sees two people exchange something, but nothing that was in a pocket.
local function display(self, trade)
    local from, to = trade.from, trade.to
    if trade.sides[from]:empty() then from, to = to, from end
    self.exchange.handover:show(from, to, trade.sides[from]:open())
end

-- Whoever walks away, falls or gets cuffed closes the table without a booking.
local function broken(self, trade)
    if not Reach.to(self.sim.world, trade.from, trade.to, Reach.slack) then return "far" end
    if Reach.stuck(trade.from) or Reach.stuck(trade.to) then return "busy" end
    if not trade.sides and self.sim.tick >= trade.ends then return "timeout" end
end

local function book(self, trade)
    local hindrance = broken(self, trade)
    if hindrance then return finish(self, trade, hindrance) end
    local one, two = trade.sides[trade.from]:pack(), trade.sides[trade.to]:pack()
    if not one or not two then return changed(self, trade) end
    local reason, whose = Transfer.book(self.exchange, one, two)
    if reason then
        changed(self, trade)
        return both(self, trade, ("failed %s %d"):format(reason, whose and whose.id or 0))
    end
    finish(self, trade, "done")
    display(self, trade)
end

-- Every one of these gets the service, the trade, the person and the rest of the request, and returns the reason if it is
-- refused.
local verbs = {}

function verbs.put(self, trade, player, data)
    local key, slot, count = data:match("^([%w_%-]+) ([1-9]%d?%d?) (%d%d?%d?)$")
    if not key then return "invalid" end
    local reason = trade.sides[player]:put(key, tonumber(slot), tonumber(count))
    if reason then return reason end
    changed(self, trade)
end

function verbs.drop(self, trade, player, data)
    local key, slot = data:match("^([%w_%-]+) ([1-9]%d?%d?)$")
    if not key then return "invalid" end
    local reason = trade.sides[player]:drop(key, tonumber(slot))
    if reason then return reason end
    changed(self, trade)
end

-- Zero takes the cash back.
function verbs.cash(self, trade, player, data)
    local cents = data == "0" and 0 or Money.read(data)
    if not cents then return "invalid" end
    local reason = trade.sides[player]:pay(cents)
    if reason then return reason end
    changed(self, trade)
end

-- The number names the table somebody has in front of them. A table that has just changed has to rest, so nobody confirms
-- what they could not read.
function verbs.confirm(self, trade, player, data)
    if data ~= tostring(trade.stamp) then return "changed" end
    local mine, theirs = trade.sides[player], other(trade, player)
    if mine.ready then return end
    if mine:empty() and theirs:empty() then return "empty" end
    if self.sim.tick < trade.changed + Service.settle * 60 then return "wait" end
    if mine:review() or theirs:review() then return changed(self, trade) end
    mine.ready = true
    if theirs.ready then return book(self, trade) end
    show(self, trade)
end

function verbs.revoke(self, trade, player)
    if not trade.sides[player].ready then return end
    trade.sides[player].ready = false
    show(self, trade)
end

local function afford(self, player)
    local tick = self.sim.tick
    local credits = math.min(Service.burst, (player.tableCredits or Service.burst) + (tick - (player.tableTick or tick)) * Service.refill / 60)
    player.tableTick, player.tableCredits = tick, credits >= 1 and credits - 1 or credits
    return credits >= 1
end

local function answer(self, trade, player, verb)
    if trade.to ~= player then return end
    if verb == "accept" then return open(self, trade) end
    if verb == "decline" then return finish(self, trade, "declined") end
end

local function handle(self, player, verb, data)
    if verb == "ask" then return ask(self, player, data) end
    local trade = player.trade
    if not trade then return end
    if not trade.sides then return answer(self, trade, player, verb) end
    if verbs[verb] then return verbs[verb](self, trade, player, data) end
end

function Service:receive(player, data)
    if self.sim.players[player.id] ~= player or not player.created then return end
    if data == "close" then return player.trade and finish(self, player.trade, "closed") end
    local reason = "wait"
    if afford(self, player) then reason = handle(self, player, data:match("^(%l+) ?(.*)$")) end
    if reason then send(self, player, "refused " .. reason) end
end

function Service:update()
    for trade in pairs(self.active) do
        local reason = broken(self, trade)
        if reason then finish(self, trade, reason)
        elseif trade.sides then
            local first, second = trade.sides[trade.from]:review(), trade.sides[trade.to]:review()
            if first or second then changed(self, trade) end
        end
    end
end

-- Whoever leaves ("offline") or collapses ("busy") closes the table.
function Service:interrupt(player, reason)
    if player.trade then finish(self, player.trade, reason) end
end

return Service
