local Bags = require("games.linden.economy.bags")
local Carried = require("games.linden.economy.carried")
local Goods = require("games.linden.economy.goods")
local Luggage = require("games.linden.economy.luggage")
local Space = require("games.linden.economy.space")
local Moves = {}

-- Complete the stack in the target. What is too much stays where it was.
local function merge(source, a, other, part)
    local added = math.min(part.count, Luggage.stack - other.count)
    if added == 0 then return "full" end
    other.count = other.count + added
    if added == part.count then return end
    local rest = source.slots[a]
    source.slots[a] = Bags.article(part.id, part.count - added + (rest and rest.count or 0))
end

-- Put the part on top of something, on its own stack or in exchange for it.
local function meet(source, a, target, b, part)
    local other = target.slots[b]
    if other.id == part.id and Goods[part.id].stack then return merge(source, a, other, part) end
    if source.slots[a] then return "full" end
    if not Bags.accepts(source, other.id, a) then return "unfit" end
    source.slots[a], target.slots[b] = other, part
end

-- A bag in the chosen slot takes what it can hold.
local function place(source, a, target, b, part)
    if b == 0 then return Bags.stow(target, part) end
    local other = target.slots[b]
    if other and other.slots and Bags.accepts(other, part.id) then return Bags.stow(other, part) end
    if not Bags.accepts(target, part.id, b) then return "unfit" end
    if other then return meet(source, a, target, b, part) end
    if not Space.fits(target, b, part.id, Space.map(target)) then return "full" end
    target.slots[b] = part
end

-- Explain why the result of a move is impossible. Things that lay in each other's way before may still be sorted out one
-- by one, see Bags.fault.
local function fault(e, before)
    return Carried.fault(e, before ~= nil)
end

-- Put a whole bag from outside into a container of the person. Slot zero of the worn places finds the right one.
function Moves.lift(e, bag, target, b)
    if target.id == "worn" and b == 0 then return Carried.wear(e, bag) and "lifted" or "hands" end
    if b > Space.count(target) then return "invalid" end
    local before = Carried.fault(e) or Bags.fault(bag)
    local outside = {id = "worn", slots = {}}
    local failure = place(outside, Luggage.places.right, target, b, bag)
    return failure or next(outside.slots) and "full" or fault(e, before) or "lifted"
end

-- Move a thing, or one unit of it, between any two containers. Slot zero leaves the place to the target. A refused move
-- leaves a broken draft behind, so the caller has to drop it.
function Moves.drop(e, from, a, to, b, one)
    local source, target = Carried.container(e, from), Carried.container(e, to)
    if not source or not target or not source.slots[a] then return "missing" end
    if b > Space.count(target) or source == target and (a == b or b == 0) then return "invalid" end
    local before = Carried.fault(e)
    local part = Bags.take(source, a, one)
    return place(source, a, target, b, part) or fault(e, before) or "moved"
end

return Moves
