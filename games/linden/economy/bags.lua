local Goods = require("games.linden.economy.goods")
local Bags = {
    pocket = {name = "Hosentaschen", slots = 4, grams = 2000},
    pack = {name = "Rucksack", slots = 6, grams = 6000, price = 2500},
    locker = {name = "Schließfach", slots = 8, grams = 12000, price = 1500},
    stack = 8,
}

function Bags.load(bag)
    local grams, slots = 0, 0
    for id, count in pairs(bag) do
        grams, slots = grams + Goods[id].grams * count, slots + 1
    end
    return grams, slots
end

function Bags.valid(bag, kind)
    if type(bag) ~= "table" then return false end
    for id, count in pairs(bag) do
        if type(id) ~= "string" or not Goods[id] or type(count) ~= "number"
            or count % 1 ~= 0 or count < 1 or count > Bags.stack then return false end
    end
    local grams, slots = Bags.load(bag)
    return grams <= Bags[kind].grams and slots <= Bags[kind].slots
end

-- Old profiles list stacks in catalogue order. A custom row may have holes.
function Bags.row(e, kind)
    if e.order[kind] then return e.order[kind] end
    local row = {}
    for _, good in ipairs(Goods) do
        if e[kind][good.id] then row[#row + 1] = good.id end
    end
    return row
end

function Bags.arrange(e, kind, row)
    local slot = 1
    for _, good in ipairs(Goods) do
        if e[kind][good.id] then
            if row[slot] ~= good.id then
                e.order[kind] = row
                return
            end
            slot = slot + 1
        end
    end
    e.order[kind] = nil
end

function Bags.room(bag, kind, id)
    if not bag then return 0 end
    local grams, slots = Bags.load(bag)
    local limits = Bags[kind]
    if not bag[id] and slots >= limits.slots then return 0 end
    return math.min(Bags.stack - (bag[id] or 0), math.floor((limits.grams - grams) / Goods[id].grams))
end

-- Apply a validated addition to the existing stack or the first free position.
function Bags.put(e, kind, id, count)
    local bag = e[kind]
    if bag[id] then
        bag[id] = bag[id] + count
        return
    end
    local row, slot = Bags.row(e, kind), 1
    while row[slot] do slot = slot + 1 end
    bag[id], row[slot] = count, id
    Bags.arrange(e, kind, row)
end

function Bags.take(e, kind, id)
    local bag = e[kind]
    if bag[id] > 1 then
        bag[id] = bag[id] - 1
        return
    end
    local row = Bags.row(e, kind)
    for slot, item in pairs(row) do
        if item == id then row[slot] = nil break end
    end
    bag[id] = nil
    Bags.arrange(e, kind, row)
end

function Bags.move(e, from, to, id)
    if from == to or type(Bags[from]) ~= "table" or type(Bags[to]) ~= "table" then return "invalid" end
    if not e[from] or not e[to] or not e[from][id] then return "missing" end
    if Bags.room(e[to], to, id) == 0 then return "full" end
    Bags.put(e, to, id, 1)
    Bags.take(e, from, id)
    return "moved"
end

-- Check both sides of an exchange before changing either stack.
function Bags.drop(e, from, a, to, b)
    if type(Bags[from]) ~= "table" or type(Bags[to]) ~= "table"
        or a > Bags[from].slots or b > Bags[to].slots or from == to and a == b then return "invalid" end
    local source, target = e[from], e[to]
    if not source or not target then return "missing" end
    local left = Bags.row(e, from)
    local right = from == to and left or Bags.row(e, to)
    local id, other = left[a], right[b]
    if not id then return "missing" end
    if from == to then
        left[a], left[b] = other, id
    elseif id == other then
        if Bags.room(target, to, id) < source[id] then return "full" end
        target[id], source[id], left[a] = target[id] + source[id], nil, nil
    else
        if target[id] or source[other] then return "duplicate" end
        local difference = Goods[id].grams * source[id] - (other and Goods[other].grams * target[other] or 0)
        if Bags.load(source) - difference > Bags[from].grams
            or Bags.load(target) + difference > Bags[to].grams then return "full" end
        target[id], source[id] = source[id], nil
        if other then source[other], target[other] = target[other], nil end
        left[a], right[b] = other, id
    end
    Bags.arrange(e, from, left)
    if from ~= to then Bags.arrange(e, to, right) end
    return "moved"
end

return Bags
