local Archive = require("engine.archive")
local identity = require("games.linden.life.identity")
local Actions = require("games.linden.economy.actions")
local Accounts = require("games.linden.business.accounts")
local Ledger = require("games.linden.business.ledger")
local Orders = require("games.linden.business.orders")
local Offers = require("games.linden.business.offers")
local settle = require("games.linden.business.settle")
local snapshot = require("games.linden.business.snapshot")
local Service = {}
Service.__index = Service
local serial = math.floor((clock and clock.unix and clock.unix() or os.time()) * 1000000)

function Service.new(exchange)
    local sim = exchange.sim
    return setmetatable({
        sim = sim, send = exchange.send, archive = Archive.new(sim, "business"),
        orders = Orders.new(sim), sessions = {},
    }, Service)
end

-- Bind the view to the process, journal and private balance, including past a lost reply.
function Service:reply(book, player, status, event)
    local session = self.sessions[player]
    if not session or self.sim.players[player.id] ~= player then return end
    if not book then
        session.ticket = nil
        return self.send(player.id, "business unavailable")
    end
    serial = serial + 1
    session.revision = player.economy.revision
    session.ticket = ("%d-%.0f-%d"):format(book.data.sequence, serial, session.revision)
    self.send(player.id, "business " .. snapshot(book, self.orders, player, session.ticket, status, event))
end

function Service:flush(book, actor)
    for player, status in pairs(self.orders.notices) do
        if player ~= actor then self:reply(book, player, status, "notice") end
    end
    self.orders.notices = {}
end

-- Retry a failed generation change before admitting the replacement to any business operation.
function Service:open(player)
    local book = Ledger.open(self.archive)
    local session = self.sessions[player]
    if book and session.reset then
        local affected = book:reset(player)
        if not affected then return end
        session.reset = nil
        for id in pairs(affected) do
            local peer = self.orders.online[id]
            if peer then self.orders.notices[peer] = "ended" end
        end
    end
    if book then self.orders.online[identity(player)] = player end
    return book
end

local function presence(self, book, player)
    if not book then return end
    local _, job, owner = book:find(identity(player))
    local employer = job and self.orders.online[owner]
    if employer and not self.orders.notices[employer] then self.orders.notices[employer] = "ready" end
end

function Service:join(player)
    if not player.created or self.orders.online[identity(player)] then return end
    self.sessions[player] = {reset = player.resetUsed, credits = 6, tick = self.sim.tick}
    local book = self:open(player)
    presence(self, book, player)
    self:flush(book)
end

function Service:leave(player)
    if not self.sessions[player] then return end
    self.sessions[player] = nil
    self.orders:leave(player)
    local book = Ledger.open(self.archive)
    presence(self, book, player)
    self:flush(book)
end

function Service:update(tick)
    self.orders:expire(tick or self.sim.tick)
    if next(self.orders.notices) then self:flush(Ledger.open(self.archive)) end
end

local function request(book, orders, player, session, data)
    if data == "view" then return "ready" end
    if #data > 144 then return "invalid" end
    local ticket, action = data:match("^(%d+%-%d+%-%d+) (.+)$")
    if not ticket or ticket ~= session.ticket or session.revision ~= player.economy.revision then return "changed" end
    if Actions.busy(player) then return "busy" end
    local verb, id = action:match("^(%a+) (%d+)$")
    if verb == "accept" or verb == "cancel" or verb == "deliver" then
        return settle(book, orders, player, verb, id)
    end
    local kind, number, terms = action:match("^(%a+) (%d+) (.+)$")
    if kind == "hire" or kind == "bill" or kind == "buy" or kind == "sell" then
        return Offers.send(book, orders, player, kind, number, terms)
    end
    return Accounts.apply(book, orders, player, action)
end

function Service:receive(player, data)
    local session, tick = self.sessions[player], self.sim.tick
    if not session or not player.created or self.sim.players[player.id] ~= player then return end
    if player.economy.rest > 0 or type(data) ~= "string" then return end
    session.credits = math.min(6, session.credits + (tick - session.tick) / 12)
    session.tick = tick
    if session.credits < 1 then
        if tick >= (session.warning or 0) then
            self.send(player.id, "business busy")
            session.warning = tick + 30
        end
        return
    end
    session.credits = session.credits - 1
    self.orders:expire(tick)
    local book = self:open(player)
    local status = book and request(book, self.orders, player, session, data)
    if book and not book.committed and (#book.changes > 0 or status == "error") then
        book = Ledger.open(self.archive)
    end
    self:flush(book, player)
    self:reply(book, player, status, "reply")
end

return Service
