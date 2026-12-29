local Goods = require("games.linden.economy.goods")
local Space = {}

-- Saved positions are top-left anchors. Both cells of a large article point to the same anchor.
function Space.map(columns, row)
    local map = {}
    for i, id in pairs(row) do
        local good = type(id) == "string" and Goods[id]
        if not good or type(i) ~= "number" or i % 1 ~= 0 or i < 1 or i > 2*columns
            or (i-1)%columns + good.w > columns or i + (good.h-1)*columns > 2*columns then return end
        local last = i + good.w-1 + (good.h-1)*columns
        if map[i] or map[last] then return end
        map[i], map[last] = i, i
    end
    return map
end

local function units(good, count)
    if not count then return 0 end
    return good.stack and 1 or count
end

function Space.area(bag)
    local area = 0
    for id, count in pairs(bag) do
        local good = Goods[id]
        area = area + units(good, count)*good.w*good.h
    end
    return area
end

function Space.matches(columns, row, bag)
    if type(row) ~= "table" or not Space.map(columns, row) then return false end
    local placed = {}
    for _, id in pairs(row) do placed[id] = (placed[id] or 0)+1 end
    for _, good in ipairs(Goods) do
        if (placed[good.id] or 0) ~= units(good, bag[good.id]) then return false end
    end
    return true
end

-- All bags are two cells high. Try each set of free bottle columns at most once.
-- In the remaining horizontal runs, left-aligned pairs leave the most room for singles.
local function place(columns, row, map, tall, wide, small)
    local function fit(items, step, start, n, nextShape)
        if n > #items then return nextShape() end
        for i = start, 2*columns-step do
            if not map[i] and not map[i+step] and (step ~= 1 or i%columns ~= 0) then
                row[i], map[i], map[i+step] = items[n], i, i
                if fit(items, step, i+1, n+1, nextShape) then return true end
                row[i], map[i], map[i+step] = nil, nil, nil
                if step ~= columns then return end
            end
        end
    end
    local function singles() return fit(small, 0, 1, 1, function() return true end) end
    local function pairsInRows() return fit(wide, 1, 1, 1, singles) end
    if fit(tall, columns, 1, 1, pairsInRows) then return row end
end

-- Fill only vacancies. A purchase must leave manually placed articles where the owner put them.
function Space.fill(columns, current, bag)
    if Space.area(bag) > columns*2 then return end
    local row, placed = {}, {}
    for i, id in pairs(current) do
        row[i], placed[id] = id, (placed[id] or 0)+1
    end
    local tall, wide, small = {}, {}, {}
    for _, good in ipairs(Goods) do
        local items = good.h == 2 and tall or good.w == 2 and wide or small
        for _ = 1, units(good, bag[good.id]) - (placed[good.id] or 0) do items[#items+1] = good.id end
    end
    return place(columns, row, Space.map(columns, row), tall, wide, small)
end

-- A pre-grid bag can be too large. Show one original stack per type until it fits again.
function Space.initial(columns, bag)
    local row = Space.fill(columns, {}, bag)
    if row then return row, false end
    local legacy = {}
    for _, good in ipairs(Goods) do
        if bag[good.id] then legacy[#legacy+1] = good.id end
    end
    return legacy, true
end

return Space
