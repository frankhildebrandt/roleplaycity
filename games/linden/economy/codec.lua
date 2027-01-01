local Bags = require("games.linden.economy.bags")
local Goods = require("games.linden.economy.goods")
local Space = require("games.linden.economy.space")
local symbols = require("games.linden.symbols")
-- Containers as text: two symbols for the slot, two for the article, then one for the units. A bag writes its name and
-- its own content in brackets instead. Slots and articles have room for 4096 entries each.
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
    local index = pair(Goods[thing.id].index)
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
        if not at or not Bags.accepts(bag, bag.slots[slot].id) then return end
    end
end

function thing(code, at)
    local index, start = code:match("^([%w_%-][%w_%-])()", at)
    local good = index and Goods[number(index:byte(1, 2))]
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
    if bag and last == #code + 1 and not Bags.fault(bag) then return bag end
end

function Codec.decode(code)
    local found, last = thing(code, 1)
    if found and last == #code + 1 and not (found.slots and Bags.fault(found)) then return found end
end

return Codec
