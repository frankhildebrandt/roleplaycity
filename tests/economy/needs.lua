local Fixture = require("tests.economy.fixture")
local Game = require("games.linden")
local Kit = require("tests.luggage")
local Goods = require("games.linden.economy.goods")
local Needs = require("games.linden.economy.needs")
local Money = require("games.linden.economy.money")
local Record = require("games.linden.economy.record")
local f = Fixture.new()
local p, inbox = f:join(1, "Nora")
local draft = f:join(2, "Emil", true)
local function advance(seconds)
    f:advance(seconds)
end

local function run(limit)
    p.x, p.z, p.yaw, p.speed = 0, 6, 0, 7.6
    Game.step(f.sim.world, p, {x = 0, z = -1, run = true, control = true}, 1/60)
    assert(math.abs(p.speed - limit) < 0.001)
end

local state = Game.state.encode(p.state)
f.sent = {}
p.economy.thirst = Needs.thirst * Needs.warning / 100 - 2
advance(1)
assert(#f.sent == 0 and draft.economy.thirst == 0 and not inbox.conditions)
run(7.6)
advance(1)
assert(#f.sent == 1 and f.sent[1][1] == p.id and f.sent[1][2] == "econ note thirst")
assert(inbox.conditions.thirst == 1 and not inbox.conditions.hunger and not f.inbox[2].conditions)
run(3.25)
advance(Needs.thirst * (Needs.critical - Needs.warning) / 100)
assert(#f.sent == 2 and inbox.warning and inbox.warning.text:find("Trink"))
assert(inbox.conditions.thirst == 2)
run(1.55)
p.economy.hunger = Needs.hunger * Needs.critical / 100
f:action(p, "use " .. Kit.at(p.economy.pocket, "water"), "used")
assert(inbox.conditions.hunger == 2 and not inbox.conditions.thirst)
f:action(p, "use " .. Kit.at(p.economy.pocket, "bread"), "used")
assert(not inbox.conditions)
run(7.6)
assert(not next(p.economy.pocket.slots))
assert(Game.state.encode(p.state) == state)
for _, good in ipairs(Goods) do
    if good.seconds then
        local id = good.id
        p.economy.pocket = Kit.fill("pocket", {[id] = 2})
        p.economy.hunger, p.economy.thirst = 0, 0
        f:action(p, "use pocket 1", "used")
        assert(inbox.conditions.effect == id and inbox.conditions.expires > clock.now())
        run(good.speed)
        f:action(p, "use " .. Kit.at(p.economy.pocket, id), "active")
        assert(Kit.count(p.economy.pocket, id) == 1 and p.economy.remaining == good.seconds)
        advance(15)
        local remaining = p.economy.remaining
        f.sim:leave(p.id)
        advance(good.seconds)
        p, inbox = f:join(1, "Nora")
        assert(p.economy.remaining == remaining and p.economy.effect == id)
        assert(inbox.conditions.effect == id and math.abs(inbox.conditions.expires - clock.now() - remaining) < 1)
        advance(remaining)
        assert(not inbox.conditions)
        assert(not p.economy.effect and p.economy.remaining == 0 and inbox.alert.title == "Wirkung abgeklungen")
        run(7.6)
    end
end

inbox:receive("econ conditions 4530 3810 - 0")
assert(inbox.conditions.hunger == 1 and inbox.conditions.thirst == 2)
for _, value in ipairs({"0 0 beer 999", "0 0 unknown 1", "0 0 water 3", "0 0 - 2", "99999 0 - 0"}) do
    inbox:receive("econ conditions " .. value)
    assert(inbox.conditions.hunger == 1 and inbox.conditions.thirst == 2)
end
inbox:receive("econ sleep 120")
assert(not inbox.conditions)
inbox:receive("econ wake")
inbox.warning = nil

-- Bounds must refuse a whole purchase rather than losing cash or a unit of inventory.
f:visit(p, "shop")
p.economy.cash = Money.cash
p.economy.pocket = Kit.fill("pocket", {water = 15})
local before = Record.encode(p.economy)
f:action(p, "buy water cash", "full")
assert(Record.encode(p.economy) == before)
local pack = Kit.pack(p.economy)
f:action(p, "buy water cash", "bought")
assert(Kit.count(Kit.worn(p.economy, "back"), "water") == 1 and Kit.count(p.economy.pocket, "water") == 15)
f:action(p, "drop " .. pack.key .. " 1 pocket 0", "heavy")
assert(Kit.count(Kit.worn(p.economy, "back"), "water") == 1 and Kit.count(p.economy.pocket, "water") == 15)
p.economy.pocket = Kit.fill("pocket", {apple = 32})
Kit.pack(p.economy, {apple = 96})
f:action(p, "buy apple cash", "full")
assert(Kit.count(p.economy.pocket, "apple") == 32 and Kit.count(Kit.worn(p.economy, "back"), "apple") == 96)
