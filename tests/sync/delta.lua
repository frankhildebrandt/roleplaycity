local Protocol = require("engine.protocol")
local Interest = require("engine.interest")
local game = {capacity = 128, visibility = 84, layout = {size = 32, extent = 250}, state = {}}
function game.state.encode(value) return value end
function game.state.decode(value) return value end
local sim = {game = game, count = 2, interest = Interest.new(32), world = {}, players = {}, tick = 0}
sim.present = sim.players
function sim.world:openDoorsNear() end
local function spawn(id)
    local p = {id = id, name = "Guest" .. id, x = 0, z = 0, yaw = 0, speed = 0, state = "init"}
    sim.players[id] = p
    sim.interest:update(p)
    return p
end
local observer, actor = spawn(1), spawn(128)
local initial, base = Protocol.snapshot(sim, observer)
local original = assert(Protocol.readSnapshot(initial, game))
local history = {[0] = original}

-- Use the same immutable reference across small steps, turns, long journeys and changes of state length.
local function send()
    sim.tick = sim.tick % 250 + 1
    sim.interest:update(actor)
    local packet = Protocol.snapshot(sim, observer, Protocol.rows(sim), base)
    local view = assert(Protocol.readSnapshot(packet, game, history))
    local p = assert(view.players[128])
    assert(p.name == actor.name and p.state == actor.state)
    assert(p.x == actor.x and p.z == actor.z and p.speed == actor.speed and p.yaw == actor.yaw)
    assert(original.players[128].x == 0 and original.players[128].state == "init")
    return packet
end
for _, step in ipairs({0, 1, 10, 127, 128, 255, 256, 2047, 2048, 32767, 32768, 84000}) do
    for _, turn in ipairs({0, 1, 127, 128, 3142}) do
        for _, speed in ipairs({0, 1550, 5800, 12750, 12751, 65535, 65536, 100000}) do
            for _, sign in ipairs({-1, 1}) do
                actor.x, actor.z = sign * step / 1000, step == 84000 and 0 or -sign * step / 1000
                actor.yaw, actor.speed = sign * turn / 1000, speed / 1000
                send()
            end
        end
    end
end

actor.x, actor.z, actor.speed = -1.1, 0.01, 3.25
for _, extra in ipairs({"i", "initial", "int", "it", "in-it", "A:2_B", string.rep("Y", 140)}) do
    actor.state = extra
    send()
end

-- Losing bytes anywhere in the binary tail must not turn it into a valid idle tick.
actor.state = "in12it"
local motion = send()
assert(motion:sub(1, 1) == "M")
for i = 1, #motion - 1 do assert(not Protocol.readSnapshot(motion:sub(1, i), game, history)) end
assert(not Protocol.readSnapshot(motion .. "!", game, history))
assert(not Protocol.readSnapshot(motion, game, {}))
local Delta = require("engine.delta")
for _, tick in ipairs({1, 255, 256, 65535, 65536, 16777216, 4294967296, 999999999999}) do
    local packet = Delta.motion(tick, 1, "")
    assert(#packet == 8 and Delta.tick(packet) == tick)
end
function sim.world:openDoorsNear(_, _, visit) visit(10) end
local data = send()
local tail = assert(data:find("\0", 1, true))
local prefix, change = data:sub(1, tail), data:sub(tail + 2)
for i = 1, #data - 1 do assert(not Protocol.readSnapshot(data:sub(1, i), game, history)) end
for _, broken in ipairs({
    data .. "!", data:gsub("B", "S", 1), prefix .. "\0", prefix .. "\2" .. change .. change,
    prefix .. "\1\255\255", prefix .. "\1\128\3", prefix .. "\1\128\12", prefix .. "\1\128\80",
    prefix .. "\1\255\32\3\2\0", prefix .. "\1\255\32\0\0\1!", prefix .. "\1\255\8\255\31",
    prefix .. "\1\2\0\0\0", prefix:sub(1, -2) .. "R 128\0\1" .. change,
}) do
    assert(not Protocol.readSnapshot(broken, game, history))
end
assert(Protocol.readSnapshot(data, game, history).players[128].state == actor.state)
