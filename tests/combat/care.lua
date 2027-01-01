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
