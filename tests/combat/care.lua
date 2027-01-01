local Fixture = require("tests.economy.fixture")
local Goods = require("games.linden.economy.goods")
local Wounds = require("games.linden.combat.wounds")
local f = Fixture.new()
local p = f:join(1, "Nora")
local bandage, salve = Goods.bandage.care, Goods.salve.care

f:visit(p, "lindwurm")
for _ = 1, 3 do f:action(p, "buy bandage bank", "bought") end
f:visit(p, "tansy")
f:action(p, "buy salve bank", "bought")

-- Nothing is used up without a wound, and a second treatment waits for the first one.
f:action(p, "use pocket bandage", "unhurt")
assert(p.economy.pocket.bandage == 3 and not p.care)
Wounds.inflict(f.sim.service, p, 90)
f:action(p, "use pocket bandage", "busy")
p.state.activity, p.state.remaining = nil, nil
local before = p.wounds
f:action(p, "use pocket bandage", "tended")
assert(p.wounds == before and p.economy.pocket.bandage == 2, "A bandage must not heal at once")
f:action(p, "use pocket salve", "tending")
assert(p.economy.pocket.salve == 1)

-- The treatment heals faster for its time only, then the natural pace returns.
local start = p.wounds
f:advance(bandage.seconds)
assert(not p.care and math.abs(start - p.wounds - bandage.seconds * bandage.times * Wounds.healing) < .001)
start = p.wounds
f:advance(4)
assert(math.abs(start - p.wounds - 4 * Wounds.healing) < .001)

-- The next blow undoes it. Healing completely ends it as well.
f:action(p, "use pocket salve", "tended")
assert(p.care.times == salve.times and not p.economy.pocket.salve)
Wounds.inflict(f.sim.service, p, 5)
assert(not p.care)
p.state.activity, p.state.remaining = nil, nil
p.wounds = 2
f:action(p, "use pocket bandage", "tended")
f:advance(3)
assert(not p.wounds and not p.care)

-- A failed save keeps both the article and the untreated wound.
p.wounds, f.store.failed = 50, true
f:action(p, "use pocket bandage", "error")
assert(p.economy.pocket.bandage == 1 and not p.care)
f.store.failed = false

-- The quick bar takes the same way.
f:action(p, "bind 1 bandage", "bound")
f:action(p, "quick 1", "tended")
assert(p.care and not p.economy.pocket.bandage)
f:action(p, "quick 1", "missing")
