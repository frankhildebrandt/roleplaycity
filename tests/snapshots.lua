local Simulation = require("engine.simulation")
local Protocol = require("engine.protocol")
local Snapshots = require("engine.snapshots")
local Game = require("games.linden")

local sim = Simulation.new(Game)
for id = 1, 32 do sim:join(id, ("Guest%011d"):format(id)) end
local me = sim.players[1]
me.x, me.z = 0, 1
local door = assert(sim.world:nearDoor(me, Game.reach))
sim.world.open[door.id] = true
local encoder, decoder = Snapshots.new(), Snapshots.new()
local current = {tick = -1}

local function encode(tick)
    sim.tick = tick
    local parts = {}
    encoder:encode(sim, me, Protocol.rows(sim), function(data)
        assert(#data < 1200)
        parts[#parts + 1] = data
    end)
    return parts
end

local function read(data)
    local view = decoder:decode(data, Game, me.id, current.tick)
    if view then current = view end
    return view
end

-- Reordering, duplicates and a truncated part must never publish an incomplete view.
local first = encode(1)
assert(#first > 1)
for i = #first, 2, -1 do
    assert(not read(first[i]) and not read(first[i]))
end
assert(not read(first[1]:sub(1, -2)) and current.tick == -1)
local original = assert(read(first[1]))
assert(original.tick == 1 and original.open[door.id] and original.players[32])
assert(not read(first[1]))
encoder:ack(1)

-- Lose one part across a door closure and a departure, then overtake it with a new tick.
sim.world.open[door.id] = nil
sim:leave(32)
for _, p in pairs(sim.players) do
    p.name, p.state.mode = "Other" .. p.name:sub(6), 1
end
local lost = encode(2)
for i = 1, #lost - 1 do assert(not read(lost[i])) end
assert(current == original and current.count == 32 and current.open[door.id])
me.x = -1
local newer = encode(3)
assert(#newer > 1 and not read(newer[1]) and not read(lost[#lost]))
for i = 2, #newer do read(newer[i]) end
assert(current.tick == 3 and current.count == 31 and not current.players[32])
assert(not current.open[door.id] and current.players[1].x == -1 and current.players[1].state.mode == 1)
assert(original.players[1].x == 0 and original.players[1].state.mode == 2 and original.open[door.id])

-- A lost acknowledgement keeps tick 1 as the reference even after displaying tick 3.
for _, p in pairs(sim.players) do
    p.name, p.state.mode = "Guest" .. p.name:sub(6), 2
end
me.x = 0.125
local delta = encode(4)
assert(#delta == 1 and #delta[1] < 64 and read(delta[1]))
assert(current.players[1].x == 0.125 and current.players[1].state.mode == 2 and not current.players[32])
encoder:ack(4)
encoder:ack(1)
encoder:ack(999)

-- Reject unknown references, conflicting rows, missing self and impossible part lengths.
for _, invalid in ipairs({
    "S 5 31 0\n", "S 5 31 4\nM 1 0 0 0 0\nR 1", "S 5 31 4\nR 1",
    "S 5 31 4\nM 32 0 0 0 0", "S 5 31 4\nR 32", "S 5 30 4\n",
    "F 5 0 1200\nX", "F 5 2 65537\nX", "F 5 2 1154\nX", "F 5 3 1153\nX",
}) do
    assert(not read(invalid) and current.tick == 4)
end

-- Expired acknowledgements fall back to a complete, independently decodable snapshot.
for tick = 10, 100, 6 do
    local idle = encode(tick)
    assert(#idle == 1 and idle[1]:sub(1, 1) == "M" and idle[1]:byte(7) == tick - 4 and read(idle[1]))
end
local refresh = encode(106)
assert(#refresh > 1)
decoder = Snapshots.new()
for _, data in ipairs(refresh) do read(data) end
assert(current.tick == 106 and current.count == 31 and current.players[1].x == 0.125)

-- Exercise the widest header with enough door rows to span ten full parts.
function sim.world:openDoorsNear(_, _, visit)
    for id = 1, 2000 do visit(id) end
end
local wide = encode(999999999999)
assert(#wide > 10)
for _, data in ipairs(wide) do read(data) end
assert(current.tick == sim.tick and current.open[2000] and current.players[31])

-- A missing application receipt does not cause a burst. After one second offer the latest state.
encoder, decoder, current = Snapshots.new(), Snapshots.new(), {tick = -1}
assert(#encode(120) > 1 and #encode(179) == 0)
me.x = -3
for _, data in ipairs(encode(180)) do read(data) end
assert(current.tick == 180 and current.players[me.id].x == -3)
encoder:ack(120)
local late = encode(182)
assert(#late == 1 and late[1]:sub(1, 1) == "M", "Accept a late but retained confirmation")
encoder:ack(180)
assert(#encode(184) == 1)
