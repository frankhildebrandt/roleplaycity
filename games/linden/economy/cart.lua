local Bags = require("games.linden.economy.bags")
local Carried = require("games.linden.economy.carried")
local Flows = require("games.linden.treasury.flows")
local Goods = require("games.linden.economy.goods")
local Luggage = require("games.linden.economy.luggage")
local Places = require("games.linden.economy.places")
local Cart = {}

-- The locker is rented with the same cart, but nobody carries it home.
function Cart.offer(id)
    return Goods[id] or Luggage[id]
end

function Cart.total(cart)
    local total, units = 0, 0
    for id, count in pairs(cart) do
        total = total + Cart.offer(id).price * count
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

-- Bags come first because they take the rest, then the largest articles.
local function sorted(stock, cart)
    local list = {}
    for index, id in ipairs(stock) do
        local good = Goods[id]
        if good and cart[id] then list[#list+1] = {good = good, index = index, area = good.w*good.h} end
    end
    table.sort(list, function(a, b)
        if (a.good.rank or 0) ~= (b.good.rank or 0) then return (a.good.rank or 0) > (b.good.rank or 0) end
        if a.area ~= b.area then return a.area > b.area end
        return a.index < b.index
    end)
    return list
end

-- A new bag is worn or taken in a hand, if possible. Everything else needs room in the pockets or a worn bag.
function Cart.hand(e, id)
    local good = Goods[id]
    if not good.rank then return Carried.store(e, Bags.article(id)) end
    local bag = Bags.new(id)
    return Carried.wear(e, bag) or Carried.store(e, bag)
end

-- What the person would have after this purchase, or nothing if it does not fit.
function Cart.plan(e, stock, cart)
    local draft = Carried.copy(e)
    for _, item in ipairs(sorted(stock, cart)) do
        for _ = 1, cart[item.good.id] do
            if not Cart.hand(draft, item.good.id) then return end
        end
    end
    if cart.locker then draft.locker = Bags.new("locker") end
    return draft
end

local function add(e, stock, cart)
    local plan = Cart.plan(e, stock, cart)
    if not plan then return false end
    e.pocket, e.worn, e.locker = plan.pocket, plan.worn, plan.locker
    return true
end

function Cart.grant(e, id)
    if id ~= "locker" and (not Goods[id] or Goods[id].sealed) then return "invalid" end
    if id == "locker" and e.locker then return "owned" end
    return add(e, {id}, {[id] = 1}) and "added" or "full"
end

-- How many packages the prescriptions on the person still allow.
function Cart.scripts(e, id)
    return Carried.count(e, Goods[id].script)
end

-- The pharmacy keeps the prescriptions, which also leaves room for the goods. Works on a draft only.
function Cart.redeem(e, cart)
    for id, count in pairs(cart) do
        local paper = Goods[id] and Goods[id].script
        if paper then
            if Cart.scripts(e, id) < count then return false end
            for _ = 1, count do
                local place = Carried.find(e, paper)
                Bags.take(place.bag, place.slot, true)
            end
        end
    end
    return true
end

-- A shop that a business runs has a till, see business/till.lua.
local function purchase(e, site, cart, payment, till)
    if payment ~= "cash" and (payment ~= "bank" or site.id == "gaengeviertel") then return "invalid" end
    if cart.locker and cart.locker ~= 1 then return "invalid" end
    if cart.locker and e.locker then return "owned" end
    local refusal = till and till:refuse(cart)
    if refusal then return refusal end
    local total = Cart.total(cart)
    if e[payment] < total then return "funds" end
    if not Cart.redeem(e, cart) then return "script" end
    if not add(e, site.stock, cart) then return "full" end
    if till then
        e[payment] = e[payment] - total
        till:note(cart, total)
    else
        Flows.change(e, payment, -total, "shops")
    end
    return "bought"
end

function Cart.checkout(e, here, counter, payment, quote, counts, till)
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
    return purchase(e, site, cart, payment, till)
end

-- The original one-item command shares the same stock, capacity and payment checks.
function Cart.buy(e, here, id, payment, till)
    local site = Places[here]
    if not site then return "far" end
    for _, article in ipairs(site.stock) do
        if id == article then return purchase(e, site, {[id] = 1}, payment, till) end
    end
    return "unavailable"
end

return Cart
