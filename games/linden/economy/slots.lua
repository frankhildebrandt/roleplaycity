local Bags = require("games.linden.economy.bags")
local Goods = require("games.linden.economy.goods")
local Space = require("games.linden.economy.space")
local Slots = {keys = 8}
assert(#Goods <= 52, "Extend the alphabet of saved positions")
local containers = {"pocket", "pack", "locker"}
Slots.bytes = 2 + Slots.keys
for _, kind in ipairs(containers) do Slots.bytes = Slots.bytes + 2*Bags[kind].columns end

-- Upper case names the first 26 articles, lower case the next 26.
local function letter(index)
    return string.char(index <= 26 and 64 + index or 70 + index)
end

local function article(byte)
    if byte then return Goods[byte > 96 and byte - 70 or byte - 64] end
end

local function encode(row, size)
    local codes = {}
    for i = 1, size do codes[i] = row[i] and letter(Goods[row[i]].index) or "0" end
    return table.concat(codes)
end

-- Keep untouched records byte-identical, including their optional garage suffix.
function Slots.save(e)
    if type(e.order) ~= "table" or type(e.quick) ~= "table" then return end
    if not next(e.order) and not next(e.quick) then return "" end
    local seen = {}
    for slot, id in pairs(e.quick) do
        if type(slot) ~= "number" or slot % 1 ~= 0 or slot < 1 or slot > Slots.keys
            or type(id) ~= "string" or not Goods[id] or seen[id] then return end
        seen[id] = true
    end
    for kind, row in pairs(e.order) do
        if type(Bags[kind]) ~= "table" or not e[kind] or not Space.matches(Bags[kind].columns, row, e[kind])
            or not next(row) then return end
    end
    local result = ":S"
    for _, kind in ipairs(containers) do
        result = result .. encode(e.order[kind] or {}, 2*Bags[kind].columns)
    end
    return result .. encode(e.quick, Slots.keys)
end

function Slots.read(e, code)
    e.order, e.quick = {}, {}
    if not code then return true end
    local cursor = 1
    local function read(size)
        local row = {}
        for i = 1, size do
            local byte = code:byte(cursor)
            cursor = cursor + 1
            if byte ~= 48 then
                local good = article(byte)
                if not good then return end
                row[i] = good.id
            end
        end
        return row
    end
    for _, kind in ipairs(containers) do
        local row = read(2*Bags[kind].columns)
        if not row then return false end
        if next(row) then e.order[kind] = row end
    end
    e.quick = read(Slots.keys)
    return e.quick and cursor == #code + 1
end

function Slots.count(e, id)
    return (e.pocket[id] or 0) + (e.pack and e.pack[id] or 0)
end

function Slots.bind(e, index, id)
    if id == "-" then
        if not e.quick[index] then return "missing" end
        e.quick[index] = nil
    else
        if not Goods[id] or Slots.count(e, id) == 0 then return "missing" end
        if e.quick[index] == id then return "invalid" end
        for key, current in pairs(e.quick) do
            if current == id then e.quick[key] = nil break end
        end
        e.quick[index] = id
    end
    return "bound"
end

function Slots.swap(e, a, b)
    if a == b then return "invalid" end
    if not e.quick[a] then return "missing" end
    e.quick[a], e.quick[b] = e.quick[b], e.quick[a]
    return "bound"
end

return Slots
