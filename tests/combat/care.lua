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

-- Painkillers come on prescription only. One paper pays for one package, from either bag, and makes room for it.
p.wounds, p.injury, p.remedy = nil, nil, nil
f:visit(p, "lindwurm")
local Cart = require("games.linden.economy.cart")
local function carry(pocket, pack)
    local e = p.economy
    e.pocket, e.worn, e.quick = Kit.fill("pocket", pocket), Bags.new("worn"), {}
    if pack then Kit.pack(e, pack) end
end
local function has(id) return Kit.count(p.economy.pocket, id) end
local function take(id, expected, verb)
    f:action(p, (verb or "use") .. " " .. Kit.at(p.economy.pocket, id), expected)
end
carry({})
f:action(p, "buy tablets bank", "script")
carry({painscript = 2, germscript = 1})
local bank = p.economy.bank
f:action(p, "buy tablets bank", "bought")
assert(has("painscript") == 1 and has("tablets") == 1 and p.economy.bank == bank - Goods.tablets.price)
f:action(p, Cart.order("lindwurm", {tablets = 2, antibiotic = 1}, "bank"), "script")
assert(has("painscript") == 1 and has("germscript") == 1 and has("antibiotic") == 0)
carry({germscript = 1, tablets = 1}, {painscript = 1})
f:action(p, Cart.order("lindwurm", {tablets = 1, antibiotic = 1}, "bank"), "bought")
assert(not Carried.find(p.economy, "painscript") and has("germscript") == 0)
-- Without the money or the room for the goods the paper stays in the bag.
carry({painscript = 1})
local cash = p.economy.cash
p.economy.cash = 100
f:action(p, "buy tablets cash", "funds")
p.economy.cash = cash
carry({painscript = 2, apple = 31})
f:action(p, "buy tablets cash", "full")
assert(has("painscript") == 2)
carry({painscript = 1, apple = 31})
f:action(p, "buy tablets cash", "bought")
assert(has("painscript") == 0 and has("tablets") == 1)
carry({painscript = 1})
take("painscript", "redeem")
assert(has("painscript") == 1)

-- A painkiller hides one level of the injury for its time. Nothing below it heals faster.
carry({tablets = 3, antibiotic = 2})
take("tablets", "unhurt")
p.wounds = Wounds.severe + 20
assert(Wounds.speed(p) == 1.55 and Wounds.visible(p))
take("tablets", "eased")
assert(Wounds.speed(p) == 3.25 and Wounds.visible(p) and has("tablets") == 2)
take("tablets", "tending")
healed(5, 1)
p.wounds = Wounds.hurt + 20
assert(Wounds.speed(p) == 7.6 and not Wounds.visible(p))
p.relief.remaining = 2
healed(3, 1)
assert(not p.relief and Wounds.speed(p) == 3.25)
-- It also works on a bleeding wound, but not against the next hit.
p.injury = {bleeding = 30}
take("tablets", "eased")
hurt(5, "blow")
assert(not p.relief)

-- The antibiotic clears what only the clinic could heal. The wound closes on its own again.
p.wounds, p.injury = Wounds.hurt, {}
take("antibiotic", "needless")
p.injury.lasting = 60
f:advance(2)
assert(p.wounds == Wounds.hurt)
take("antibiotic", "cleared")
assert(not p.injury.lasting and has("antibiotic") == 1)
healed(3, 1)

-- The strong ones hide up to two levels and intoxicate, with or without an injury. Each needs its own paper.
f:visit(p, "tansy")
for id, levels in pairs({seeruh = 1, windstille = 2, tiefblau = 2}) do
    local good = Goods[id]
    p.wounds, p.injury, p.relief = nil, nil, nil
    p.economy.effect, p.economy.remaining = nil, 0
    carry({painscript = 1})
    f:action(p, "buy " .. id .. " bank", "script")
    carry({[good.script] = 1})
    f:action(p, "buy " .. id .. " bank", "bought")
    assert(has(id) == 1 and has(good.script) == 0)
    carry({[id] = 3})
    take(id, "used")
    assert(p.economy.effect == id and not p.relief)
    p.economy.effect, p.economy.remaining = nil, 0
    p.wounds, p.injury = Wounds.severe + 25, {}
    take(id, "eased")
    assert(p.relief.levels == levels and p.relief.remaining == good.care.relief and good.care.relief > good.seconds)
    assert(Wounds.speed(p) == (levels == 2 and 7.6 or 3.25) and p.economy.effect == id)
    -- A second dose is as dangerous as with every other drug.
    take(id, "active")
    take(id, "danger", "risk")
    assert(p.economy.risk > 0)
    p.economy.risk = 0
end
-- A weaker remedy neither shortens nor weakens the stronger one.
p.relief, p.economy.effect, p.economy.remaining = {levels = 2, remaining = 500}, nil, 0
carry({seeruh = 1, tablets = 1})
take("tablets", "tending")
take("seeruh", "eased")
assert(p.relief.levels == 2 and p.relief.remaining == 500)
