local Bags = require("games.linden.economy.bags")
local Cart = require("games.linden.economy.cart")
local Money = require("games.linden.economy.money")
local Needs = require("games.linden.economy.needs")
local Pawn = require("games.linden.economy.pawn")
local Places = require("games.linden.economy.places")
local Slots = require("games.linden.economy.slots")
local Actions = {}

function Actions.busy(player)
    local s = player.state
    return s.car or s.carry or s.bed or s.ragdoll or s.activity or s.climb or s.lift or s.cuffs
end

function Actions.handsBusy(player)
    local s = player.state
    return Actions.busy(player) or s.device or player.call or (s.wave or 0) > 0
end

local function arrange(e, here, data)
    local from, a, to, b = data:match("^drop (%a+) ([1-9]%d?) (%a+) ([1-9]%d?)$")
    local item, slot
    if not from then from, to, item, slot = data:match("^move (%a+) (%a+) (%a+) ([1-9]%d?)$") end
    if not from then from, to, item = data:match("^move (%a+) (%a+) (%a+)$") end
    if not from then return "invalid" end
    if (from == "locker" or to == "locker") and here ~= "motel" then return "far" end
    if item then return Bags.move(e, from, to, item, tonumber(slot)) end
    return Bags.drop(e, from, tonumber(a), to, tonumber(b))
end

-- A shortcut can consume one carried item. Only the explicit risk action can confirm a second effect.
local function quick(e, key)
    local id = e.quick[tonumber(key)]
    if not id then return "empty" end
    return Needs.consume(e, e.pocket[id] and "pocket" or "pack", id)
end

function Actions.apply(e, here, data)
    local counter, payment, quote, counts = data:match("^cart (%a+) (%a+) (%d+) (%d+)$")
    if counter then return Cart.checkout(e, here, counter, payment, quote, counts) end
    local key, id = data:match("^bind ([1-8]) ([%a%-]+)$")
    if key then return Slots.bind(e, tonumber(key), id) end
    local a, b = data:match("^swap ([1-8]) ([1-8])$")
    if a then return Slots.swap(e, tonumber(a), tonumber(b)) end
    local index = data:match("^quick ([1-8])$")
    if index then return quick(e, index) end
    local method, bag, item, slot = data:match("^(%a+) (%a+) (%a+) ([1-9]%d?)$")
    if not method then method, bag, item = data:match("^(%a+) (%a+) (%a+)$") end
    if method == "buy" and not slot then return Cart.buy(e, here, bag, item) end
    if method == "pawn" then return Pawn.sell(e, here, bag, item, tonumber(slot)) end
    if method == "use" or method == "risk" then
        return Needs.consume(e, bag, item, method == "risk", tonumber(slot))
    end
    local verb, amount = data:match("^(%a+) (%d+)$")
    if verb == "deposit" or verb == "withdraw" then
        if not Places.bank(here) then return "far" end
        if verb == "deposit" then return Money.move(e, "cash", e, "bank", Money.read(amount)) end
        return Money.move(e, "bank", e, "cash", Money.read(amount))
    end
    return arrange(e, here, data)
end

return Actions
