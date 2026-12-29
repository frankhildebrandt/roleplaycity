local Money = require("games.linden.economy.money")
local Text = require("games.linden.social.text")
local Rules = require("games.linden.business.rules")
local notices = require("games.linden.business.notices")
local Inbox = {}
Inbox.__index = Inbox

function Inbox.new()
    return setmetatable({}, Inbox)
end

local function person(name)
    return name and #name <= 64 and Text.valid(name)
end

local function order(state, line)
    local id, side, kind, accepted, responsible, count, amount, subject, name, peer, worker =
        line:match("^order (%d+) (%a+) (%a+) ([01]) ([01]) (%d+) (%d+) ([^\t]+)\t([^\t]+)\t([^\t]+)\t(.+)$")
    if not id or #id > 12 or not Rules.title(name) or not person(peer) or not person(worker)
        or (side ~= "peer" and side ~= "owner" and side ~= "worker") then return end
    amount, count = Money.read(amount), Rules.quantity(count)
    if not amount or not count or #state.orders >= Rules.orders then return end
    if Rules.roles[kind] then
        if not Rules.goods[subject] then return end
    elseif kind == "hire" then
        if not Rules.roles[subject] then return end
    elseif kind ~= "bill" or not Rules.title(subject) then return end
    state.orders[#state.orders+1] = {
        id = id, kind = kind, side = side, accepted = accepted == "1", count = count,
        responsible = responsible == "1", amount = amount, subject = subject, firm = name, person = peer, worker = worker,
    }
    return true
end

local function read(state, line)
    local balance, held, name = line:match("^firm (%d+) (%d+) (.+)$")
    if name and not state.firm and not state.job then
        balance, held = tonumber(balance), tonumber(held)
        if not Money.valid(balance) or held > balance or not Rules.title(name) then return end
        state.firm = {name = name, bank = balance, held = held, staff = {}, stock = {}}
        return true
    end
    local role, wage, title = line:match("^job (%a+) (%d+) (.+)$")
    if title and not state.firm and not state.job then
        if not Rules.roles[role] or not Money.read(wage) or not Rules.title(title) then return end
        state.job = {name = title, role = role, wage = tonumber(wage)}
        return true
    end
    if line:sub(1, 6) == "order " then return order(state, line) end
    if not state.firm then return end
    local id, count, buy, sell, carried = line:match("^stock (%a+) (%d+) (%d+) (%d+) (%d+)$")
    if Rules.goods[id] then
        count, buy, sell, carried = tonumber(count), tonumber(buy), tonumber(sell), tonumber(carried)
        if count + buy > Rules.capacity or sell > count or carried > 16 then return end
        state.firm.stock[id] = {count = count, buy = buy, sell = sell, carried = carried}
        return true
    end
    local slot, task, pay, online, employee = line:match("^staff (%d+) (%a+) (%d+) ([01]) (.+)$")
    slot = tonumber(slot)
    if Rules.integer(slot, Rules.team) and Rules.roles[task] and Money.read(pay) and person(employee) then
        state.firm.staff[slot] = {name = employee, role = task, wage = tonumber(pay), online = online == "1"}
        return true
    end
end

-- Only replace the visible page after the entire private response has been decoded.
function Inbox:receive(data)
    if data == "unavailable" or data == "busy" then
        if data == "unavailable" then self.state = nil end
        self.status, self.pending = data, nil
        return
    end
    if type(data) ~= "string" or #data > 8192 then return end
    local lines = data:gmatch("[^\n]+")
    local event, ticket, status, bank = (lines() or ""):match("^(%a+) (%d+%-%d+%-%d+) (%a+) (%d+)$")
    if event ~= "reply" and event ~= "notice" or #ticket > 48 or not Money.valid(tonumber(bank))
        or status ~= "ready" and not notices[status] then return end
    local state = {ticket = ticket, bank = tonumber(bank), orders = {}}
    for line in lines do if not read(state, line) then return end end
    if state.firm then
        for _, id in ipairs(Rules.goods) do if not state.firm.stock[id] then return end end
    end
    table.sort(state.orders, function(a, b) return tonumber(a.id) > tonumber(b.id) end)
    self.state, self.status = state, status
    if event == "notice" then return notices[status] end
    self.pending = nil
end

return Inbox
