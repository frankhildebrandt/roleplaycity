local Game = require("games.linden")
local Simulation = require("engine.simulation")
local sim = Simulation.new(Game)
local world = sim.world
local a, b = sim:join(1, "Anna"), sim:join(2, "Ben")
assert(sim.count == 2 and not sim:join(1, "Eva"))
local spawns = {}
for id = 1, Game.capacity do
    local spawn = Game.spawn(id, "Test")
    for _, other in ipairs(spawns) do
        assert((spawn.x - other.x)^2 + (spawn.z - other.z)^2 > (Game.radius * 2)^2)
    end
    spawns[id] = spawn
    assert(not world:blocked(spawn.x, spawn.z, Game.radius), "Blocked spawn " .. id)
end
assert(not sim:action(a, "use"), "Distant use must fail")
assert(not sim:action(a, "invented"))

a.x, a.z, b.x, b.z = 0, 2, 0, 3
local door = assert(world:nearDoor(a, Game.reach))
assert(world:trace({x = 0, y = 1, z = 2}, {x = 0, y = 1, z = -2}) < 0.5)
world:move(a, 0, -6, Game.radius)
assert(a.z > 0 and a.z < 0.6, "Closed door must block")
assert(sim:action(a, "use") and world.open[door.id])
assert(not sim:action(a, "use"), "Debounce")
world:move(a, 0, -a.z, Game.radius)
assert(not world:toggle(door, sim.players, Game.radius), "Do not close on a player")
world:move(a, 0, -2, Game.radius)
assert(Game.location(world, a) == "Café Linde")
assert(world:trace({x = 0, y = 1, z = 2}, {x = 0, y = 1, z = -2}) == 1)
local throughDoor = Game.voice.gain(world, a, b)
assert(throughDoor > 0 and throughDoor < 1)
assert(world:toggle(door, sim.players, Game.radius))
local muffled = Game.voice.gain(world, a, b)
assert(muffled > 0 and muffled < throughDoor / 2, "A closed door must dampen the voice")
a.state.mode = 1
assert(Game.voice.gain(world, a, b) == 0, "A whisper must stay in the room")
a.state.mode = 2
b.x, b.z = 1, -2
assert(Game.voice.gain(world, a, b) == 1)
world:move(a, 0, -1, Game.radius)
world:move(a, 100, 0, Game.radius)
assert(a.x > 2.6 and a.x < 3.15, "Must stop in front of the right-hand table")
assert(not world:blocked(a.x, a.z, Game.radius) and world:blocked(a.x + 0.16, a.z, Game.radius))

a.x, a.z, b.x, b.z = 0, 5, 0, 5
for mode, voice in ipairs(Game.voice.modes) do
    a.state.mode = mode
    b.x = voice.range / 2
    assert(Game.voice.gain(world, a, b) > 0 and Game.voice.gain(world, a, b) < 1)
    b.x = voice.range
    assert(Game.voice.gain(world, a, b) == 0)
end

a.x, a.z = 0, 16
world:move(a, 0, 10, Game.radius)
assert(a.z < 17.25, "Canal rail")
a.x = 22
world:move(a, 0, 10, Game.radius)
assert(a.z > 24, "Bridge crosses streaming boundary")
assert(world.grid:at(a.x, a.z).j == 1)
assert(world.grid:at(-24.01, -24.01).i == -1)
assert(world:blocked(world.grid.edge, 0, Game.radius))
local previous = world.grid:at(0, 0)
world.grid:prune({{x = 2400, z = 2400}}, 2)
assert(not next(world.grid.cache))
assert(world.grid:at(0, 0) ~= previous)
assert(world.grid:at(0, 0).doors[2].id == door.id)

sim:input(a, {x = 1, z = 0, run = true})
local start = a.x
for _ = 1, 120 do sim:step() end
assert(a.x > start and a.x - start < 1.5, "Expired input must stop movement")
sim:leave(1)
assert(sim.count == 1)
sim:leave(2)
assert(not next(sim.interest.bins))
