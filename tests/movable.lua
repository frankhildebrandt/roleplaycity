local Game = require("games.linden")
local Simulation = require("engine.simulation")
local Gravity = require("games.linden.gravity")
local sim = Simulation.new(Game)
local world = sim.world
local actor = sim:join(1, "Nora")

local function tick(n, input)
    for _ = 1, n do
        sim:input(actor, input)
        sim:step()
    end
end

local function layOut()
    local chair
    for _, body in ipairs(world.dynamic.list) do
        if body.item.shape.id == "bugholzstuhl" and math.abs(body.x + 5.06) < 0.02 and body.z > 2 then
            chair = body
            break
        end
    end
    return assert(chair)
end

local chair = layOut()
local home = chair.home
actor.x, actor.z, actor.yaw = chair.x, chair.z + 1.05, 0
tick(1)
assert(world:blocked(chair.x, chair.z, Game.radius))
assert(sim:action(actor, "take") and actor.state.carry == chair.id)
assert(not Game.action(world, actor, sim.players, "travel:kai"))
assert(not Game.action(world, actor, sim.players, "jump"))
tick(25)
assert(chair.x == home.x and chair.z == home.z)
tick(75)
assert(chair.held == actor.id and chair.y > 1 and world.dynamic.hidden[chair.item])
local visitor = sim:join(2, "Emil")
visitor.x, visitor.z, visitor.yaw = actor.x, actor.z + 0.8, 0
assert(not sim:action(visitor, "take"))
sim:leave(2)
assert(sim:action(actor, "rotate"))
tick(10)
assert(math.abs(chair.qy-math.sin(math.pi/8)) < 0.01)
tick(75, {x=0, z=1})
tick(10)
assert(actor.z > home.z + 2 and chair.z > actor.z)
assert(sim:action(actor, "take"))
tick(240)
assert(not actor.state.carry and not chair.held and chair.asleep)
assert(math.abs(chair.y-chair.h/2) < 0.02 and not world.props.solver.scene)
assert(not world:blocked(home.x, home.z, Game.radius) and world:blocked(chair.x, chair.z, Game.radius))

-- A disconnect mid-carry releases the body and never resets its placement.
assert(sim:action(actor, "take"))
tick(100)
sim:leave(actor.id)
for _ = 1, 300 do sim:step() end
assert(not chair.held and chair.asleep and chair.z > home.z + 1)
local restart = Simulation.new(Game)
local original = restart.world.dynamic.list[chair.id]
assert(home.x == original.x and home.z == original.z and original.asleep)

-- Try the same collision at walking and sprinting speed in a clear part of the plaza.
local function bump(control, run)
    sim = Simulation.new(Game)
    world, actor = sim.world, sim:join(1, "Nora")
    local body = layOut()
    world.dynamic:set(body.id, 0, body.h/2, 6, 0, 0, 0, 1, nil, true)
    actor.x, actor.z, actor.yaw = 0, 6.59, 0
    actor.speed = run and 7.6 or 1.55
    tick(3, {control=control, run=run, x=0, z=-1})
    tick(390)
    assert(body.asleep and body.z < 6 and body.y > 0.19, ("Collision sleep=%s z=%.5f y=%.5f actor=%.5f"):format(tostring(body.asleep),body.z,body.y,actor.z))
    return 1-2*(body.qx^2 + body.qz^2)
end
assert(bump(false, false) > 0.96)
assert(math.abs(bump(true, true)) < 0.1)

-- Measure travel with ordinary server inputs, independently of the animation clips.
for _, pace in ipairs({{nil, nil, 1.55}, {true, false, 3.25}, {false, true, 5.8}, {true, true, 7.6}}) do
    actor.x, actor.z = -108, 88
    local input = {x=0, z=-1, control=pace[1], run=pace[2]}
    tick(60, input)
    local start = actor.z
    tick(60, input)
    assert(math.abs(start-actor.z-pace[3]) < 0.001 and math.abs(actor.speed-pace[3]) < 0.001)
end

-- A manual fall is reversible, an impact keeps the player down for the recovery interval.
assert(sim:action(actor, "fall") and actor.state.ragdoll)
tick(10)
assert(sim:action(actor, "fall") and not actor.state.ragdoll)
tick(10)
assert(sim:action(actor, "jump"))
tick(12)
assert(actor.state.lift > 0.4)
tick(70)
assert(not actor.state.lift and not actor.state.ragdoll)
Gravity.step(world, actor, world:height(actor.x, actor.z)+4, sim.dt, Game.radius)
tick(64)
assert(actor.state.ragdoll and actor.state.impact > 6.5 and not sim:action(actor, "fall"))
tick(200)
assert(not actor.state.ragdoll)
