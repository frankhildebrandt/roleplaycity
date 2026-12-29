local fixture = require("tests.partners.fixture")
local Catalog = require("games.linden.partners.catalog")
local Record = require("games.linden.economy.record")
local Goods = require("games.linden.economy.goods")
local Game = require("games.linden")

-- One article travels at hand contact, exactly once, through the regular pocket/backpack limits.
local f, a, b, one, two = fixture()
local old = a.economy.revision
local offer = "give pocket water " .. old
local key = f:start(offer)
assert(a.state.partner and not a.state.partner.passed and two.current.action == "water")
f:update(Catalog.contact-1)
assert(a.economy.pocket.water == 1 and b.economy.pocket.water == 1)
f:update(1)
assert(not a.economy.pocket.water and b.economy.pocket.water == 2)
assert(a.economy.revision == old+1 and b.economy.revision == old+1)
assert(a.state.partner.passed and b.state.partner.passed and one.receipt == key and two.receipt == key)
assert(f:snapshot()[b.id].state.partner.passed)
f:update(6)
f:request(b, "accept " .. key)
f:request(b, "cancel " .. key)
f:done()
f:update(180)
f:request(a, f:payload(b, offer))
f:done()
assert(not a.economy.pocket.water and b.economy.pocket.water == 2)

-- Read both stored profiles before any disconnect or checkpoint.
for _, p in ipairs({a, b}) do
    local restored = Game.spawn(p.id, p.name)
    assert(Game.profile.restore(f.sim.world, restored, {}, f.store:read(p.name), Game.radius))
    assert(Record.encode(p.economy) == Record.encode(restored.economy) and not restored.state.partner)
end

for _, good in ipairs(Goods) do
    f, a, b = fixture()
    a.economy.pack = {[good.id] = 2}
    b.economy.pocket, b.economy.pack = {water = 3, bread = 2}, {}
    f:start("give pack " .. good.id .. " " .. a.economy.revision)
    assert(a.state.partner.action == Catalog.prop(good.id))
    f:update(Catalog.contact)
    assert(a.economy.pack[good.id] == 1 and b.economy.pack[good.id] == 1)
    assert(not b.economy.effect and b.economy.pocket.water == 3)
end

for _, request in ipairs({"give locker bread 1", "give pocket bread 0", "give pocket water 01",
    "give pack water 1", "give pocket water 1 4", "give pocket cash 1", "give bank water 1", "invalid"}) do
    f, a, b = fixture()
    a.economy.locker = {bread = 1}
    f:request(a, f:payload(b, request))
    f:done()
end

-- Receipt, source and destination revisions all remain unchanged if persistence fails.
for _, failure in ipairs({function() return false end, function() error("store unavailable") end}) do
    f, a, b, one, two = fixture()
    local source, target = a.economy, b.economy
    local first, second = f.store:read(a.name), f.store:read(b.name)
    f.store.writePair = failure
    f:start(offer)
    f:update(Catalog.contact)
    f:done()
    assert(a.economy == source and b.economy == target and not one.receipt and not two.receipt)
    assert(f.store:read(a.name) == first and f.store:read(b.name) == second)
    assert(one.notice.text:match("Speichern") and two.notice.text == one.notice.text)
end

-- The original choice never reserves a stack, overrides a later purchase or reaches into a locker.
for _, cause in ipairs({"full", "changed", "cancel", "offline", "walk", "door", "reset"}) do
    f, a, b, one, two = fixture()
    key = f:start(offer)
    f:update(Catalog.contact-1)
    if cause == "full" then
        b.economy.pocket = {water = 3, bread = 2}
        b.economy.pack = {water = 8}
    elseif cause == "changed" then
        a.economy.revision = Record.next(a.economy)
    elseif cause == "cancel" then
        f:request(a, "cancel " .. key)
    elseif cause == "offline" then
        f.sim:leave(a.id)
    elseif cause == "walk" then
        b.x = b.x + 0.01
    elseif cause == "door" then
        f.sim.world.trace = function() return 0.5 end
    elseif cause == "reset" then
        b.resetGranted = true
        assert(Game.characters.request(f.sim, b, "reset 32 " .. b.state.look .. " Ava Nord") == "reset")
        assert(not f.sim.players[b.id].partnership)
    end
    f:update(1)
    f:done()
    assert(not one.receipt and not two.receipt and a.economy.pocket.water == 1)
    assert(b.economy.pocket.water == (cause == "full" and 3 or 1))
end
