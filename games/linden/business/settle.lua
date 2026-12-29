local identity = require("games.linden.life.identity")
local nearby = require("games.linden.social.nearby")
local Actions = require("games.linden.economy.actions")
local Money = require("games.linden.economy.money")
local Accounts = require("games.linden.business.accounts")
local Rules = require("games.linden.business.rules")

local function sign(book, orders, firm, offer)
    local peer = identity(offer.peer)
    local job = firm.staff[peer]
    if not job and book:find(peer) then return "employed" end
    local slot = job and job.slot or Accounts.vacancy(firm)
    if not slot then return "team" end
    firm.staff[peer] = {slot = slot, role = offer.role, wage = offer.amount, name = offer.peer.characterName}
    if not book:save() then return "error" end
    if job then orders:detach(offer.owner, offer.peer, offer) end
    return orders:remove(offer, "signed")
end

local function accept(book, orders, firm, offer)
    if offer.kind == "hire" then return sign(book, orders, firm, offer) end
    if offer.kind == "bill" then
        local status = Money.move(book:account(offer.peer), "bank", firm, "bank", offer.amount)
        if status ~= "paid" then return status end
        if not book:save() then return "error" end
        return orders:remove(offer, "settled")
    end
    local e = offer.peer.economy
    if offer.kind == "buy" and Rules.carried(e, offer.good) < offer.count then return "missing" end
    if offer.kind == "sell" and e.bank < offer.amount then return "funds" end
    offer.accepted, offer.expires = true, orders.sim.tick + Rules.timeout
    orders:note(offer, "accepted")
    return "accepted"
end

-- Pay for the handover and the agreed piecework in the very same commit as the items.
local function deliver(book, orders, firm, order, player)
    local peer = order.peer
    if peer.economy.rest > 0 or Actions.busy(peer) then return "busy" end
    if not nearby(orders.sim.world, player, peer) then return "near" end
    if order.worker then
        local job = firm.staff[identity(player)]
        if not job or job.role ~= order.kind or job.wage ~= order.wage then return "denied" end
        local pay = Money.move(firm, "bank", book:account(player), "bank", job.wage)
        if pay ~= "paid" then return pay end
    end
    local account, purchase = book:account(peer), order.kind == "buy"
    local error = Rules.transfer(account, firm, order.good, order.count, purchase)
    if error then return error end
    local from, to = purchase and firm or account, purchase and account or firm
    local status = Money.move(from, "bank", to, "bank", order.amount)
    if status ~= "paid" then return status end
    if not book:save() then return "error" end
    return orders:remove(order, "delivered")
end

return function(book, orders, player, action, id)
    local order = orders.list[id]
    if not order or not orders.side(order, player) then return "denied" end
    if action == "cancel" then return orders:remove(order, "cancelled") end
    local firm = book.firms[identity(order.owner)]
    if not firm or firm.name ~= order.firm or orders.online[identity(order.owner)] ~= order.owner
        or orders:contact(order.owner, order.peer.number) ~= order.peer then return "contact" end
    if action == "accept" and player == order.peer and not order.accepted then
        return accept(book, orders, firm, order)
    end
    if action == "deliver" and order.accepted and player == (order.worker or order.owner) then
        return deliver(book, orders, firm, order, player)
    end
    return "denied"
end
