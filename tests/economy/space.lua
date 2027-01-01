local Actions = require("games.linden.economy.actions")
local Bags = require("games.linden.economy.bags")
local Carried = require("games.linden.economy.carried")
local Cart = require("games.linden.economy.cart")
local Goods = require("games.linden.economy.goods")
local Kit = require("tests.luggage")
local Luggage = require("games.linden.economy.luggage")
local Record = require("games.linden.economy.record")
local Space = require("games.linden.economy.space")

local changed = {bought = true, used = true, moved = true}
local function apply(e, here, data, expected)
    local draft = assert(Record.decode(assert(Record.encode(e))))
    local status = Actions.apply(draft, here, data)
    assert(status == expected, data .. " returned " .. status .. " instead of " .. expected)
    if not changed[status] then return e end
    local code = assert(Record.encode(draft))
    assert(Record.encode(assert(Record.decode(code))) == code)
    return draft
end

local function units(e)
    local total = 0
    for _, root in ipairs({"pocket", "worn", "locker"}) do
        if e[root] then Bags.each(e[root], function(thing) total = total + (thing.count or 1) end) end
    end
    return total
end

-- Frank asked for four times the pockets and eight times the backpack.
assert(Space.count(Bags.new("pocket")) == 4*8 and Space.count(Bags.new("pack")) == 8*12)
assert(Luggage.pocket.load == 4*2000 and Luggage.pack.load == 8*6000)
assert(Space.count(Bags.new("locker")) > Luggage.pack.w*Luggage.pack.h and Luggage.locker.load > Luggage.pack.load*1.5)

-- An article pays for its entire footprint, even with ample weight left.
for id, count in pairs({apple = 96, water = 48, bread = 48, bat = 48}) do
    local bag = Kit.fill("pack", {[id] = count})
    assert(Bags.stow(bag, Bags.article(id)) == "full" and Space.used(bag) == 96, id)
end
local e = Record.new()
e.pocket = Kit.fill("pocket", {apple = 31})
e = apply(e, "shop", "buy bread cash", "full")
e.pocket = Kit.fill("pocket", {apple = 30})
e = apply(e, "shop", "buy water cash", "full")
e = apply(e, "shop", "buy bread cash", "bought")

-- Small goods travel as stacks. A single move, swap, rejection and merge preserve totals.
e.pocket = Kit.fill("pocket", {haze = 6, apple = 1})
Kit.pack(e, {haze = 3, spark = 2})
local key, total = Kit.worn(e, "back").key, units(e)
local apple, haze = Kit.at(e.pocket, "apple"), Kit.at(e.pocket, "haze")
e = apply(e, "-", "drop " .. haze .. " " .. key .. " 1", "moved")
assert(Kit.worn(e, "back").slots[1].count == 8 and Kit.count(e.pocket, "haze") == 1)
e = apply(e, "-", "drop " .. haze .. " " .. key .. " 1", "full")
e = apply(e, "-", "drop " .. haze .. " " .. key .. " 2", "moved")
assert(Kit.count(e.pocket, "spark") == 2)
e = apply(e, "-", "drop " .. key .. " 1 pocket 0 one", "moved")
assert(Kit.worn(e, "back").slots[1].count == 7 and Kit.count(e.pocket, "haze") == 1)
e = apply(e, "-", "drop " .. key .. " 1 " .. apple .. " one", "full")
assert(units(e) == total)

-- Bags nest from the large to the small and never the other way round, so there are neither cycles nor endless depths.
for _, outer in ipairs(Luggage) do
    for _, inner in ipairs(Luggage) do
        assert(Bags.accepts(Bags.new(outer.id), inner.id) == (outer.rank > inner.rank and not outer.takes))
    end
    assert(not Bags.accepts(Bags.new("pocket"), outer.id) and Bags.accepts(Bags.new("locker"), outer.id))
end
for _, large in ipairs({"pack", "suitcase", "sports"}) do
    for _, small in ipairs({"shopping", "food", "holster"}) do assert(Bags.accepts(Bags.new(large), small)) end
    for _, other in ipairs({"pack", "suitcase", "sports"}) do assert(not Bags.accepts(Bags.new(large), other)) end
end

-- Food bags only take meals and holsters only weapons that fit.
for _, good in ipairs(Goods) do
    local meal = good.food or good.drink or good.kind == "Alkohol"
    assert(Bags.accepts(Bags.new("food"), good.id) == (meal and true or false), good.id)
    assert(Bags.accepts(Bags.new("holster"), good.id) == (good.id == "pistol" or good.id == "knife"), good.id)
end

-- The weight of everything inside counts for each bag around it.
e = Record.new()
local pack = Kit.pack(e)
local shopping, food = Bags.new("shopping"), Kit.fill("food", {burger = 2})
assert(not Bags.stow(shopping, food) and not Bags.stow(pack, shopping))
assert(Bags.weight(pack) == 900 + 40 + 30 + 2*260 and Carried.container(e, food.key) == food)
food.slots[1].count = 9
assert(Carried.fault(e) == "full")
food.slots[1].count = 1
pack.slots = {}
for slot = 1, 11, 2 do pack.slots[slot] = Bags.article("crowbar") end
assert(not Carried.fault(e))
shopping.slots = {}
assert(not Bags.stow(pack, shopping) and not Bags.fault(pack))
for slot = 1, 6 do shopping.slots[slot] = Bags.article("crowbar") end
assert(Bags.fault(shopping) == "heavy" and Bags.fault(pack) == "heavy" and not Record.encode(e))

-- Moving a bag moves all it holds. It never ends up inside itself or a bag of its own size.
e = Record.new()
pack = Kit.pack(e, {apple = 3, shopping = 1})
shopping = pack.slots[tonumber(Kit.at(pack, "shopping"):match("%d+$"))]
e = apply(e, "-", "drop pocket 1 " .. shopping.key .. " 0", "moved")
total = units(e)
e = apply(e, "-", "drop worn 1 " .. shopping.key .. " 1", "unfit")
e = apply(e, "-", "drop worn 1 " .. pack.key .. " 1", "unfit")
e = apply(e, "-", "drop worn 1 pocket 0", "unfit")
e = apply(e, "-", "drop worn 1 worn 2", "unfit")
e = apply(e, "-", "drop worn 1 worn 3", "moved")
assert(Kit.worn(e, "left").key == pack.key and not Kit.worn(e, "back") and units(e) == total)
e = apply(e, "-", "drop " .. Kit.at(Kit.worn(e, "left"), "shopping") .. " worn 4", "moved")
assert(Kit.count(Kit.worn(e, "right"), "water") == 1)

-- Dropping something on a bag stows it inside. A hand takes any article.
e = apply(e, "-", "drop " .. Kit.at(e.pocket, "bread") .. " worn 4", "moved")
assert(Kit.count(Kit.worn(e, "right"), "bread") == 1 and units(e) == total)
e = apply(e, "-", "drop worn 4 worn 2", "unfit")
e = apply(e, "-", "drop " .. Kit.at(Kit.worn(e, "right"), "bread") .. " worn 1", "unfit")
e = apply(e, "-", "drop worn 3 worn 1", "moved")
e = apply(e, "-", "drop " .. Kit.at(Kit.worn(e, "right"), "bread") .. " worn 3", "moved")
assert(Kit.worn(e, "left").id == "bread" and units(e) == total)
e.hunger = 3000
e = apply(e, "-", "use worn 3", "used")
e = apply(e, "-", "use worn 1", "invalid")

-- A backpack filled to its limits still fits into an empty locker with the same things in it.
e = Record.new()
e.locker = Bags.new("locker")
Kit.pack(e, {crowbar = 28, smokeslate = 8})
assert(Bags.load(Kit.worn(e, "back")) > 0.99 * Luggage.pack.load)
e = apply(e, "motel", "drop worn 1 locker 0", "moved")
assert(Kit.count(e.locker, "pack") == 1 and not Kit.worn(e, "back"))
e = apply(e, "motel", Cart.order("motel", {locker = 1}, "cash"), "owned")
