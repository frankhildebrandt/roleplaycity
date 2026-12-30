local Actions = require("games.linden.economy.actions")
local Bags = require("games.linden.economy.bags")
local Cart = require("games.linden.economy.cart")
local Goods = require("games.linden.economy.goods")
local Record = require("games.linden.economy.record")
local Space = require("games.linden.economy.space")

local function apply(e, here, data, expected)
    local before = assert(Record.encode(e))
    local status = Actions.apply(e, here, data)
    assert(status == expected, data .. " returned " .. status .. " instead of " .. expected)
    local code = assert(Record.encode(e))
    assert(Record.encode(assert(Record.decode(code))) == code)
    if status ~= "bought" and status ~= "used" and status ~= "moved" then assert(code == before) end
end

-- Two adjacent spaces in the lower row fit a sandwich but cannot hold a bottle.
local e = Record.new()
e.pocket = {apple = 6}
apply(e, "shop", "buy water cash", "full")
apply(e, "shop", "drop pocket 6 pocket 8", "moved")
apply(e, "shop", "buy bread cash", "bought")
apply(e, "shop", "use pocket apple 6", "missing")
e.hunger = 1000
apply(e, "shop", "use pocket apple 2", "used")
assert(not Bags.row(e, "pocket")[2] and Bags.row(e, "pocket")[8] == "apple")
apply(e, "shop", "drop pocket 6 pocket 4", "full")
apply(e, "shop", "drop pocket 6 pocket 3", "full")
apply(e, "shop", "drop pocket 7 pocket 2", "missing")

-- A flask and an apple pay for their entire footprint, even with ample weight left.
for _, case in ipairs({{"water", 6}, {"apple", 8}}) do
    local id, count = unpack(case)
    e = Record.new()
    e.pocket, e.pack = {apple = 8}, {}
    local order = Cart.order("shop", {[id] = count}, "bank")
    apply(e, "shop", order, "bought")
    assert(e.pack[id] == count and Bags.load(e.pack) < Bags.pack.grams)
    apply(e, "shop", "buy " .. id .. " bank", "full")
end
e = Record.new()
e.pocket = {}
apply(e, "kneipe", Cart.order("kneipe", {spirit = 4}, "cash"), "bought")
assert(Bags.load(e.pocket) == 960 and Space.area(e.pocket) == 8)
apply(e, "kneipe", "buy spirit cash", "full")

-- Small goods travel as stacks. A single move, swap, capacity rejection and merge preserve totals.
e = Record.new()
e.pocket, e.pack = {haze = 6, apple = 1}, {haze = 3, spark = 2}
apply(e, "-", "drop pocket 2 pack 1", "full")
apply(e, "-", "drop pocket 2 pack 3", "duplicate")
apply(e, "-", "drop pocket 2 pack 2", "duplicate")
apply(e, "-", "move pocket pack haze 1", "missing")
e.pack.haze = 2
apply(e, "-", "drop pocket 2 pack 1", "moved")
assert(not e.pocket.haze and e.pack.haze == 8)
apply(e, "-", "drop pocket 1 pack 2", "moved")
assert(e.pack.apple == 1 and e.pocket.spark == 2)
apply(e, "-", "move pack pocket haze 1", "moved")
assert(e.pack.haze == 7 and e.pocket.haze == 1)

-- Granular placement resumes automatically after removing surplus legacy units.
local old = "83:12345:22345:3000:430:-:0:0:0:808:15:08020000000:00000000000:-"
e = assert(Record.decode(old))
assert(Record.encode(e) == old and select(2, Bags.row(e, "pocket")))
apply(e, "-", "drop pocket 1 pack 1", "legacy")
apply(e, "-", "move pocket pack apple", "moved")
assert(e.pack.apple == 1 and e.pocket.apple == 7 and select(2, Bags.row(e, "pocket")))
apply(e, "-", "use pocket pastry", "used")
assert(e.pocket.pastry == 1 and not select(2, Bags.row(e, "pocket")))
assert(Space.area(e.pocket) == 8 and Space.matches(4, Bags.row(e, "pocket"), e.pocket))

-- Every previously allowed mix can be displayed, even if its old counts exceed the new grid. Articles of the same
-- shape are interchangeable, so one choice per shape and number covers all mixes.
local shapes = {}
for _, good in ipairs(Goods) do
    local key = good.w .. "x" .. good.h .. (good.stack and "s" or "")
    if not shapes[key] then
        shapes[key] = {}
        shapes[#shapes+1] = shapes[key]
    end
    table.insert(shapes[key], good.id)
end

local function display(bag, types)
    for _, columns in ipairs({4, 6, 8}) do
        if types > 0 and types <= columns then
            local row, legacy = Space.initial(columns, bag)
            if legacy then assert(#row == types) else assert(Space.matches(columns, row, bag)) end
            local present = {}
            for _, id in pairs(row) do present[id] = true end
            for id in pairs(bag) do assert(present[id]) end
        end
    end
end

local function mix(index, bag, types)
    local shape = shapes[index]
    if not shape then return display(bag, types) end
    for count = 0, math.min(#shape, 8 - types) do
        if count > 0 then bag[shape[count]] = 8 end
        mix(index+1, bag, types+count)
    end
    for _, id in ipairs(shape) do bag[id] = nil end
end
mix(1, {}, 0)

-- Compare the planner with all legal placements of one horizontal and one vertical article.
local function possible(row)
    for x = 1, 4 do
        if not row[x] and not row[x+4] then
            for _, i in ipairs({1, 2, 3, 5, 6, 7}) do
                local col = (i-1)%4+1
                if x ~= col and x ~= col+1 and not row[i] and not row[i+1] then return true end
            end
        end
    end
    return false
end

for mask = 0, 255 do
    local row, bag = {}, {water = 1, bread = 1}
    for i = 1, 8 do
        if bit.band(mask, bit.lshift(1, i-1)) ~= 0 then
            row[i], bag.apple = "apple", (bag.apple or 0)+1
        end
    end
    local result = Space.fill(4, row, bag)
    assert((result ~= nil) == possible(row), mask)
    if result then
        assert(Space.matches(4, result, bag))
        for i, id in pairs(row) do assert(result[i] == id) end
    end
end
