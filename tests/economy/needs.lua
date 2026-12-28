local Fixture = require("tests.economy.fixture")
local Game = require("games.linden")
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
assert(#f.sent == 0 and draft.economy.thirst == 0)
run(7.6)
advance(1)
assert(#f.sent == 1 and f.sent[1][1] == p.id and f.sent[1][2] == "econ note thirst")
run(3.25)
advance(Needs.thirst * (Needs.critical - Needs.warning) / 100)
assert(#f.sent == 2 and inbox.warning and inbox.warning.text:find("Trink"))
run(1.55)
p.economy.hunger = Needs.hunger * Needs.critical / 100
f:action(p, "use pocket water", "used")
f:action(p, "use pocket bread", "used")
run(7.6)
assert(not next(p.economy.pocket))
assert(Game.state.encode(p.state) == state)
for _, good in ipairs(Goods) do
    if good.seconds then
        local id = good.id
        p.economy.pocket = {[id] = 2}
        p.economy.hunger, p.economy.thirst = 0, 0
        f:action(p, "use pocket " .. id, "used")
        run(good.speed)
        f:action(p, "use pocket " .. id, "active")
        assert(p.economy.pocket[id] == 1 and p.economy.remaining == good.seconds)
        advance(15)
        local remaining = p.economy.remaining
        f.sim:leave(p.id)
        advance(good.seconds)
        p, inbox = f:join(1, "Nora")
        assert(p.economy.remaining == remaining and p.economy.effect == id)
        advance(remaining)
        assert(not p.economy.effect and p.economy.remaining == 0 and inbox.alert.title == "Wirkung abgeklungen")
        run(7.6)
    end
end

-- Bounds must refuse a whole purchase rather than losing cash or a unit of inventory.
f:visit(p, "shop")
p.economy.cash = Money.cash
p.economy.pocket = {water = 3}
local before = Record.encode(p.economy)
f:action(p, "buy water cash", "full")
assert(Record.encode(p.economy) == before)
p.economy.pack = {}
f:action(p, "buy water cash", "bought")
assert(p.economy.pack.water == 1 and p.economy.pocket.water == 3)
f:action(p, "move pack pocket water", "full")
assert(p.economy.pack.water == 1 and p.economy.pocket.water == 3)
p.economy.pocket, p.economy.pack = {apple = 8}, {apple = 8}
f:action(p, "buy apple cash", "full")
assert(p.economy.pocket.apple == 8 and p.economy.pack.apple == 8)
