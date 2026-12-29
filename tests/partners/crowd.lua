local Fixture = require("tests.economy.fixture")
local Game = require("games.linden")
local Protocol = require("engine.protocol")
local Catalog = require("games.linden.partners.catalog")
local State = require("games.linden.partners.state")
local f = Fixture.new()
local sim = f.sim
local total = Game.capacity
for id = 1, total do
    f:join(id, string.char(65+math.floor(id/26), 97+id%26) .. "a")
end
sim.tick = State.period - 10

-- Pair the lowest slot with the highest and keep every transaction on the same simulation tick.
for i = 1, total/2 do
    local j = total+1-i
    local a, b = sim.players[i], sim.players[j]
    local x, z = (i-1)%8*2-7.5, 9.65+math.floor((i-1)/8)
    a.x, b.x, a.z, b.z = x, x+1, z, z
    sim.interest:update(a)
    sim.interest:update(b)
    sim.service:receive(a, ("partners offer %d %d %s give pocket water %d"):format(j, sim.tick, b.publicName, a.economy.revision))
    local request = assert(f.inbox[j].partners.current)
    assert(request.key == f.inbox[i].partners.current.key)
    sim.service:receive(b, "partners accept " .. request.key)
end

-- Check both sides in a full snapshot before and after the clock rolls over.
local function snapshot(passed)
    local view = assert(Protocol.readSnapshot(Protocol.snapshot(sim, sim.players[total]), Game))
    for id = 1, total do
        local p = assert(view.players[id].state.partner)
        assert(p.peer == total+1-id and p.lead == (id <= total/2) and p.passed == passed)
        assert(p.start == State.period-10 and p.action == "water")
    end
end

snapshot(false)
for i = 1, Catalog.contact+6 do sim:step() end
snapshot(true)
for i = 1, Catalog.duration("water")-Catalog.contact do sim:step() end
assert(not next(sim.service.partners.active))
for id, player in pairs(sim.players) do
    local inbox = f.inbox[id].partners
    assert(not player.partnership and not player.state.partner and not inbox.current)
    assert(inbox.receipt and inbox.receipt == f.inbox[total+1-id].partners.receipt)
    assert((player.economy.pocket.water or 0) == (id <= total/2 and 0 or 2))
end
