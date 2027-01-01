local Kit = require("tests.luggage")
local Catalog = require("games.linden.influence.catalog")
local Fixture = require("tests.economy.fixture")
local Game = require("games.linden")
local Goods = require("games.linden.economy.goods")
local Influence = require("games.linden.influence")
local Needs = require("games.linden.economy.needs")
local Posture = require("games.linden.posture")
local Protocol = require("engine.protocol")
local f = Fixture.new()
local p = f:join(1, "Nora")
local peer = f:join(2, "Emil")
p.x, p.z, peer.x, peer.z = 0, 5, 1, 5

-- What another player receives.
local function seen()
    return Protocol.readSnapshot(Protocol.snapshot(f.sim, peer), Game).players[p.id].state.influence
end

local function take(id, count)
    p.economy.pocket, p.economy.hunger, p.economy.thirst = Kit.fill("pocket", {[id] = count}), 0, 0
    return p.economy.revision
end

-- Every intoxicant of the catalogue shows itself, costs one piece and ends on its own.
for _, good in ipairs(Goods) do
    assert((good.seconds ~= nil) == (Catalog[good.id] ~= nil), good.id .. " needs a look")
    if good.seconds then
        local id, plain = good.id, Game.state.encode(p.state)
        local revision = take(id, 3)
        f:action(p, "use pocket 1", "used")
        f:action(p, "use pocket 1", "changed", revision)
        f:action(p, "use " .. Kit.at(p.economy.pocket, id), "active")
        assert(Kit.count(p.economy.pocket, id) == 2 and p.economy.remaining == good.seconds)
        f:advance(1)
        assert(Catalog[seen()].id == id and #Game.state.encode(p.state) <= Protocol.stateLimit)
        local packet = Game.state.encode(p.state)
        f:advance(good.seconds - Influence.fall - 2)
        assert(Game.state.encode(p.state) == packet, "A running effect must not change the replicated state")
        f:advance(1)
        assert(not seen() and p.economy.effect == id, "The effect fades before it ends")
        f:advance(Influence.fall)
        assert(not p.economy.effect and Game.state.encode(p.state) == plain)
    end
end

-- Leaving pauses the effect, coming back shows it again. Another dose changes the look, then the figure collapses.
take("beer", 1)
p.economy.pocket = Kit.fill("pocket", {beer = 1, tide = 1})
f:action(p, "use pocket 1", "used")
f:advance(30)
f.sim:leave(p.id)
f:advance(200)
p = f:join(1, "Nora")
p.x, p.z = 0, 5
f:advance(1)
assert(Catalog[seen()].id == "beer" and p.economy.remaining == 89)
f:action(p, "risk pocket 2", "danger")
f:advance(1)
assert(Catalog[seen()].id == "tide")
f:advance(Needs.delay)
assert(p.state.ragdoll and not seen() and not p.economy.effect)
f:advance(Needs.recovery)
assert(not p.state.ragdoll and not seen())

-- The optional symbol coexists with every other pose and rejects what it does not know.
for index in ipairs(Catalog) do
    local state = {floor = 0, mode = 2, wave = 0.5, sitting = true, look = p.state.look, duty = 3, car = 5, walk = 4,
                   emote = 7, influence = index}
    local copy = assert(Game.state.decode(Game.state.encode(state)))
    assert(copy.influence == index and copy.duty == 3 and copy.car == 5 and copy.walk == 4 and copy.emote == 7)
end
assert(Posture.encode({influence = 2}) == ":0000000002" and Posture.encode({}) == "")
-- A bandage shares that symbol, so it shows with and without an effect, in a seat and with a way of sitting.
for _, effect in ipairs({0, 1, #Catalog}) do
    for _, seat in ipairs({1, 3}) do
        local state = {floor = 0, mode = 2, wave = 0, sitting = true, look = p.state.look, car = 68, dressed = true,
                       influence = effect > 0 and effect or nil, legPose = seat}
        local copy = assert(Game.state.decode(Game.state.encode(state)))
        assert(copy.dressed and copy.influence == state.influence and copy.car == 68 and (copy.legPose or 1) == seat)
    end
end
-- A chosen way of sitting follows in a symbol of its own, with or without an effect.
for _, seat in ipairs({2, 3}) do
    for _, effect in ipairs({0, 2}) do
        local state = {floor = 0, mode = 2, wave = 0, sitting = true, look = p.state.look, legPose = seat,
                       influence = effect > 0 and effect or nil}
        local copy = assert(Game.state.decode(Game.state.encode(state)))
        assert(copy.legPose == seat and copy.influence == state.influence)
    end
end
assert(Posture.encode({legPose = 1}) == "" and Posture.encode({legPose = 3}) == ":0000000000003")
for _, tail in ipairs({":0000000000", ":00000000004", ":0000000000013", ":0000000000004", ":000000000_", ":00000000011", ":00000000", ":"}) do
    assert(not Game.state.decode("000" .. p.state.look .. tail), "Accepted " .. tail)
end
