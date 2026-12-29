local identity = require("games.linden.life.identity")
local Money = require("games.linden.economy.money")
local Rules = require("games.linden.business.rules")
local Accounts = {}

function Accounts.employee(firm, slot)
    for id, job in pairs(firm.staff) do
        if tostring(job.slot) == slot then return id, job end
    end
end

function Accounts.vacancy(firm)
    for slot = 1, Rules.team do
        if not Accounts.employee(firm, tostring(slot)) then return slot end
    end
end

local function found(book, orders, player, name)
    if not Rules.title(name) then return "invalid" end
    if book:find(identity(player)) or orders:offered(player) then return "employed" end
    for _, firm in pairs(book.firms) do
        if Rules.key(firm.name) == Rules.key(name) then return "taken" end
    end
    book.firms[identity(player)] = {name = name, bank = 0, stock = {}, staff = {}}
    return book:save() and "founded" or "error"
end

local function endJob(book, orders, firm, owner, id)
    if not id then return "invalid" end
    firm.staff[id] = nil
    if not book:save() then return "error" end
    orders:detach(orders.online[owner], orders.online[id])
    return "ended"
end

local function funds(book, orders, player, firm, verb, amount)
    local cents = Money.read(amount)
    if not cents then return "invalid" end
    local e, status = book:account(player)
    if verb == "deposit" then
        status = Money.move(e, "bank", firm, "bank", cents)
    else
        if cents > firm.bank - orders:reserved(player).bank then return "funds" end
        status = Money.move(firm, "bank", e, "bank", cents)
    end
    if status ~= "paid" then return status end
    return book:save() and "paid" or "error"
end

local function goods(book, orders, player, firm, verb, id, quantity)
    local count = Rules.quantity(quantity)
    if not count or not Rules.goods[id] then return "invalid" end
    local reserved, stock = orders:reserved(player), firm.stock[id] or 0
    if verb == "take" then
        if stock - (reserved.sell[id] or 0) < count then return "stock" end
    elseif stock + (reserved.buy[id] or 0) + count > Rules.capacity then
        return "capacity"
    end
    local error = Rules.transfer(book:account(player), firm, id, count, verb == "store")
    if error then return error end
    return book:save() and "moved" or "error"
end

function Accounts.apply(book, orders, player, action)
    local name = action:match("^found (.+)$")
    if name then return found(book, orders, player, name) end
    local firm, job, owner = book:find(identity(player))
    if action == "resign" and job then return endJob(book, orders, firm, owner, identity(player)) end
    if not firm or job then return "denied" end
    if action == "close" then
        if next(firm.staff) or firm.bank > 0 or next(firm.stock) or orders:count(player) > 0 then return "active" end
        book.firms[owner] = nil
        return book:save() and "closed" or "error"
    end
    local verb, value = action:match("^(%a+) (%d+)$")
    if verb == "fire" then return endJob(book, orders, firm, owner, Accounts.employee(firm, value)) end
    if verb == "deposit" or verb == "withdraw" then return funds(book, orders, player, firm, verb, value) end
    local method, id, quantity = action:match("^(%a+) (%a+) (%d+)$")
    if method == "store" or method == "take" then return goods(book, orders, player, firm, method, id, quantity) end
    return "invalid"
end

return Accounts
