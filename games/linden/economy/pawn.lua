local Bags = require("games.linden.economy.bags")
local Flows = require("games.linden.treasury.flows")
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

-- Nobody sells the content of a bag by accident.
function Pawn.sell(e, here, bag, slot)
    if not Pawn.open(here) then return "far" end
    local thing = bag.slots[slot]
    if not thing then return "missing" end
    if thing.slots and next(thing.slots) then return "filled" end
    local price = Pawn.price(thing.id)
    if price == 0 then return "invalid" end
    if e.cash + price > Money.limit then return "limit" end
    Bags.take(bag, slot, true)
    Flows.change(e, "cash", price, "pawn")
    return "sold"
end

return Pawn
