local Bags = require("games.linden.economy.bags")
local Goods = require("games.linden.economy.goods")
local Luggage = require("games.linden.economy.luggage")
local Space = require("games.linden.economy.space")
-- Bags saved up to 2027.01.2: one digit per article, and optional positions in two rows per bag as one letter per field.
-- The former backpack becomes a bag on the back. All numbers in here describe those old profiles and stay as they are.
local Legacy = {}
local articles, shortest, stack, keys = 34, 11, 8, 8
local former = {
    {id = "pocket", columns = 4, load = 2000},
    {id = "pack", columns = 6, load = 6000},
    {id = "locker", columns = 8, load = 12000},
}

-- Read the counts of a bag in the order of the articles. Its bounds are those of the old bag.
local function counts(code, old)
    if #code < shortest or #code > articles or code:find("%D") or #code > shortest and code:sub(-1) == "0" then return end
    local list, grams, kinds = {}, 0, 0
    for index = 1, #code do
        local count = code:byte(index) - 48
        if count > stack then return end
        if count > 0 then
            list[Goods[index].id] = count
            grams, kinds = grams + count*Goods[index].grams, kinds + 1
        end
    end
    if grams <= old.load and kinds <= old.columns then return list end
end

-- Upper case names the first 26 articles, lower case the next 26.
local function article(byte)
    local index = byte > 96 and byte - 70 or byte - 64
    return index <= articles and Goods[index]
end

local function row(code)
    local list = {}
    for slot = 1, #code do
        if code:sub(slot, slot) ~= "0" then
            local good = article(code:byte(slot))
            if not good then return end
            list[slot] = good.id
        end
    end
    return list
end

-- The same column and row in the larger container.
local function spot(slot, old)
    return slot + math.floor((slot-1) / old.columns) * (Luggage[old.id].columns - old.columns)
end

local function pile(list, id)
    return Bags.article(id, Goods[id].stack and list[id] or 1)
end

-- Put everything back where its owner had left it. The positions have to name exactly the articles of the bag.
local function arranged(bag, list, places, old)
    local left = {}
    for id, count in pairs(list) do left[id] = Goods[id].stack and 1 or count end
    for slot, id in pairs(places) do
        if (left[id] or 0) == 0 or (slot-1) % old.columns + Goods[id].w > old.columns
            or slot + (Goods[id].h-1)*old.columns > 2*old.columns then return end
        left[id] = left[id] - 1
        bag.slots[spot(slot, old)] = pile(list, id)
    end
    for _, count in pairs(left) do
        if count > 0 then return end
    end
    return bag
end

-- Untouched bags showed bottles first, then wide articles, then the rest. Anything that never fitted moves into the
-- fields the bag has gained.
local function sorted(bag, list, old)
    local function inside(good)
        return function(slot)
            local x, y = (slot-1) % Luggage[old.id].columns, math.floor((slot-1) / Luggage[old.id].columns)
            return x + good.w <= old.columns and y + good.h <= 2
        end
    end
    local function place(good)
        for _ = 1, good.stack and 1 or list[good.id] or 0 do
            local slot = Space.find(bag, good.id, inside(good)) or Space.find(bag, good.id, function() return true end)
            if not slot then return false end
            bag.slots[slot] = pile(list, good.id)
        end
        return true
    end
    local function shape(good) return good.h == 2 and 1 or good.w == 2 and 2 or 3 end
    for turn = 1, 3 do
        for index = 1, articles do
            local good = Goods[index]
            if list[good.id] and shape(good) == turn and not place(good) then return end
        end
    end
    return bag
end

local function container(code, positions, old)
    local list, places = counts(code, old), row(positions)
    if not list or not places then return end
    local bag = Bags.new(old.id)
    if next(places) then return arranged(bag, list, places, old) end
    return sorted(bag, list, old)
end

-- Fill a record from the three old bag codes and the optional positions. False means that the profile is broken.
function Legacy.read(e, codes, positions)
    if positions and (#positions ~= 36 + keys or not positions:find("[^0]")) then return false end
    local cursor, bags = 1, {}
    for index, old in ipairs(former) do
        local places = positions and positions:sub(cursor, cursor + 2*old.columns - 1) or ""
        cursor = cursor + 2*old.columns
        if codes[index] ~= "-" then
            bags[old.id] = container(codes[index], places, old)
            if not bags[old.id] then return false end
        elseif old.id == "pocket" or places:find("[^0]") then
            return false
        end
    end
    e.pocket, e.locker, e.worn = bags.pocket, bags.locker, Bags.new("worn")
    e.worn.slots[Luggage.places.back] = bags.pack
    e.quick = row(positions and positions:sub(cursor) or "")
    return e.quick ~= nil
end

return Legacy
