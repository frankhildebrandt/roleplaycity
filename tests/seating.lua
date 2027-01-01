local Game = require("games.linden")
local Simulation = require("engine.simulation")
local sim = Simulation.new(Game)
local world, players = sim.world, sim.players
local a, b = sim:join(1, "Anna"), sim:join(2, "Ben")

local function tick()
    for _ = 1, 10 do sim:step() end
end

a.x, a.z, b.x, b.z = -2.1, -2.6, -2.1, -2.6
assert(Game.interaction(world, a, players) == "sit")
assert(sim:action(a, "use") and a.state.sitting)
assert(not sim:action(b, "use"), "Two players must never claim the same chair")
local x, z, yaw = a.x, a.z, a.yaw
sim:input(a, {x = 0, z = 1, run = true})
tick()
assert(a.x == x and a.z == z and a.speed == 0, "Walking while seated")
assert(sim:action(a, "wave") and a.yaw == yaw)
b.x = -5.4
assert(sim:action(b, "use") and b.yaw == -yaw and Game.voice.gain(world, a, b) > 0.9)
tick()
assert(Game.interaction(world, a, players) == "stand")
assert(sim:action(a, "use") and not a.state.sitting)
assert(a.x == -2.1 and a.z == -2.6 and not world:blocked(a.x, a.z, Game.radius))
sim:leave(2)
a.x, a.z = -5.4, -2.6
tick()
assert(sim:action(a, "use"), "A departing player must free the seat")
b = sim:join(2, "Clara")
b.x, b.z = 48 - 5.5, -3.1
tick()
assert(sim:action(b, "use") and b.state.sitting and b.yaw == 0)
assert(Game.location(world, b) == "Brunnenplatz")
tick()
assert(sim:action(b, "use") and not world:blocked(b.x, b.z, Game.radius))

-- A remote character must sit on the seat in the same frame the seated pose starts.
local actors = require("engine.client.actors").new(require("games.linden.client").snap)
local sent = 0
local function renderState(x, sitting)
    local states = {{id = 1, name = "Anna", x = x, z = 2, yaw = x, speed = 0, state = {sitting = sitting}}}
    sent = sent + 3
    for _ = 1, sitting and 1 or 3 do actors:update(states, 1/60, sent) end
    return actors.visible[1]
end
renderState(0, false)
local moving = renderState(0.1, false)
assert(moving.x > 0 and moving.x < 0.1)
local seated = renderState(1.1, true)
assert(math.abs(seated.x - 1.1) < 0.001 and math.abs(seated.yaw - 1.1) < 0.001)
assert(math.abs(renderState(0.1, false).x - 0.1) < 0.001)
require("tests.seat_headings")
