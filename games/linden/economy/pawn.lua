local Bags = require("games.linden.economy.bags")
local Goods = require("games.linden.economy.goods")
local Money = require("games.linden.economy.money")
local Places = require("games.linden.economy.places")

-- The pawnbroker pays cash for single items and keeps them. Far below the shop price, so no resale ever pays off.
local Pawn = {share = 0.4}

function Pawn.price(id)
    return math.floor(Goods[id].price * Pawn.share / 5) * 5
end

function Pawn.open(here)
    return Places[here] ~= nil and Places[here].pawn == true
end

function Pawn.sell(e, here, bag, id, slot)
    if not Pawn.open(here) then return "far" end
    if bag ~= "pocket" and bag ~= "pack" or not Goods[id] then return "invalid" end
    if not e[bag] or not e[bag][id] then return "missing" end
    local price = Pawn.price(id)
    if price == 0 then return "invalid" end
    if e.cash + price > Money.limit then return "limit" end
    if not Bags.take(e, bag, id, slot) then return "missing" end
    e.cash = e.cash + price
    return "sold"
end

return Pawn
