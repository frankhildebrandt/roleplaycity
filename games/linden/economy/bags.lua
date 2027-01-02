local Goods = require("games.linden.economy.goods")
local Keys = require("games.linden.economy.keys")
local Luggage = require("games.linden.economy.luggage")
local Space = require("games.linden.economy.space")
-- A container is {id = kind, key = name, slots = {[slot] = thing}}. A thing is either {id = article, count = units} or
-- another container. Pockets, worn places and the locker carry their kind as their name.
local Bags = {}

function Bags.new(id)
    return {id = id, key = Goods[id] and Keys.next() or id, slots = {}}
end

function Bags.article(id, count)
    return {id = id, count = count or 1}
end

function Bags.copy(thing)
    if not thing.slots then return {id = thing.id, count = thing.count} end
    local copy = {id = thing.id, key = thing.key, slots = {}}
    for slot, inner in pairs(thing.slots) do copy.slots[slot] = Bags.copy(inner) end
    return copy
end

-- The weight of everything in a bag counts for whatever holds the bag. With "listed" only the fixed list counts.
function Bags.weight(thing, listed)
    local good = Goods[thing.id]
    if not thing.slots then return listed and good.created and 0 or good.grams * thing.count end
    return (good and good.grams or 0) + Bags.load(thing, listed)
end

function Bags.load(bag, listed)
    local grams = 0
    for _, thing in pairs(bag.slots) do grams = grams + Bags.weight(thing, listed) end
    return grams
end

-- Only the back carries a backpack and only the hip a holster. A hand holds anything.
local function wearable(id, slot)
    local place = Luggage.places[slot]
    return place == "left" or place == "right" or Goods[id].place == place
end

function Bags.accepts(bag, id, slot)
    local kind, good = Luggage[bag.id], Goods[id]
    if good.rank and good.rank >= kind.rank or kind.takes and not good[kind.takes] then return false end
    return bag.id ~= "worn" or not slot or wearable(id, slot)
end

-- Explain what is wrong with a container or anything inside it. Nothing is wrong in the usual case. Whatever has been
-- saved once must stay readable, so with "stored" the articles of the project leadership lie wherever they are. Their
-- size and weight can be unknown for a while. "stored" is true or the set of the containers this goes for.
function Bags.fault(bag, stored)
    local loose = stored == true or stored and stored[bag]
    local map, crowded = Space.map(bag)
    if not map or crowded and not loose then return "full" end
    for slot, thing in pairs(bag.slots) do
        local good = Goods[thing.id]
        local lenient = loose and good.created
        if not lenient and not Bags.accepts(bag, thing.id, slot) then return "unfit" end
        if not thing.slots then
            if thing.count < 1 or thing.count > ((good.stack or lenient) and Luggage.stack or 1) then return "full" end
        else
            local fault = Bags.fault(thing, stored)
            if fault then return fault end
        end
    end
    if Bags.load(bag, loose) > Luggage[bag.id].load then return "heavy" end
end

local function created(thing) return Goods[thing.id].created end

-- Add every container that is not in order to the set, the innermost first. Only the articles of the project leadership
-- can bring this about, so without them there is nothing to check.
function Bags.faulty(bag, set)
    for _, thing in pairs(bag.slots) do
        if thing.slots then Bags.faulty(thing, set) end
    end
    if Bags.each(bag, created) and Bags.fault(bag, set) then set[bag] = true end
end

-- Complete the stacks of an article. Returns the units left over.
local function gather(bag, id, count)
    if not Goods[id].stack then return count end
    for slot = 1, Space.count(bag) do
        local thing = bag.slots[slot]
        if thing and thing.id == id then
            local added = math.min(count, Luggage.stack - thing.count)
            thing.count, count = thing.count + added, count - added
        end
    end
    return count
end

-- Put a thing where there is room. On failure the bag may hold a part of it, so only work on a draft.
function Bags.stow(bag, thing)
    if not Bags.accepts(bag, thing.id) then return "unfit" end
    if thing.count then
        thing.count = gather(bag, thing.id, thing.count)
        if thing.count == 0 then return end
    end
    local slot = Space.find(bag, thing.id, function(slot) return Bags.accepts(bag, thing.id, slot) end)
    if not slot then return "full" end
    bag.slots[slot] = thing
end

-- Take one unit or the whole thing out of a slot.
function Bags.take(bag, slot, one)
    local thing = bag.slots[slot]
    if one and thing.count and thing.count > 1 then
        thing.count = thing.count - 1
        return Bags.article(thing.id)
    end
    bag.slots[slot] = nil
    return thing
end

-- Visit the things of a bag in the order of their slots, each bag before its own content. The first result ends the walk.
function Bags.each(bag, visit)
    for slot = 1, Space.count(bag) do
        local thing = bag.slots[slot]
        if thing then
            local found = visit(thing, bag, slot) or thing.slots and Bags.each(thing, visit)
            if found then return found end
        end
    end
end

return Bags
