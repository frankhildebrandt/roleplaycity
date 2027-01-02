local Bags = require("games.linden.economy.bags")
local Luggage = require("games.linden.economy.luggage")
-- What a person has: pockets, worn places with everything in the bags there, and the locker at the motel. While a bag on
-- the ground stands open, "ground" holds it next to them.
local Carried = {places = Luggage.places}
local own = {"pocket", "worn"}
local roots = {"pocket", "worn", "locker", "ground"}

-- Find a container by its name, also inside other bags, and the root it belongs to.
function Carried.container(e, key)
    for _, root in ipairs(roots) do
        local bag = e[root]
        if bag then
            if bag.key == key then return bag, root end
            local found = Bags.each(bag, function(thing) return thing.slots and thing.key == key and thing end)
            if found then return found, root end
        end
    end
end

-- Everything on the person, from the pockets to the innermost bag.
function Carried.each(e, visit)
    for _, root in ipairs(own) do
        local found = Bags.each(e[root], visit)
        if found then return found end
    end
end

-- Whether everybody sees what lies in this container: in a hand, on the body or in the open holster at the hip.
function Carried.shown(e, bag)
    return bag == e.worn or bag == e.worn.slots[Luggage.places.hip]
end

-- The bag and the slot of the first article of this kind.
function Carried.find(e, id)
    local place
    Carried.each(e, function(thing, bag, slot)
        if thing.id ~= id then return end
        place = {bag = bag, slot = slot}
        return true
    end)
    return place
end

function Carried.count(e, id)
    local count = 0
    Carried.each(e, function(thing)
        if thing.id == id then count = count + (thing.count or 1) end
    end)
    return count
end

-- Both hands are empty, apart from the weapon that is about to be drawn.
function Carried.free(e, id)
    for _, hand in ipairs({"left", "right"}) do
        local thing = e.worn.slots[Luggage.places[hand]]
        if thing and thing.id ~= id then return false end
    end
    return true
end

function Carried.fault(e, stored)
    for _, root in ipairs(roots) do
        local fault = e[root] and Bags.fault(e[root], stored)
        if fault then return fault end
    end
end

-- The set of all containers that are not in order.
function Carried.faulty(e)
    local set = {}
    for _, root in ipairs(roots) do
        if e[root] then Bags.faulty(e[root], set) end
    end
    return set
end

-- Put a bag on: at its own place, else in a free hand.
function Carried.wear(e, bag)
    local slots, places = e.worn.slots, Luggage.places
    for _, place in ipairs({Luggage[bag.id].place or "left", "left", "right"}) do
        if not slots[places[place]] then
            slots[places[place]] = bag
            return true
        end
    end
    return false
end

-- Put one unit or a bag away where there is room: into the pockets first, then into the worn bags. "hidden" keeps it out of
-- the holster, whose content everybody sees.
function Carried.store(e, thing, hidden)
    local targets = {e.pocket}
    for slot = 1, #Luggage.places do
        local bag = e.worn.slots[slot]
        if bag and bag.slots and not (hidden and slot == Luggage.places.hip) then targets[#targets+1] = bag end
    end
    for _, bag in ipairs(targets) do
        if Bags.load(bag) + Bags.weight(thing) <= Luggage[bag.id].load and not Bags.stow(bag, thing) then return true end
    end
    return false
end

-- A second set of containers to try something out.
function Carried.copy(e)
    local copy = setmetatable({}, {__index = e})
    for _, root in ipairs(roots) do copy[root] = e[root] and Bags.copy(e[root]) end
    return copy
end

return Carried
