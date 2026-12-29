local Goods = require("games.linden.economy.goods")
local Space = require("games.linden.economy.space")
local Bags = {
    pocket = {name = "Hosentaschen", columns = 4, grams = 2000},
    pack = {name = "Rucksack", columns = 6, grams = 6000, price = 2500},
    locker = {name = "Schließfach", columns = 8, grams = 12000, price = 1500},
    stack = 8,
}

function Bags.load(bag)
    local grams, types = 0, 0
    for id, count in pairs(bag) do
        grams, types = grams + Goods[id].grams * count, types + 1
    end
    return grams, types
end

-- Keep the original weight, variety and count bounds even for old, oversized bags.
function Bags.valid(bag, kind)
    if type(bag) ~= "table" then return false end
    for id, count in pairs(bag) do
        if type(id) ~= "string" or not Goods[id] or type(count) ~= "number"
            or count % 1 ~= 0 or count < 1 or count > Bags.stack then return false end
    end
    local grams, types = Bags.load(bag)
    return grams <= Bags[kind].grams and types <= Bags[kind].columns
end

function Bags.row(e, kind)
    if e.order[kind] then return e.order[kind], false end
    return Space.initial(Bags[kind].columns, e[kind])
end

function Bags.arrange(e, kind, row)
    local columns = Bags[kind].columns
    local initial = Space.initial(columns, e[kind])
    for i = 1, 2*columns do
        if initial[i] ~= row[i] then
            e.order[kind] = row
            return
        end
    end
    e.order[kind] = nil
end

function Bags.room(bag, kind, id)
    if not bag then return 0 end
    local grams, types = Bags.load(bag)
    local limits = Bags[kind]
    if not bag[id] and types >= limits.columns then return 0 end
    return math.min(Bags.stack - (bag[id] or 0), math.floor((limits.grams - grams) / Goods[id].grams))
end

-- The old bag can lose units while oversized, but can never receive more.
function Bags.fit(e, kind, bag)
    local row = {}
    if e[kind] then
        local current, legacy = Bags.row(e, kind)
        if legacy then return end
        row = current
    end
    return Space.fill(Bags[kind].columns, row, bag)
end

function Bags.take(e, kind, id, slot)
    local bag = e[kind]
    local row, legacy = Bags.row(e, kind)
    if slot and row[slot] ~= id then return false end
    bag[id] = bag[id] > 1 and bag[id]-1 or nil
    if legacy or Goods[id].stack and bag[id] then return true end
    if not slot then
        for i = 2*Bags[kind].columns, 1, -1 do
            if row[i] == id then slot = i break end
        end
    end
    row[slot] = nil
    Bags.arrange(e, kind, row)
    return true
end

function Bags.copy(t)
    if not t then return end
    local result = {}
    for key, value in pairs(t) do result[key] = value end
    return result
end

function Bags.move(e, from, to, id, slot)
    if from == to or type(Bags[from]) ~= "table" or type(Bags[to]) ~= "table" then return "invalid" end
    if not e[from] or not e[to] or not e[from][id] then return "missing" end
    if Bags.room(e[to], to, id) == 0 then return "full" end
    local target = Bags.copy(e[to])
    target[id] = (target[id] or 0)+1
    local row = Bags.fit(e, to, target)
    if not row then return "full" end
    if not Bags.take(e, from, id, slot) then return "missing" end
    e[to] = target
    Bags.arrange(e, to, row)
    return "moved"
end

local function transfer(source, target, id)
    local amount = Goods[id].stack and source[id] or 1
    source[id] = source[id] > amount and source[id]-amount or nil
    target[id] = (target[id] or 0)+amount
end

local function stacked(bag, id)
    return id and Goods[id].stack and bag[id]
end

-- A preview and a committed drop check exactly the same two footprints, weight and stack limits.
function Bags.drop(e, from, a, to, b, preview)
    if type(Bags[from]) ~= "table" or type(Bags[to]) ~= "table" or a < 1 or b < 1
        or a > 2*Bags[from].columns or b > 2*Bags[to].columns or from == to and a == b then return "invalid" end
    if not e[from] or not e[to] then return "missing" end
    local left, oldSource = Bags.row(e, from)
    local right, oldTarget = Bags.row(e, to)
    local id, other = left[a], right[b]
    if not id then return "missing" end
    if oldSource or oldTarget then return "legacy" end
    if id == other and not Goods[id].stack then return "invalid" end
    local source, target = Bags.copy(e[from]), Bags.copy(e[to])
    left = Bags.copy(left)
    right = from == to and left or Bags.copy(right)
    left[a], right[b] = id ~= other and other or nil, id
    if from ~= to then
        if id ~= other and (stacked(target, id) or stacked(source, other)) then return "duplicate" end
        transfer(source, target, id)
        if other and other ~= id then transfer(target, source, other) end
    end
    if not Bags.valid(source, from) or not Bags.valid(target, to)
        or not Space.matches(Bags[from].columns, left, source)
        or not Space.matches(Bags[to].columns, right, target) then return "full" end
    if not preview then
        e[from], e[to] = source, target
        Bags.arrange(e, from, left)
        if from ~= to then Bags.arrange(e, to, right) end
    end
    return "moved"
end

return Bags
