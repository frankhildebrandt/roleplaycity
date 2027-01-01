local Bags = require("games.linden.economy.bags")
local Fixture = require("tests.economy.fixture")
local Goods = require("games.linden.economy.goods")
local Wounds = require("games.linden.combat.wounds")
local Kit = require("tests.luggage")
local f = Fixture.new()
local p = f:join(1, "Nora")
local salve = Goods.salve.care

local function count() return Kit.count(p.economy.pocket, "salve") end

-- Use the salve in the pockets or in another container of the figure.
local function use(expected, bag)
    return f:action(p, "use " .. Kit.at(bag or p.economy.pocket, "salve"), expected)
end

-- Both pharmacies sell the bandage of the hospitals. How to put it on is part of the tests for first aid.
for _, shop in ipairs({"lindwurm", "tansy"}) do
    f:visit(p, shop)
    f:action(p, "buy bandage bank", "bought")
    f:action(p, "buy salve bank", "bought")
end
p.economy.pocket = Kit.fill("pocket", {salve = 4})

local function hurt(damage, kind)
    Wounds.inflict(f.sim.service, p, damage, kind)
    p.state.activity, p.state.remaining = nil, nil
end

local function healed(seconds, times)
    local start = p.wounds
    f:advance(seconds)
    assert(math.abs(start - p.wounds - seconds * times * Wounds.healing) < .001, start - p.wounds)
end

-- Nothing is used up without a wound or on a bleeding one.
use("unhurt")
hurt(90, "stab")
use("bleeding")
assert(count() == 4 and not p.remedy)
healed(1, 0)

-- Salve heals faster for its time only, then the natural pace returns. A second portion waits for the first one.
p.injury.bleeding = nil
Wounds.inflict(f.sim.service, p, 5, "blow")
use("busy")
p.state.activity, p.state.remaining = nil, nil
local before = p.wounds
use("tended")
assert(p.wounds == before and count() == 3, "Salve must not heal at once")
use("tending")
p.remedy.remaining = 5
healed(5, salve.times)
assert(not p.remedy)
healed(4, 1)

-- On a bandaged wound both add up. The salve runs out, the bandage stays.
p.injury.dressed = true
healed(4, 2)
use("tended")
p.remedy.remaining = 5
healed(5, 1 + salve.times)
healed(4, 2)

-- A blow wipes off the salve only, a stab opens the bandage as well.
use("tended")
hurt(5, "blow")
assert(not p.remedy and p.injury.dressed)
use("tended")
hurt(5, "stab")
assert(not p.remedy and not p.injury.dressed and p.injury.bleeding)

-- Salve cannot replace the clinic.
p.economy.pocket = Kit.fill("pocket", {salve = 2})
p.wounds, p.injury = Wounds.hurt + 1, {lasting = 60}
use("tended")
f:advance(3)
assert(p.wounds == Wounds.hurt and p.remedy)
p.remedy = nil
use("clinic")
assert(count() == 1)

-- Healing completely ends the treatment.
p.wounds, p.injury = 2, {}
use("tended")
f:advance(3)
assert(not p.wounds and not p.remedy and not p.injury)

-- A failed save keeps both the article and the untreated wound.
p.economy.pocket = Kit.fill("pocket", {salve = 1})
p.wounds, f.store.failed = 50, true
use("error")
assert(count() == 1 and not p.remedy)
f.store.failed = false

-- The quick bar takes the same way.
f:action(p, "bind 1 salve", "bound")
f:action(p, "quick 1", "tended")
assert(p.remedy and count() == 0)
f:action(p, "quick 1", "missing")

-- Salve works from either hand, from a bag inside a bag and over the quick bar, which finds it in both places.
local Carried = require("games.linden.economy.carried")
local function nest()
    local nested = Kit.fill("shopping", {salve = 1, water = 1})
    assert(not Bags.stow(Kit.pack(p.economy), nested))
    return nested.key
end
local function inside(key) return Kit.count(Carried.container(p.economy, key), "salve") end
p.remedy = nil
Kit.wear(p.economy, "left", Bags.article("salve", 1))
use("tended", p.economy.worn)
assert(p.remedy and not Kit.worn(p.economy, "left"))
p.remedy = nil
Kit.wear(p.economy, "right", Bags.article("salve", 1))
f:action(p, "quick 1", "tended")
assert(p.remedy and not Kit.worn(p.economy, "right"))
p.remedy = nil
local key = nest()
use("tended", Carried.container(p.economy, key))
assert(p.remedy and inside(key) == 0)
p.remedy, key = nil, nest()
f:action(p, "quick 1", "tended")
assert(p.remedy and inside(key) == 0)

-- Food next to an open wound stays food.
p.remedy, p.economy.thirst = nil, 600
f:action(p, "use " .. Kit.at(Carried.container(p.economy, key), "water"), "used")
assert(not p.remedy)
