local Simulation = require("engine.simulation")
local Protocol = require("engine.protocol")
local Snapshots = require("engine.snapshots")
local Game = require("games.linden")
local Signal = require("tests.signal")

-- Model a full crowd entirely in memory, without hosts, sockets or audio devices.
local sim = Simulation.new(Game)
assert(Game.capacity == 128)
for id = 1, Game.capacity do
    assert(sim:join(id, ("Visitor%09d"):format(id)))
end
assert(sim.count == Game.capacity and not sim:join(Game.capacity + 1, "Extra"))

local first, last = sim.players[1], sim.players[128]
local rows = Protocol.rows(sim)
for _, point in pairs(sim.players) do
    local view = assert(Protocol.readSnapshot(Protocol.snapshot(sim, point, rows), Game))
    for id, p in pairs(sim.players) do
        assert(view.players[id].name == p.name and view.players[id].state.look == p.state.look)
    end
end

-- Count serialized bytes for one observer, including all part headers.
local encoder, decoder = Snapshots.new(), Snapshots.new()
local previous, peak = -1, 0
local function sample(steps)
    for _ = 1, steps do sim:step() end
    local bytes, parts, view = 0, 0, nil
    encoder:encode(sim, first, Protocol.rows(sim), function(data)
        assert(#data < 1200 and not view)
        bytes, parts, peak = bytes + #data, parts + 1, math.max(peak, #data)
        view = decoder:decode(data, Game, first.id, previous)
    end)
    assert(view and view.tick == sim.tick and view.count == sim.count)
    previous = view.tick
    encoder:ack(view.tick)
    return view, bytes, parts
end

-- Use the longest legal state on every row in the offline model, including the last jewellery bit and posture.
local Look = require("games.linden.character.look")
local Collection = require("games.linden.character.collection")
for _, p in pairs(sim.players) do
    local look = Look.decode(p.state.look)
    look.hair, look.beardCut, look.ringR5 = Look.limits.hair, Look.limits.beardCut, Look.limits.ringR5
    for _, key in ipairs(Collection.fields) do look[key] = Look.limits[key] end
    p.state.look, p.state.walk = Look.encode(look), 6
    local packed = Game.state.encode(p.state)
    assert(#packed <= Protocol.stateLimit and Game.state.decode(packed).look == p.state.look)
end
local initial, full, chunks = sample(0)
for id, p in pairs(sim.players) do assert(initial.players[id].state.look == p.state.look) end
assert(chunks > 1)
for _, p in pairs(sim.players) do sim:input(p, {x = 0, z = 1}) end
local moving, motion, parts = sample(3)
assert(motion < full / 2 and parts == 1, "The whole crowd must be able to start walking in one packet")
for id, p in pairs(sim.players) do
    local copy = moving.players[id]
    assert(copy.z > initial.players[id].z and copy.speed > 0 and math.abs(copy.z - p.z) < 0.001)
end
local stopped = sample(15)
local resting, idle, small = sample(3)
assert(small == 1 and idle < 96)
for id, p in pairs(sim.players) do
    assert(stopped.players[id].speed == 0 and math.abs(resting.players[id].z - p.z) < 0.001)
end

-- The highest slot must fit in the voice prefix and obey the same spatial filter.
first.x, first.z, last.x, last.z = -0.5, 52, 0.5, 52
sample(3)
local packet = opus.Encoder.new():encode(Signal.frame(34))
local heard = 0
sim:voice(last, packet, function(id, frame)
    assert(id == 1 and frame:byte(1) == 128 and frame:byte(2) > 0 and frame:byte(3) == 45 and frame:sub(4) == packet)
    heard = heard + 1
end, nil, 45)
assert(heard == 1)
last.x, last.z = 1400, 1400
assert(not sample(3).players[128])
local isolated = assert(Protocol.readSnapshot(Protocol.snapshot(sim, last), Game))
assert(isolated.count == 128 and isolated.players[128] and not isolated.players[1])
sim:voice(last, packet, function() error("Voice escaped the isolated position") end)
last.x, last.z = 0.5, 52
assert(sample(3).players[128].name == last.name)
sim:leave(128)
local departed = sample(3)
assert(departed.count == 127 and not departed.players[128])
local replacement = assert(sim:join(128, "Back"))
local back = sample(3).players[128]
assert(back.name == "Back" and back.state.look == replacement.state.look)
print(("Offline, 128 players, %d bytes full (%d parts), %d moving, %d idle, %d peak part")
    :format(full, chunks, motion, idle, peak))
