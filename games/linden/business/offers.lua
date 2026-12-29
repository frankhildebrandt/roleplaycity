local identity = require("games.linden.life.identity")
local Money = require("games.linden.economy.money")
local Rules = require("games.linden.business.rules")
local Accounts = require("games.linden.business.accounts")
local Offers = {}

local function job(book, orders, firm, offer, terms)
    local role, amount = terms:match("^(%a+) (%d+)$")
    offer.role, offer.amount = role, Money.read(amount)
    if not Rules.roles[role] or not offer.amount then return "invalid" end
    local peer = identity(offer.peer)
    if book:find(peer) and not firm.staff[peer] then return "employed" end
    if orders:offered(offer.peer) then return "pending" end
    if not firm.staff[peer] and not Accounts.vacancy(firm) then return "team" end
end

local function invoice(offer, terms)
    local amount, title = terms:match("^(%d+) (.+)$")
    offer.title, offer.amount = title, Money.read(amount)
    if not Rules.title(title) or not offer.amount then return "invalid" end
end

local function trade(orders, firm, offer, terms)
    local id, quantity, amount, slot = terms:match("^(%a+) (%d+) (%d+) (%d+)$")
    local count, cents = Rules.quantity(quantity), Money.read(amount)
    if not Rules.goods[id] or not count or not cents then return "invalid" end
    offer.good, offer.count, offer.amount, offer.wage = id, count, cents, 0
    if slot ~= "0" then
        local worker, contract = Accounts.employee(firm, slot)
        if not contract or contract.role ~= offer.kind then return "denied" end
        if not orders.online[worker] or orders.online[worker] == offer.peer then return "contact" end
        offer.worker, offer.wage = orders.online[worker], contract.wage
    end
    local reserved, stock = orders:reserved(offer.owner), firm.stock[id] or 0
    local units = (reserved[offer.kind][id] or 0) + count
    local cost = offer.wage
    if offer.kind == "buy" then
        if units + stock > Rules.capacity then return "capacity" end
        cost = cost + cents
    elseif units > stock then
        return "stock"
    end
    if firm.bank < reserved.bank + cost then return "funds" end
end

-- A quote binds the contact, the assigned person and their agreed rate until cancellation.
function Offers.send(book, orders, player, kind, number, terms)
    local firm = book.firms[identity(player)]
    if not firm then return "denied" end
    local peer = orders:contact(player, number)
    if not peer then return "contact" end
    if peer.economy.rest > 0 then return "busy" end
    local offer = {owner = player, peer = peer, firm = firm.name, kind = kind}
    local error
    if kind == "hire" then
        error = job(book, orders, firm, offer, terms)
    elseif kind == "bill" then
        error = invoice(offer, terms)
    else
        error = trade(orders, firm, offer, terms)
    end
    if error then return error end
    return orders:add(offer)
end

return Offers
