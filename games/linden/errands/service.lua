-- Deliveries for everybody, without a job. The board hands out real parcels and whoever brings one to its recipient gets
-- the money in cash. The orders only live here: "open" holds them by the name of their parcel. Any other parcel is void and
-- disappears, so nothing is left behind by a restart, a lost connection or somebody who gave up.
local Actions = require("games.linden.economy.actions")
local Airfield = require("games.linden.klint.airport.airfield")
local Bags = require("games.linden.economy.bags")
local Board = require("games.linden.errands.board")
local Carried = require("games.linden.economy.carried")
local Economy = require("games.linden.economy.service")
local Flows = require("games.linden.treasury.flows")
local Goals = require("games.linden.errands.goals")
local Money = require("games.linden.economy.money")
local Offers = require("games.linden.errands.offers")
local Parcels = require("games.linden.errands.parcels")
local Record = require("games.linden.economy.record")
local Terms = require("games.linden.errands.terms")
-- "near" is how close to the board newcomers hear of it, in metres. That covers the forecourt. "pause" lies between two
-- announcements at the same station.
local Errands = {near = 30, ticks = Terms.time * 60, pause = 300 * 60}
Errands.__index = Errands

function Errands.new(exchange)
    local self = setmetatable({
        exchange = exchange, open = {}, taken = {}, served = {}, announced = {}, told = {}, round = 0,
    }, Errands)
    self.void = function(key) return not self.open[key] end
    return self
end

-- The parcels somebody took lately. They count by the account, also after a new connection or with another figure.
local function taken(self, player)
    local list, tick = {}, self.exchange.sim.tick
    for _, order in ipairs(self.taken[player.account] or {}) do
        if order.ends > tick then list[#list + 1] = order end
    end
    self.taken[player.account] = #list > 0 and list or nil
    return list
end

local function tell(self, player, message)
    self.exchange.send(player.id, "errand " .. message)
end

-- What somebody sees on the board. The server keeps it, because only these recipients can be chosen.
local function show(self, player)
    local rows = Offers.list(self.exchange, player, self.served)
    player.offered = {}
    for _, row in ipairs(rows) do player.offered[row:match("%l+")] = true end
    tell(self, player, ("offers %d %s"):format(math.max(0, Terms.most - #taken(self, player)), table.concat(rows, " ")))
end

-- The parcels with an order on a person, by name, and the different recipients.
local function load(self, player)
    local orders, goals, seen = {}, {}, {}
    Parcels.each(player.economy, function(key)
        local order = self.open[key]
        if not order then return end
        orders[key] = order
        if not seen[order.goal] then goals[#goals + 1], seen[order.goal] = order.goal, true end
    end)
    return orders, goals
end

-- Drop what is void from a person and tell them what they carry. Every booking leaves a new table behind, so somebody
-- without news costs nothing.
function Errands:check(player)
    if player.parcels == player.economy and player.round == self.round then return end
    local void = false
    Parcels.each(player.economy, function(key) void = void or self.void(key) end, true)
    if void then
        local draft = Record.copy(player.economy)
        local count = Parcels.strip(draft, self.void)
        if not Economy.book(self.exchange, player, draft) then return end
        tell(self, player, "void " .. count)
    end
    player.parcels, player.round = player.economy, self.round
    local names = {}
    for key, order in pairs(load(self, player)) do names[#names + 1] = order.goal.id .. ":" .. key end
    table.sort(names)
    local list = table.concat(names, " ")
    if list ~= (player.carrying or "") then tell(self, player, "carry " .. list) end
    player.carrying = list
end

-- People on duty at the recipient hear that somebody is on the way to them, but not for every parcel again.
local function announce(self, player, goal)
    local tick = self.exchange.sim.tick
    if tick < (self.announced[goal.id] or 0) then return end
    for _, other in ipairs(Offers.crew(self.exchange.sim, goal, player)) do
        tell(self, other, "coming " .. goal.id)
        self.announced[goal.id] = tick + Errands.pause
    end
end

-- A phone call does not get in the way, so two people can talk while they deliver.
local verbs = {}

function verbs.look(self, player)
    if not Board.at(player) then return "far" end
    show(self, player)
end

function verbs.take(self, player, id)
    local goal = type(Goals[id]) == "table" and Goals[id]
    if not goal then return "invalid" end
    if not Board.at(player) then return "far" end
    if Actions.busy(player) then return "busy" end
    local offered = player.offered and player.offered[id]
    if not offered or Goals.closed(self.exchange.sim.world, goal) then
        show(self, player)
        return offered and "closed" or "gone"
    end
    local list = taken(self, player)
    if #list >= Terms.most then return "quota" end
    local draft, parcel = Record.copy(player.economy), Bags.new(Parcels.id)
    if not Carried.wear(draft, parcel) and not Carried.store(draft, parcel) then return "hands" end
    local order = {goal = goal, taker = player.name, ends = self.exchange.sim.tick + Errands.ticks}
    self.open[parcel.key] = order
    if not Economy.book(self.exchange, player, draft) then
        self.open[parcel.key] = nil
        return "error"
    end
    list[#list + 1] = order
    self.taken[player.account] = list
    self:check(player)
    tell(self, player, "taken " .. goal.id)
    show(self, player)
    announce(self, player, goal)
end

-- Hand over everything for the recipient somebody stands in front of. The parcels leave and the money comes in one booking,
-- and the orders end with it, so nobody is ever paid twice. It does not matter who took them from the board.
function verbs.deliver(self, player)
    if Actions.busy(player) then return "busy" end
    local orders, goals = load(self, player)
    local goal = Goals.at(self.exchange.sim.world, player, goals)
    if not goal then return "recipient" end
    local draft = Record.copy(player.economy)
    local count = Parcels.strip(draft, function(key) return orders[key] and orders[key].goal == goal end)
    Flows.change(draft, "cash", count * Terms.pay, "parcels")
    if draft.cash > Money.limit then return "limit" end
    if not Economy.book(self.exchange, player, draft) then return "error" end
    for key, order in pairs(orders) do
        if order.goal == goal then self.open[key] = nil end
    end
    self.served[goal.id] = self.exchange.sim.tick
    self:check(player)
    tell(self, player, ("paid %s %d %d"):format(goal.id, count, count * Terms.pay))
end

-- Bring parcels back to the board. They pay nothing and no longer count for whoever took them.
function verbs.back(self, player)
    if not Board.at(player) then return "far" end
    if Actions.busy(player) then return "busy" end
    local orders = load(self, player)
    if not next(orders) then return "missing" end
    local draft = Record.copy(player.economy)
    Parcels.strip(draft, function(key) return orders[key] end)
    if not Economy.book(self.exchange, player, draft) then return "error" end
    for key, order in pairs(orders) do self.open[key], order.ends = nil, 0 end
    self:check(player)
    show(self, player)
end

-- Returns a reason if a request is refused.
function Errands:receive(player, data)
    local verb, detail = data:match("^(%l+) ?(%l*)$")
    if not verbs[verb] then return "invalid" end
    return verbs[verb](self, player, detail)
end

-- Somebody without a job who leaves the terminal hears once where the work is.
local function invite(self, player)
    if player.rank or player.guest or self.told[player.name] or (player.state.floor or 0) ~= 0 then return end
    if Airfield.contains(player.x, player.z) then return end
    if (player.x - Board.x)^2 + (player.z - Board.z)^2 > Errands.near^2 then return end
    self.told[player.name] = true
    tell(self, player, "invite")
end

function Errands:update()
    local tick, over = self.exchange.sim.tick, false
    for key, order in pairs(self.open) do
        if tick >= order.ends then self.open[key], over = nil, true end
    end
    if over then self.round = self.round + 1 end
    if over or tick % 600 == 0 then self.exchange.ground:tidy() end
    for _, player in pairs(self.exchange.sim.players) do
        if player.created then
            self:check(player)
            invite(self, player)
        end
    end
end

-- The way is the work: nobody is carried across the island with a parcel. Says so and returns true in that case. A void
-- parcel that could not be cleared away yet holds nobody.
function Errands.holds(world, player)
    local exchange = world.exchange
    if not exchange or not exchange.errands or not player.economy or not next((load(exchange.errands, player))) then return false end
    tell(exchange.errands, player, "refused travel")
    return true
end

return Errands
