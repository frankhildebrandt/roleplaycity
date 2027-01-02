-- What the police finds on a person, takes from them and hands back. Everything works on a draft of their things, so a
-- refusal changes nothing.
local Bags = require("games.linden.economy.bags")
local Carried = require("games.linden.economy.carried")
local Codec = require("games.linden.economy.codec")
local Firearms = require("games.linden.police.firearms")
local Flows = require("games.linden.treasury.flows")
local Goods = require("games.linden.economy.goods")
local Luggage = require("games.linden.economy.luggage")
local Money = require("games.linden.economy.money")
local Parcels = require("games.linden.errands.parcels")
local Space = require("games.linden.economy.space")
local Wire = require("games.linden.records.wire")
local Seizure = {}

-- Where something is: "pocket", "back", "hip", "hand" or the kind of bag around it.
local function place(bag, slot)
    if bag.id ~= "worn" then return bag.id end
    local name = Luggage.places[slot]
    return (name == "left" or name == "right") and "hand" or name
end

-- Loose things of one sort share a row.
local function loose(rows, bag, depth, serials)
    local sorts = {}
    for slot = 1, Space.count(bag) do
        local thing = bag.slots[slot]
        if thing and not thing.slots then
            local sort = sorts[thing.id]
            if not sort then
                sort = {good = thing.id, count = 0, serials = {}, place = place(bag, slot)}
                sorts[thing.id], sorts[#sorts + 1] = sort, sort
            end
            sort.count = sort.count + thing.count
            sort.serials[#sort.serials + 1] = serials[thing]
        end
    end
    for _, sort in ipairs(sorts) do
        rows[#rows + 1] = Wire.row(bag.key, sort.good, sort.count, table.concat(sort.serials, " "), sort.place, depth)
    end
end

-- Each bag stands in front of its own content, which is one step deeper.
local function describe(rows, bag, depth, serials)
    loose(rows, bag, depth, serials)
    for slot = 1, Space.count(bag) do
        local thing = bag.slots[slot]
        if thing and thing.slots then
            rows[#rows + 1] = Wire.row(thing.key, thing.id, 1, "", place(bag, slot), depth)
            describe(rows, thing, depth + 1, serials)
        end
    end
end

-- Pockets, both hands, the holster and every bag down to the innermost one.
function Seizure.rows(e, serials)
    local rows = {}
    describe(rows, e.pocket, 0, serials)
    describe(rows, e.worn, 0, serials)
    return Wire.fit(rows)
end

local function cash(draft)
    local amount = draft.cash
    Flows.change(draft, "cash", -amount, "evidence")
    return amount > 0 and {{kind = "cash", amount = amount}} or nil
end

local function whole(draft, bag, serials)
    local taken = Carried.each(draft, function(thing, outer, slot)
        return thing == bag and Bags.take(outer, slot)
    end)
    if not taken then return end
    local list = {}
    Bags.each(taken, function(thing) list[#list + 1] = serials[thing] end)
    return {{kind = "bag", good = taken.id, content = Codec.encode(taken), serial = table.concat(list, " ")}}
end

-- Every firearm is an exhibit of its own, because each has a number.
local function sort(bag, good, serials)
    local entries, units = {}, 0
    for slot, thing in pairs(bag.slots) do
        if thing.id == good and not thing.slots then
            bag.slots[slot], units = nil, units + thing.count
            if Firearms.is(good) then entries[#entries + 1] = {kind = "item", good = good, serial = serials[thing]} end
        end
    end
    if units == 0 then return end
    return #entries > 0 and entries or {{kind = "item", good = good, amount = units}}
end

-- Take "cash", a bag by its name, or everything of one sort out of the container with this name. Returns the exhibits, or
-- nothing if the person does not carry it. The locker is not on the person.
function Seizure.take(draft, serials, key, good)
    if key == "cash" then return cash(draft) end
    local bag, root = Carried.container(draft, key)
    if not bag or root == "locker" then return end
    if good == "" then return whole(draft, bag, serials) end
    return sort(bag, good, serials)
end

-- The same for the evidence room. Parcels go back to their depot, because the room would keep them beyond their order.
function Seizure.confiscate(draft, serials, key, good)
    local bag, root = Carried.container(draft, key)
    if good ~= "" or not bag or root == "locker" then return Seizure.take(draft, serials, key, good) end
    Parcels.take(bag, function() return true end)
    local entries = Seizure.take(draft, serials, key, good)
    return entries and bag.id == Parcels.id and {} or entries
end

local function hand(e, thing)
    for _, name in ipairs({"left", "right"}) do
        local slot = Luggage.places[name]
        if not e.worn.slots[slot] then
            e.worn.slots[slot] = thing
            return true
        end
    end
    return false
end

local function units(draft, entry)
    local left, most = entry.amount, Goods[entry.good].stack and Luggage.stack or 1
    while left > 0 do
        local thing = Bags.article(entry.good, math.min(left, most))
        left = left - thing.count
        if not Carried.store(draft, thing) and not hand(draft, thing) then return false end
    end
    return true
end

-- Put an exhibit back: a bag where it is worn, everything else where there is room, in the end into a free hand. Returns
-- false unless all of it fits.
function Seizure.restore(draft, entry)
    if entry.kind == "cash" then
        Flows.change(draft, "cash", entry.amount, "evidence")
        return Money.valid(draft.cash)
    end
    if entry.kind == "item" then return units(draft, entry) end
    local bag = Codec.decode(entry.content)
    return bag ~= nil and (Carried.wear(draft, bag) or Carried.store(draft, bag))
end

return Seizure
