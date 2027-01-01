local Bags = require("games.linden.economy.bags")
local Fixture = require("tests.economy.fixture")
local Goods = require("games.linden.economy.goods")
local Kit = require("tests.luggage")
local Wounds = require("games.linden.combat.wounds")
local f = Fixture.new()
local p = f:join(1, "Nora")
local bandage, salve = Goods.bandage.care, Goods.salve.care

local function count(id) return Kit.count(p.economy.pocket, id) end

-- Use the first of these articles in a container of the figure, which the request names by its field.
local function use(id, expected, bag)
    return f:action(p, "use " .. Kit.at(bag or p.economy.pocket, id), expected)
end

-- A blow makes the victim flinch, which keeps both hands busy for a moment.
local function wound(damage)
    Wounds.inflict(f.sim.service, p, damage)
    p.state.activity, p.state.remaining = nil, nil
end

f:visit(p, "lindwurm")
for _ = 1, 3 do f:action(p, "buy bandage bank", "bought") end
f:visit(p, "tansy")
f:action(p, "buy salve bank", "bought")

-- Nothing is used up without a wound, and a second treatment waits for the first one.
use("bandage", "unhurt")
assert(count("bandage") == 3 and not p.care)
Wounds.inflict(f.sim.service, p, 90)
use("bandage", "busy")
p.state.activity, p.state.remaining = nil, nil
local before, revision = p.wounds, p.economy.revision
use("bandage", "tended")
assert(p.wounds == before and count("bandage") == 2 and p.economy.revision ~= revision, "A bandage must not heal at once")
revision = p.economy.revision
use("salve", "tending")
assert(count("salve") == 1 and p.economy.revision == revision)

-- The treatment heals faster for its time only, then the natural pace returns.
local start = p.wounds
f:advance(bandage.seconds)
assert(not p.care and math.abs(start - p.wounds - bandage.seconds * bandage.times * Wounds.healing) < .001)
start = p.wounds
f:advance(4)
assert(math.abs(start - p.wounds - 4 * Wounds.healing) < .001)

-- The next blow undoes it. Healing completely ends it as well.
use("salve", "tended")
assert(p.care.times == salve.times and count("salve") == 0)
wound(5)
assert(not p.care)
p.wounds = 2
use("bandage", "tended")
f:advance(3)
assert(not p.wounds and not p.care)

-- A failed save keeps both the article and the untreated wound.
p.wounds, f.store.failed = 50, true
use("bandage", "error")
assert(count("bandage") == 1 and not p.care)
f.store.failed = false

-- The quick bar takes the same way, also with its refusals.
f:action(p, "bind 1 bandage", "bound")
p.wounds = nil
f:action(p, "quick 1", "unhurt")
p.wounds = 50
f:action(p, "quick 1", "tended")
assert(p.care and count("bandage") == 0)
f:action(p, "quick 1", "missing")

-- The remedy works from a bag inside a bag and from either hand. Only the field counts, not what else lies around.
local nested = Kit.fill("shopping", {salve = 1, water = 1})
assert(not Bags.stow(Kit.pack(p.economy), nested))
Kit.wear(p.economy, "left", Bags.article("bandage", 1))
p.care = nil
f:action(p, "use " .. Kit.at(p.economy.worn, "bandage"), "tended")
assert(p.care.times == bandage.times and not Kit.worn(p.economy, "left"))
p.care = nil
use("salve", "tended", nested)
assert(p.care.times == salve.times)
local pack = Kit.worn(p.economy, "back")
nested = pack.slots[tonumber(Kit.at(pack, "shopping"):match("%d+$"))]
assert(Kit.count(nested, "salve") == 0 and Kit.count(nested, "water") == 1)

-- Food next to an open wound stays food.
p.care, p.economy.thirst = nil, 600
use("water", "used", nested)
assert(not p.care)
