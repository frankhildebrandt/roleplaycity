local Game = require("games.linden")
local Protocol = require("engine.protocol")
local Simulation = require("engine.simulation")

assert(Protocol.readJoin(Game, Protocol.join(Game, "Frank-01")) == "Frank-01")
for _, message in ipairs({"join 0 linden Frank", "join 4 linden Frank", "join 5 other Frank", "join 5 linden A\nB",
    "join 5 linden abcdefghijklmnopq", "join 6 linden Frank", "join 7 linden Frank", "join 8 linden Frank", "join 9 linden Frank", "join 10 linden Frank", "join 11 linden Frank",
    "", "welcome 1"}) do
    assert(not Protocol.readJoin(Game, message))
end

assert(not Protocol.readJoin(Game, Protocol.join(Game, "Frank") .. "\n"))
assert(not Protocol.readJoin(Game, Protocol.join(Game, "F") .. string.rep("a", 16)))
assert(not Protocol.readJoin(Game, Protocol.join({id = "elsewhere"}, "Frank")))

local move = Protocol.readMove(Protocol.move(1, 1, true))
assert(math.abs(move.x^2 + move.z^2 - 1) < 0.00001 and move.run)
for _, message in ipairs({"1001 0 1", "nan 0 1", "1.5 0 1", "1 0 -2", "", "0 0 0 1"}) do
    assert(not Protocol.readMove(message))
end

local sim = Simulation.new(Game)
local a, b = sim:join(1, "Max"), sim:join(2, "Ina")
a.x, a.z = 0, 1
assert(sim:action(a, "use"))
local door = sim.world:nearDoor(a, Game.reach)
local state = Protocol.readSnapshot(Protocol.snapshot(sim, b), Game)
assert(state.count == 2 and state.players[a.id].name == "Max" and state.open[door.id])
assert(state.players[a.id].state.look == a.state.look)
Game.characters.join(a)
local anonymous = Protocol.snapshot(sim, b)
assert(not anonymous:find("Max", 1, true))
assert(Protocol.readSnapshot(anonymous, Game).players[a.id].name == a.publicName and a.name == "Max")
b.x = 43
sim:step()
assert(Protocol.readSnapshot(Protocol.snapshot(sim, a), Game).players[b.id])
b.x = 200
sim:step()
assert(not Protocol.readSnapshot(Protocol.snapshot(sim, a), Game).players[b.id])
assert(not next(Protocol.readSnapshot(Protocol.snapshot(sim, b), Game).open))
local prefix = "S 1 4\nP 2 A 0 0 0 0 "
local code = a.state.look
assert(Protocol.readSnapshot(prefix .. "008" .. code, Game))
for level = 0, 4 do
    for mode = 1, 3 do
        for flags = 0, 7 do
            for _, ms in ipairs({0, 1, 333, 999, 1000, 1999, 2000}) do
                local device = flags % 4 > 0 and flags % 4 or nil
                local data = Game.state.encode({floor = level, mode = mode, wave = ms / 1000,
                                                sitting = flags >= 4, look = code, device = device})
                local person = Protocol.readSnapshot(prefix .. data, Game).players[2].state
                assert(#data == #code + 3 and person.floor == level and person.mode == mode and person.wave == ms / 1000)
                assert(person.sitting == (flags >= 4) and person.look == code and person.device == device)
            end
        end
    end
end
for _, message in ipairs({
    "", "S 1 4\nD bogus", "S 1 4\nP 129 A 0 0 0 0 008" .. code,
    "S 1 4\nP 2 A 999999999 0 0 0 004" .. code, prefix .. "___" .. code,
    prefix .. ":20" .. code, prefix .. "0:0" .. code, prefix .. "02:" .. code,
    prefix .. "02:0:0:4010700VVVVVVOOOOOF2", prefix .. "020001113121165566222",
    prefix .. "008" .. code .. "3", prefix .. "008_" .. code:sub(2),
}) do
    assert(not Protocol.readSnapshot(message, Game))
end

-- A game may omit proximity voice, interactions and custom replicated data.
local minimal = {
    id = "empty", capacity = 2, visibility = 50,
    layout = {size = 32, extent = 1, generate = function() end},
    spawn = function(id, name) return {id = id, name = name, x = 0, z = 0, yaw = 0, speed = 0} end,
    step = function() end,
}
local empty = Simulation.new(minimal)
local player = empty:join(1, "Peer")
empty:join(2, "Listener")
empty:step()
assert(not empty:action(player, "use"))
local state = Protocol.readSnapshot(Protocol.snapshot(empty, player), minimal)
assert(state.count == 2 and state.players[1].state == nil)
empty:voice(player, opus.Encoder.new():encode(string.rep("\0", opus.samples * 2)), function()
    error("Unexpected voice forwarding in a game without voice")
end)

require("tests.snapshots")
require("tests.sync.delta")
require("tests.sync.audience")
require("tests.sync.input")
