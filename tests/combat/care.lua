local Fixture = require("tests.economy.fixture")
local Goods = require("games.linden.economy.goods")
local Wounds = require("games.linden.combat.wounds")
local f = Fixture.new()
local p = f:join(1, "Nora")
local salve = Goods.salve.care

-- Both pharmacies sell the bandage of the hospitals. How to put it on is part of the tests for first aid.
for _, shop in ipairs({"lindwurm", "tansy"}) do
    f:visit(p, shop)
    f:action(p, "buy bandage bank", "bought")
    f:action(p, "buy salve bank", "bought")
end
p.economy.pocket.salve = 4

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
f:action(p, "use pocket salve", "unhurt")
hurt(90, "stab")
f:action(p, "use pocket salve", "bleeding")
assert(p.economy.pocket.salve == 4 and not p.remedy)
healed(1, 0)

-- Salve heals faster for its time only, then the natural pace returns. A second portion waits for the first one.
p.injury.bleeding = nil
Wounds.inflict(f.sim.service, p, 5, "blow")
f:action(p, "use pocket salve", "busy")
p.state.activity, p.state.remaining = nil, nil
local before = p.wounds
f:action(p, "use pocket salve", "tended")
assert(p.wounds == before and p.economy.pocket.salve == 3, "Salve must not heal at once")
f:action(p, "use pocket salve", "tending")
p.remedy.remaining = 5
healed(5, salve.times)
assert(not p.remedy)
healed(4, 1)

-- On a bandaged wound both add up. The salve runs out, the bandage stays.
p.injury.dressed = true
healed(4, 2)
f:action(p, "use pocket salve", "tended")
p.remedy.remaining = 5
healed(5, 1 + salve.times)
healed(4, 2)

-- A blow wipes off the salve only, a stab opens the bandage as well.
f:action(p, "use pocket salve", "tended")
hurt(5, "blow")
assert(not p.remedy and p.injury.dressed)
f:action(p, "use pocket salve", "tended")
hurt(5, "stab")
assert(not p.remedy and not p.injury.dressed and p.injury.bleeding)

-- Salve cannot replace the clinic.
p.economy.pocket.salve = 2
p.wounds, p.injury = Wounds.hurt + 1, {lasting = 60}
f:action(p, "use pocket salve", "tended")
f:advance(3)
assert(p.wounds == Wounds.hurt and p.remedy)
p.remedy = nil
f:action(p, "use pocket salve", "clinic")
assert(p.economy.pocket.salve == 1)

-- Healing completely ends the treatment.
p.wounds, p.injury = 2, {}
f:action(p, "use pocket salve", "tended")
f:advance(3)
assert(not p.wounds and not p.remedy and not p.injury)

-- A failed save keeps both the article and the untreated wound.
p.economy.pocket.salve = 1
p.wounds, f.store.failed = 50, true
f:action(p, "use pocket salve", "error")
assert(p.economy.pocket.salve == 1 and not p.remedy)
f.store.failed = false

-- The quick bar takes the same way.
f:action(p, "bind 1 salve", "bound")
f:action(p, "quick 1", "tended")
assert(p.remedy and not p.economy.pocket.salve)
f:action(p, "quick 1", "missing")

-- Painkillers come on prescription only. One paper pays for one package, from either bag, and makes room for it.
p.wounds, p.injury, p.remedy = nil, nil, nil
f:visit(p, "lindwurm")
local function carry(pocket, pack)
    local e = p.economy
    e.pocket, e.pack, e.order, e.quick = pocket, pack, {}, {}
end
carry({})
f:action(p, "buy tablets bank", "script")
carry({painscript = 2, germscript = 1})
local bank = p.economy.bank
f:action(p, "buy tablets bank", "bought")
assert(p.economy.pocket.painscript == 1 and p.economy.pocket.tablets == 1 and p.economy.bank == bank - Goods.tablets.price)
f:action(p, require("games.linden.economy.cart").order("lindwurm", {tablets = 2, antibiotic = 1}, "bank"), "script")
assert(p.economy.pocket.painscript == 1 and p.economy.pocket.germscript == 1 and not p.economy.pocket.antibiotic)
carry({germscript = 1, tablets = 1}, {painscript = 1})
f:action(p, require("games.linden.economy.cart").order("lindwurm", {tablets = 1, antibiotic = 1}, "bank"), "bought")
assert(not p.economy.pack.painscript and not p.economy.pocket.germscript)
-- Without the money or the room for the goods the paper stays in the bag.
carry({painscript = 1})
local cash = p.economy.cash
p.economy.cash = 100
f:action(p, "buy tablets cash", "funds")
p.economy.cash = cash
carry({painscript = 1, tablets = 8})
f:action(p, "buy tablets cash", "full")
assert(p.economy.pocket.painscript == 1)
f:action(p, "use pocket painscript", "redeem")
assert(p.economy.pocket.painscript == 1)

-- A painkiller hides one level of the injury for its time. Nothing below it heals faster.
carry({tablets = 3, antibiotic = 2})
f:action(p, "use pocket tablets", "unhurt")
p.wounds = Wounds.severe + 20
assert(Wounds.speed(p) == 1.55 and Wounds.visible(p))
f:action(p, "use pocket tablets", "eased")
assert(Wounds.speed(p) == 3.25 and Wounds.visible(p) and p.economy.pocket.tablets == 2)
f:action(p, "use pocket tablets", "tending")
healed(5, 1)
p.wounds = Wounds.hurt + 20
assert(Wounds.speed(p) == 7.6 and not Wounds.visible(p))
p.relief.remaining = 2
healed(3, 1)
assert(not p.relief and Wounds.speed(p) == 3.25)
-- It also works on a bleeding wound, but not against the next hit.
p.injury = {bleeding = 30}
f:action(p, "use pocket tablets", "eased")
hurt(5, "blow")
assert(not p.relief)

-- The antibiotic clears what only the clinic could heal. The wound closes on its own again.
p.wounds, p.injury = Wounds.hurt, {}
f:action(p, "use pocket antibiotic", "needless")
p.injury.lasting = 60
f:advance(2)
assert(p.wounds == Wounds.hurt)
f:action(p, "use pocket antibiotic", "cleared")
assert(not p.injury.lasting and p.economy.pocket.antibiotic == 1)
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
    assert(p.economy.pocket[id] == 1 and not p.economy.pocket[good.script])
    p.economy.pocket[id] = 3
    f:action(p, "use pocket " .. id, "used")
    assert(p.economy.effect == id and not p.relief)
    p.economy.effect, p.economy.remaining = nil, 0
    p.wounds, p.injury = Wounds.severe + 25, {}
    f:action(p, "use pocket " .. id, "eased")
    assert(p.relief.levels == levels and p.relief.remaining == good.care.relief and good.care.relief > good.seconds)
    assert(Wounds.speed(p) == (levels == 2 and 7.6 or 3.25) and p.economy.effect == id)
    -- A second dose is as dangerous as with every other drug.
    f:action(p, "use pocket " .. id, "active")
    f:action(p, "risk pocket " .. id, "danger")
    assert(p.economy.risk > 0)
    p.economy.risk = 0
end
-- A weaker remedy neither shortens nor weakens the stronger one.
p.relief, p.economy.effect, p.economy.remaining = {levels = 2, remaining = 500}, nil, 0
carry({seeruh = 1, tablets = 1})
f:action(p, "use pocket tablets", "tending")
f:action(p, "use pocket seeruh", "eased")
assert(p.relief.levels == 2 and p.relief.remaining == 500)
