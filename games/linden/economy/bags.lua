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

local function put(bag, kind, id)
    if not bag or not Goods[id] then return false end
    local grams, slots = Bags.load(bag)
    local limits = Bags[kind]
    if not bag[id] and slots >= limits.slots then return false end
    if bag[id] == Bags.stack or grams + Goods[id].grams > limits.grams then return false end
    bag[id] = (bag[id] or 0) + 1
    return true
end

function Bags.take(bag, id)
    if bag[id] == 1 then bag[id] = nil else bag[id] = bag[id] - 1 end
end

-- No nesting and no remote purchases into the locker. Try both carried bags before refusing a sale.
function Bags.stow(e, id)
    return put(e.pocket, "pocket", id) or put(e.pack, "pack", id)
end

function Bags.move(e, from, to, id)
    if from == to or type(Bags[from]) ~= "table" or type(Bags[to]) ~= "table" then return "invalid" end
    local source, target = e[from], e[to]
    if not source or not target or not source[id] then return "missing" end
    if not put(target, to, id) then return "full" end
    Bags.take(source, id)
    return "moved"
end

return Bags
