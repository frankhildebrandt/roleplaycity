local Bags = require("games.linden.economy.bags")
local Goods = require("games.linden.economy.goods")
local Slots = {keys = 8}
local containers = {"pocket", "pack", "locker"}

-- Each occupied position refers to one existing stack. Keys may also refer to depleted goods.
local function encode(row, size, bag)
    if type(row) ~= "table" then return end
    local seen, codes = {}, {}
    for slot, id in pairs(row) do
        if type(slot) ~= "number" or slot % 1 ~= 0 or slot < 1 or slot > size
            or type(id) ~= "string" or not Goods[id] or seen[id] then return end
        seen[id] = true
    end
    if bag then
        for id in pairs(bag) do if not seen[id] then return end end
        for id in pairs(seen) do if not bag[id] then return end end
    end
    for i = 1, size do codes[i] = row[i] and string.char(64 + Goods[row[i]].index) or "0" end
    return table.concat(codes)
end

-- Keep untouched records byte-identical, including their optional garage suffix.
function Slots.save(e)
    if type(e.order) ~= "table" or type(e.quick) ~= "table" then return end
    if not next(e.order) and not next(e.quick) then return "" end
    for kind in pairs(e.order) do
        if type(Bags[kind]) ~= "table" or not e[kind] then return end
    end
    local result = ":S"
    for _, kind in ipairs(containers) do
        local row = e[kind] and Bags.row(e, kind) or {}
        local code = encode(row, Bags[kind].slots, e[kind])
        if not code then return end
        result = result .. code
    end
    local keys = encode(e.quick, Slots.keys)
    if keys then return result .. keys end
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
                local good = byte and Goods[byte - 64]
                if not good then return end
                row[i] = good.id
            end
        end
        return row
    end
    for _, kind in ipairs(containers) do
        local row = read(Bags[kind].slots)
        if not row or not e[kind] and next(row) then return false end
        if e[kind] then Bags.arrange(e, kind, row) end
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
