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

-- Try pockets first, leaving room for later articles that only fit in one of the bags.
function Cart.plan(e, stock, cart)
    local pocket, pack = Bags.copy(e.pocket), Bags.copy(e.pack or cart.pack and {})
    local function fit(i, inPocket, inPack)
        local id = stock[i]
        if not id then
            local left = inPocket and Bags.fit(e, "pocket", pocket)
            if inPocket and not left then return end
            local right = inPack and Bags.fit(e, "pack", pack)
            if inPack and not right then return end
            return {pocket = pocket, pack = pack, left = left, right = right}
        end
        local count = cart[id]
        if not count or not Goods[id] then return fit(i + 1, inPocket, inPack) end
        local first = math.min(count, Bags.room(pocket, "pocket", id))
        local last = math.max(0, count - Bags.room(pack, "pack", id))
        local left, right = pocket[id], pack and pack[id]
        for n = first, last, -1 do
            if n > 0 then pocket[id] = (left or 0) + n end
            if n < count then pack[id] = (right or 0) + count - n end
            local plan = fit(i + 1, inPocket or n > 0, inPack or n < count)
            if plan then return plan end
            pocket[id] = left
            if pack then pack[id] = right end
        end
    end
    return fit(1)
end

-- Commit a full placement plan only after all articles fit.
local function add(e, stock, cart)
    local plan = Cart.plan(e, stock, cart)
    if not plan then return false end
    e.pocket, e.pack = plan.pocket, plan.pack
    if plan.left then Bags.arrange(e, "pocket", plan.left) end
    if plan.right then Bags.arrange(e, "pack", plan.right) end
    if cart.locker then e.locker = {} end
    return true
end

function Cart.grant(e, id)
    if id == "pack" or id == "locker" then
        if e[id] then return "owned" end
    elseif not Goods[id] then
        return "invalid"
    end
    return add(e, {id}, {[id] = 1}) and "added" or "full"
end

-- How many packages the prescriptions in both bags still allow.
function Cart.scripts(e, id)
    local paper = Goods[id].script
    return (e.pocket[paper] or 0) + (e.pack and e.pack[paper] or 0)
end

-- The pharmacy keeps the prescriptions, which also leaves room for the goods. Works on a draft only.
function Cart.redeem(e, cart)
    for id, count in pairs(cart) do
        local paper = Goods[id] and Goods[id].script
        if paper then
            if Cart.scripts(e, id) < count then return false end
            for _ = 1, count do Bags.take(e, e.pocket[paper] and "pocket" or "pack", paper) end
        end
    end
    return true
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
    if not Cart.redeem(e, cart) then return "script" end
    if not add(e, site.stock, cart) then return "full" end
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
