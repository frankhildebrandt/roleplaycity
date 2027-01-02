local Protocol = require("engine.protocol")
local Snapshots = require("engine.snapshots")
local Interest = require("engine.interest")

local game = {visibility = 84, capacity = 128, layout = {size = 32, extent = 250}}
local sim = {game = game, interest = Interest.new(32), count = 3, world = {}, players = {}}
sim.present = sim.players
function sim.world:openDoorsNear(p, radius, visit)
    if p.x < 0 and not self.closed then visit(10) end
end
for id, x in ipairs({-1, 1, 84}) do
    local p = {id = id, name = "Peer" .. id, x = x, z = 0, yaw = 0, speed = 0}
    p.encoder, p.receiver = Snapshots.new(), Snapshots.new()
    sim.players[id] = p
end
local a, b, guest = unpack(sim.players)

-- Two observers can share the new set without having shared the old set, and vice versa.
local function deliver(tick, x)
    guest.x, sim.tick = x, tick
    for _, p in ipairs(sim.players) do sim.interest:update(p) end
    local frame = Protocol.rows(sim)
    for _, p in ipairs({a, b}) do
        local received
        p.encoder:encode(sim, p, frame, function(packet)
            received = p.receiver:decode(packet, game, p.id, p.view and p.view.tick or -1)
        end)
        if received then
            local _, ack = Protocol.readMove(Protocol.receipt(received.tick))
            p.encoder:ack(ack)
            assert(p.encoder.confirmed == tick)
            p.view = received
        end
        assert((p.view.open[10] or false) == (p == a and not sim.world.closed))
        local expected = {}
        sim.interest:near(p, game.visibility, function(other) expected[other.id] = true end)
        for id, other in pairs(p.view.players) do
            assert(expected[id] and math.abs(other.x - sim.players[id].x) < 0.00051)
            expected[id] = nil
        end
        assert(not next(expected))
    end
end

deliver(65532, 84)
deliver(65534, 83)
deliver(65536, -84)
deliver(65538, 0)
a.encoder:ack(65534)
a.encoder:ack(3)
assert(a.encoder.confirmed == 65538)
deliver(65540, 0)
deliver(65542, 0)
assert(a.view.tick == 65540 and b.view.tick == 65540)
sim.world.closed = true
deliver(65544, 0)
assert(a.view.tick == 65544 and b.view.tick == 65540)
deliver(65546, 0)
assert(b.view.tick == 65546)
deliver(65548, 83.0001)
assert(not a.view.players[3] and b.view.players[3].x == 83)
