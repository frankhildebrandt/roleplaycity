-- Medicine from the pharmacies takes time as well. The package is gone and the remedy works only at the end.
local Bags = require("games.linden.economy.bags")
local Consume = require("games.linden.consume")
local Fixture = require("tests.economy.fixture")
local Game = require("games.linden")
local Goods = require("games.linden.economy.goods")
local Kit = require("tests.luggage")
local Wounds = require("games.linden.combat.wounds")
local kinds = require("games.linden.consume.kinds")
local f = Fixture.new()
local p, inbox = f:join(1, "Nora")

local function prepare(id, wounds, injury)
    local e = p.economy
    e.pocket, e.worn = Kit.fill("pocket", {[id] = 2}), Bags.new("worn")
    e.effect, e.remaining, e.risk = nil, 0, 0
    p.wounds, p.injury, p.relief, p.remedy, p.speed = wounds, injury or {}, nil, nil, 0
end
local function count(id) return Kit.count(p.economy.pocket, id) end
local function use(id, expected, verb)
    return f:action(p, (verb or "use") .. " " .. Kit.at(p.economy.pocket, id), expected)
end
local function wait(seconds) for _ = 1, seconds * 20 do Consume.step(f.sim.service, p, 1 / 20) end end
local function told() return f.sent[#f.sent][2] end
local function untouched(id)
    assert(count(id) == 2 and not p.relief and not p.remedy and not p.economy.effect and p.economy.risk == 0, id)
end

for id, status in pairs({tablets = "eased", antibiotic = "cleared", seeruh = "eased", windstille = "eased", tiefblau = "eased"}) do
    -- Whoever breaks off keeps the package and the pain.
    prepare(id, Wounds.severe + 20, {lasting = 600})
    use(id, "started")
    wait(kinds(id).seconds - 0.2)
    assert(p.state.consume == id and p.injury.lasting)
    untouched(id)
    assert(Game.action(f.sim.world, p, f.sim.players, "cancel") and told() == "econ meal stopped")
    wait(10)
    assert(p.injury.lasting)
    untouched(id)

    -- At the end it works at once.
    use(id, "started")
    wait(kinds(id).seconds + 0.1)
    assert(count(id) == 1 and inbox.economy.status == status, inbox.economy.status)
    assert((p.relief ~= nil) == (status == "eased") and (p.injury.lasting == nil) == (status == "cleared"))
    assert(p.economy.effect == (Goods[id].seconds and id or nil))

    -- A failed save keeps both the package and the pain.
    prepare(id, Wounds.severe + 20, {lasting = 600})
    use(id, "started")
    f.store.failed = true
    wait(kinds(id).seconds + 0.1)
    f.store.failed = false
    assert(told() == "econ meal error" and p.injury.lasting, told())
    untouched(id)
end

-- What has healed in the meantime needs no remedy any more.
prepare("antibiotic", Wounds.severe, {lasting = 600})
use("antibiotic", "started")
p.injury.lasting = nil
wait(4)
assert(told() == "econ meal needless" and inbox.aidNote.text:find("hilft hier nicht"))
untouched("antibiotic")

-- An overdose is used up as well, but it relieves nothing.
for _, id in ipairs({"seeruh", "windstille", "tiefblau"}) do
    prepare(id, Wounds.severe + 20)
    p.economy.effect, p.economy.remaining = "haze", 60
    use(id, "active")
    use(id, "danger", "risk")
    assert(count(id) == 1 and p.economy.risk > 0 and not p.relief, id)
end

-- A prescription is only for the counter.
prepare("painscript", Wounds.severe)
use("painscript", "redeem")
assert(count("painscript") == 2 and not p.meal)
