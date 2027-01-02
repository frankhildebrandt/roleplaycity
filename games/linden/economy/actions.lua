local Carried = require("games.linden.economy.carried")
local Cart = require("games.linden.economy.cart")
local Money = require("games.linden.economy.money")
local Moves = require("games.linden.economy.moves")
local Needs = require("games.linden.economy.needs")
local Pawn = require("games.linden.economy.pawn")
local Places = require("games.linden.economy.places")
local Slots = require("games.linden.economy.slots")
local Actions = {}

-- With "riding" a seat beside the driver leaves the hands free.
function Actions.busy(player, riding)
    local s = player.state
    return s.car and not (riding and (s.seat or 1) > 1) or s.carry or s.bed or s.ragdoll or s.activity or s.climb
        or s.lift or s.tend or s.cuffs
end

function Actions.handsBusy(player, riding)
    local s = player.state
    return Actions.busy(player, riding) or s.device or player.call or (s.wave or 0) > 0
end

-- The locker opens at the motel only.
function Actions.container(e, here, key)
    local bag, root = Carried.container(e, key)
    if not bag then return nil, "missing" end
    if root == "locker" and here ~= "motel" then return nil, "far" end
    return bag, root
end

-- Using up and selling need the article on the person, not in the locker or a bag on the ground.
local function own(e, here, key)
    local bag, root = Actions.container(e, here, key)
    if not bag then return nil, root end
    if root == "locker" or root == "ground" then return nil, "carry" end
    return bag
end

-- Move a thing between two containers. Nothing gets into a sealed bag on the ground, also not in exchange for something.
local function arrange(e, here, data)
    local from, a, to, b, one = data:match("^drop ([%w_%-]+) ([1-9]%d?%d?) ([%w_%-]+) (%d%d?%d?)( ?o?n?e?)$")
    if not from or one ~= "" and one ~= " one" then return "invalid" end
    local source, origin = Actions.container(e, here, from)
    if not source then return origin end
    local target, goal = Actions.container(e, here, to)
    if not target then return goal end
    local sealed = e.ground and e.ground.sealed
    if sealed and goal == "ground" then return "counter" end
    a, b = tonumber(a), tonumber(b)
    local other = target.slots[b]
    local status = Moves.drop(e, from, a, to, b, one ~= "")
    return sealed and origin == "ground" and other and source.slots[a] == other and "counter" or status
end

-- A shortcut can consume one carried item. Only the explicit risk action can confirm a second effect.
local function quick(e, key)
    local id = e.quick[tonumber(key)]
    if not id then return "empty" end
    local place = Carried.find(e, id)
    if not place then return "missing" end
    return Needs.consume(e, place.bag, place.slot)
end

local function handle(e, here, method, key, slot)
    local bag, status = own(e, here, key)
    if not bag then return status end
    if method == "pawn" then return Pawn.sell(e, here, bag, slot) end
    return Needs.consume(e, bag, slot, method == "risk")
end

-- Carry out one request on a draft. Returns the result, and the article with its bag and slot as well if one was used up.
-- `till` belongs to a counter that a business runs.
function Actions.apply(e, here, data, till)
    local counter, payment, quote, counts = data:match("^cart (%a+) (%a+) (%d+) (%d+)$")
    if counter then return Cart.checkout(e, here, counter, payment, quote, counts, till) end
    local key, id = data:match("^bind ([1-8]) ([%a%-]+)$")
    if key then return Slots.bind(e, tonumber(key), id) end
    local a, b = data:match("^swap ([1-8]) ([1-8])$")
    if a then return Slots.swap(e, tonumber(a), tonumber(b)) end
    local index = data:match("^quick ([1-8])$")
    if index then return quick(e, index) end
    local method, bag, slot = data:match("^(%a+) ([%w_%-]+) ([1-9]%d?%d?)$")
    if method == "use" or method == "risk" or method == "pawn" then return handle(e, here, method, bag, tonumber(slot)) end
    local good, source = data:match("^buy (%a+) (%a+)$")
    if good then return Cart.buy(e, here, good, source, till) end
    local verb, amount = data:match("^(%a+) (%d+)$")
    if verb == "deposit" or verb == "withdraw" then
        if not Places.bank(here) then return "far" end
        if verb == "deposit" then return Money.move(e, "cash", e, "bank", Money.read(amount)) end
        return Money.move(e, "bank", e, "cash", Money.read(amount))
    end
    return arrange(e, here, data)
end

return Actions
