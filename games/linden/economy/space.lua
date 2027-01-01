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

-- The fields below a thing whose upper left corner lies in this slot, or nothing if it would stick out.
local function cells(bag, slot, good)
    local kind, w, h = Luggage[bag.id], size(bag, good)
    local x, y = (slot-1) % kind.columns, math.floor((slot-1) / kind.columns)
    if x + w > kind.columns or y + h > kind.rows then return end
    local list = {}
    for row = 0, h-1 do
        for column = 0, w-1 do list[#list+1] = slot + row*kind.columns + column end
    end
    return list
end

-- Name the slot that owns each occupied field. Things that overlap or stick out have no map.
function Space.map(bag)
    local map = {}
    for slot, thing in pairs(bag.slots) do
        local list = cells(bag, slot, Goods[thing.id])
        if not list then return end
        for _, cell in ipairs(list) do
            if map[cell] then return end
            map[cell] = slot
        end
    end
    return map
end

function Space.fits(bag, slot, id, map)
    local list = cells(bag, slot, Goods[id])
    if not list then return false end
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
