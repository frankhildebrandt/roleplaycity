local Goods = require("games.linden.economy.goods")
local Luggage = require("games.linden.economy.luggage")
local Space = {}

-- A worn place carries one thing of any size.
local function size(bag, good)
    if bag.id == "worn" then return 1, 1 end
    return good.w, good.h
end

function Space.count(bag)
    return Luggage[bag.id].columns * Luggage[bag.id].rows
end

-- The fields below a thing whose upper left corner lies in this slot, and whether all of it lies inside the bag.
local function cells(bag, slot, good)
    local kind, w, h = Luggage[bag.id], size(bag, good)
    local x, y = (slot-1) % kind.columns, math.floor((slot-1) / kind.columns)
    local list = {}
    for row = 0, math.min(h, kind.rows-y) - 1 do
        for column = 0, math.min(w, kind.columns-x) - 1 do list[#list+1] = slot + row*kind.columns + column end
    end
    return list, x + w <= kind.columns and y + h <= kind.rows
end

-- Name the slot that owns each occupied field. Things that overlap or stick out have no map. Only an article of the
-- project leadership may do so, because its size can become known after it got its place. The map is crowded then, and
-- every thing keeps at least its own corner.
function Space.map(bag)
    local map, crowded = {}, false
    for slot in pairs(bag.slots) do
        if slot > Space.count(bag) then return end
        map[slot] = slot
    end
    for slot, thing in pairs(bag.slots) do
        local good = Goods[thing.id]
        local list, inside = cells(bag, slot, good)
        if not inside then
            if not good.created then return end
            crowded = true
        end
        for _, cell in ipairs(list) do
            local other = map[cell] and map[cell] ~= slot and bag.slots[map[cell]]
            if other then
                if not good.created and not Goods[other.id].created then return end
                crowded = true
            else
                map[cell] = slot
            end
        end
    end
    return map, crowded
end

function Space.fits(bag, slot, id, map)
    local list, inside = cells(bag, slot, Goods[id])
    if not inside then return false end
    for _, cell in ipairs(list) do
        if map[cell] then return false end
    end
    return true
end

-- The first suitable slot with room, row by row. What already lies there stays in its place.
function Space.find(bag, id, suits)
    local map = Space.map(bag)
    for slot = 1, Space.count(bag) do
        if suits(slot) and Space.fits(bag, slot, id, map) then return slot end
    end
end

function Space.used(bag)
    local used = 0
    for _, thing in pairs(bag.slots) do
        local w, h = size(bag, Goods[thing.id])
        used = used + w*h
    end
    return used
end

return Space
