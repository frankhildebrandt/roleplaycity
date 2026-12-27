local Game = require("games.linden")
local Protocol = require("engine.protocol")
local Simulation = require("engine.simulation")

assert(Protocol.readJoin(Game, Protocol.join(Game, "Frank-01")) == "Frank-01")
for _, message in ipairs({"join 0 linden Frank", "join 1 other Frank", "join 1 linden A\nB",
                           "join 1 linden abcdefghijklmnopq", "", "welcome 1"}) do
    assert(not Protocol.readJoin(Game, message))
end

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
b.x = 43
sim:step()
assert(Protocol.readSnapshot(Protocol.snapshot(sim, a), Game).players[b.id])
b.x = 200
sim:step()
assert(not Protocol.readSnapshot(Protocol.snapshot(sim, a), Game).players[b.id])
assert(not next(Protocol.readSnapshot(Protocol.snapshot(sim, b), Game).open))
for _, message in ipairs({"", "S 1 4\nP 17 A 0 0 0 0 2 0", "S 1 4\nP 2 A 0 0 0 0 9 0",
                           "S 1 4\nP 2 A 999999999 0 0 0 1 0", "S 1 4\nD bogus"}) do
    assert(not Protocol.readSnapshot(message, Game))
end
