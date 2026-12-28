local Bags = require("games.linden.economy.bags")
local Goods = require("games.linden.economy.goods")
local Places = require("games.linden.economy.places")
local Cart = {}

function Cart.total(cart)
    local total, units = 0, 0
    for id, count in pairs(cart) do
        total = total + (Goods[id] or Bags[id]).price * count
        units = units + count
    end
    return total, units
end

-- One digit per offer at this counter. The quote is a guard against price changes.
function Cart.order(here, cart, payment)
    local counts = {}
    for i, id in ipairs(Places[here].stock) do counts[i] = cart[id] or 0 end
    return ("cart %s %s %d %s"):format(here, payment, Cart.total(cart), table.concat(counts))
end

local function copy(bag)
    if not bag then return end
    local result = {}
    for id, count in pairs(bag) do result[id] = count end
    return result
end

-- Try pockets first, leaving room for later articles that only fit in one of the bags.
local function plan(e, stock, cart)
    local pocket, pack = copy(e.pocket), copy(e.pack or cart.pack and {})
    local share = {}
    local function fit(i)
        local id = stock[i]
        if not id then return true end
        local count = cart[id]
        if not count or not Goods[id] then return fit(i + 1) end
        local first = math.min(count, Bags.room(pocket, "pocket", id))
        local last = math.max(0, count - Bags.room(pack, "pack", id))
        local left, right = pocket[id], pack and pack[id]
        for n = first, last, -1 do
            if n > 0 then pocket[id] = (left or 0) + n end
            if n < count then pack[id] = (right or 0) + count - n end
            share[id] = n
            if fit(i + 1) then return true end
            pocket[id] = left
            if pack then pack[id] = right end
        end
    end
    if fit(1) then return share end
end

local function purchase(e, site, cart, payment)
    if payment ~= "cash" and (payment ~= "bank" or site.id == "gaengeviertel") then return "invalid" end
    for id, count in pairs(cart) do
        if not Goods[id] then
            if count ~= 1 then return "invalid" end
            if e[id] then return "owned" end
        end
    end
    local total = Cart.total(cart)
    if e[payment] < total then return "funds" end
    local pocket = plan(e, site.stock, cart)
    if not pocket then return "full" end
    if cart.pack then e.pack = {} end
    if cart.locker then e.locker = {} end
    for _, id in ipairs(site.stock) do
        local n = pocket[id]
        if n then
            if n > 0 then Bags.put(e, "pocket", id, n) end
            if n < cart[id] then Bags.put(e, "pack", id, cart[id] - n) end
        end
    end
    e[payment] = e[payment] - total
    return "bought"
end

function Cart.checkout(e, here, counter, payment, quote, counts)
    local site = Places[here]
    if not site or here ~= counter then return "far" end
    if #counts ~= #site.stock or counts:find("[^0-8]") then return "invalid" end
    local cart = {}
    for i, id in ipairs(site.stock) do
        local count = counts:byte(i) - 48
        if count > 0 then cart[id] = count end
    end
    if not next(cart) then return "invalid" end
    if quote ~= tostring(Cart.total(cart)) then return "price" end
    return purchase(e, site, cart, payment)
end

-- The original one-item command shares the same stock, capacity and payment checks.
function Cart.buy(e, here, id, payment)
    local site = Places[here]
    if not site then return "far" end
    for _, article in ipairs(site.stock) do
        if id == article then return purchase(e, site, {[id] = 1}, payment) end
    end
    return "unavailable"
end

return Cart
