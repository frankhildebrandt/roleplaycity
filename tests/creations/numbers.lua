-- The fixed list and the articles of the project leadership never meet, and both fit into the saved profiles.
local Codec = require("games.linden.economy.codec")
local Goods = require("games.linden.economy.goods")
local Luggage = require("games.linden.economy.luggage")
local Numbers = require("games.linden.creations.numbers")
local Schema = require("games.linden.creations.schema")
local Signs = require("games.linden.creations.signs")
require("tests.creations.reset")()

local count = 0
for index, good in ipairs(Goods) do
    count = index
    assert(index < Numbers.first, "The fixed list has grown into the numbers of the project leadership")
    assert(not Numbers.index(good.id) and not good.created, good.id .. " looks like a created article")
end
assert(count >= 49 and Numbers.last == 64 * 64 - 1)
assert(Schema:find(("BETWEEN %d AND %d"):format(Numbers.first, Numbers.last), 1, true))

-- Every number has one name made of letters, and the way back leads to the same number.
local seen = {}
for index = Numbers.first, Numbers.last do
    local id = Numbers.id(index)
    assert(id:match("^%l+$") and #id == 6 and not seen[id] and Numbers.index(id) == index and Numbers.index(index) == index)
    seen[id] = true
end
assert(Numbers.id(2048) == "neuaaa" and Numbers.id(2049) == "neuaab" and Numbers.id(4095) == "neudat")
for _, key in ipairs({2047, 4096, 2048.5, -1, 0, "neudau", "neuzzz", "neuaa", "neuaaaa", "neuAAA", "water", "2048", true, {}}) do
    assert(not Numbers.index(key))
end

-- Outside of the range the list is as strict as before.
for _, key in ipairs({count + 1, 2047, 4096, 0, "pocket", "locker", "worn", "stack", "neuzzz", ""}) do assert(Goods[key] == nil, key) end
local symbols = require("games.linden.symbols")
local function code(index) return symbols[math.floor(index / 64)] .. symbols[index % 64] end
assert(Codec.fill("pocket", "01" .. code(1) .. "1"))
for _, index in ipairs({count + 1, 2047}) do assert(not Codec.fill("pocket", "01" .. code(index) .. "1"), index) end

-- An unknown one keeps its number and is worth nothing.
local good = Goods[3000]
assert(good.index == 3000 and good == Goods[good.id] and good.created and good.price == 0 and good.grams == 0)
assert(good.name == "Unbekannter Gegenstand" and not good.rank and not Luggage[good.id])
for index in ipairs(Goods) do assert(index <= count) end

-- Saved articles name their sign and color, so none of these may ever go.
for _, id in ipairs({"box", "bag", "letter", "paper", "card", "book", "key", "bottle", "can", "tool", "device", "gem", "plant",
    "cloth", "medal"}) do assert(Signs.list[id].name, id) end
for _, id in ipairs({"red", "orange", "yellow", "green", "teal", "blue", "violet", "pink", "brown", "grey", "white", "black"}) do
    assert(Signs.colors[id].name, id)
end
