local Bags = require("games.linden.economy.bags")
local Goods = require("games.linden.economy.goods")
local Luggage = require("games.linden.economy.luggage")
local Space = require("games.linden.economy.space")
local symbols = require("games.linden.symbols")
-- Containers as text: two symbols for the slot, two for the article, then one for the units. A bag writes its name and
-- its own content in brackets instead. Slots and articles have room for 4096 entries each. The cupboard of a flat is no
-- article and takes the free number zero, which only counts for the outermost container.
local Codec = {}
local floor = math.floor

local function pair(n)
    return symbols[floor(n / 64)] .. symbols[n % 64]
end

local function number(a, b)
    return symbols.index[a] * 64 + symbols.index[b]
end

function Codec.content(bag)
    local cells = {}
    for slot = 1, Space.count(bag) do
        local thing = bag.slots[slot]
        if thing then
            cells[#cells+1] = pair(slot)
            cells[#cells+1] = Codec.encode(thing)
        end
    end
    return table.concat(cells)
end

function Codec.encode(thing)
    local good = Goods[thing.id]
    local index = pair(good and good.index or 0)
    if not thing.slots then return index .. symbols[thing.count] end
    return index .. "(" .. thing.key .. "," .. Codec.content(thing) .. ")"
end

local thing

-- Read the things of a container up to the first character that belongs to none. Returns that position.
local function content(code, at, bag)
    while true do
        local slot, start = code:match("^([%w_%-][%w_%-])()", at)
        if not slot then return bag, at end
        slot = number(slot:byte(1, 2))
        if slot == 0 or bag.slots[slot] then return end
        bag.slots[slot], at = thing(code, start)
        if not at then return end
        local id = bag.slots[slot].id
        if not Goods[id].created and not Bags.accepts(bag, id) then return end
    end
end

function thing(code, at, outermost)
    local index, start = code:match("^([%w_%-][%w_%-])()", at)
    index = index and number(index:byte(1, 2))
    local good = Goods[index] or outermost and index == 0 and Luggage.cupboard
    if not good then return end
    if not good.rank then
        local count = symbols.index[code:byte(start)]
        if count then return Bags.article(good.id, count), start + 1 end
        return
    end
    local key, first = code:match("^%(([%w_%-]+),()", start)
    if not key then return end
    local bag, last = content(code, first, {id = good.id, key = key, slots = {}})
    if bag and code:sub(last, last) == ")" then return bag, last + 1 end
end

-- Fill a container that carries no name of its own. Broken text and impossible content give nothing.
function Codec.fill(id, code)
    local bag, last = content(code, 1, {id = id, key = id, slots = {}})
    if bag and last == #code + 1 and not Bags.fault(bag, true) then return bag end
end

function Codec.decode(code)
    local found, last = thing(code, 1, true)
    if found and last == #code + 1 and not (found.slots and Bags.fault(found, true)) then return found end
end

return Codec
