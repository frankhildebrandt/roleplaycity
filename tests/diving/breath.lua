local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local Simulation = require("engine.simulation")
local Breath = require("games.linden.diving.breath")
local Flight = require("games.linden.admin.flight")
local Shore = require("games.linden.diving.shore")
local site = require("games.linden.places.dives")[5]
local sim = Simulation.new(Game)
local world, p, q = sim.world, sim:join(1, "Mira"), sim:join(2, "Nora")
local down, up = {x=0,z=0,control=true}, {x=0,z=0,control=true,run=true}
local function advance(count, move)
    for i = 1, count do
        if move then sim:input(p, move) end
        sim:step()
    end
end

p.x, p.z, p.yaw = site.x, site.z, -site.yaw
local out = {x=1,z=0,run=true}
advance(1100, out)
assert(p.state.depth == 0 and p.shore and p.speed <= 2.101)
p.x, p.z = site.dive.x, site.dive.z
advance(90, down)
local depth, air = p.state.depth, p.state.air
assert(depth > 1.8 and air < 1)
assert(Flight.set(sim, p, "fly") == "busy" and not p.flight)
local protected = {admin = {immortal = true}, blackout = 2,
    state = {depth = depth, air = 0, tank = 0.4}, speed = 0}
assert(not Breath.step(protected, 1))
assert(protected.state.air == 1 and protected.state.tank == 0.4 and not protected.blackout)
protected.admin = nil
Breath.step(protected, 1)
assert(protected.state.tank < 0.4 and protected.state.air == 1)
advance(60)
assert(p.state.depth > depth and p.state.depth < depth+0.4 and p.state.air < air)
depth = p.state.depth
advance(75)
assert(p.state.depth == depth and p.speed == 0, "Expired movement kept descending")
advance(360, up)
assert(p.state.depth == 0 and p.state.air == 1)

-- A tiny remaining fill must not grant an extra tick of air or recharge while surfaced.
p.state.tank = 0.00001
advance(1, down)
assert(p.state.air < 1 and p.state.tank == 0)
advance(30, up)
assert(p.state.air == 1 and p.state.tank == 0)
p.state.tank = nil
advance(160, down)
p.state.air, p.move = 0.0001, nil
advance(3)
assert(p.state.air == 0 and p.state.stroke == -1)
advance(170, down)
assert(p.state.depth == 0 and p.state.air > 0 and p.state.air < Breath.warning)
advance(600, down)
assert(p.state.air == 1 and p.state.depth == 0)
advance(1, {x=0,z=0})

-- A buddy must bring a working cylinder, approach in 3D and give up a measured share.
advance(480, down)
assert(p.state.depth > 6)
p.state.air, p.move = 0.19, nil
q.x, q.z, q.state.air, q.state.depth = p.x+1, p.z, 1, 0
assert(not Game.action(world, q, sim.players, "use"))
q.state.tank = 0.5
assert(not Game.action(world, q, sim.players, "use"))
q.state.depth = p.state.depth
assert(Game.interaction(world, q, sim.players) == "air" and sim:action(q, "use"))
assert(p.state.air == 0.75 and q.state.tank == 0.4 and not Game.action(world, q, sim.players, "use"))
assert(math.abs(world.groundHeight(p, p.x, p.z) - Shore.base(p, p.x, p.z)) < 1e-6)

-- A blackout at depth outlasts the automatic ascent. Avoid an occupied entry point on rescue.
local landing = p.shore
q.x, q.z, q.state.depth = landing.x, landing.z, nil
p.state.air = 0
advance(215, down)
assert(p.state.ragdoll and p.down and not p.state.depth and not p.wading)
assert((q.x-p.x)^2 + (q.z-p.z)^2 >= (2*Game.radius)^2 and not world:blocked(p.x,p.z,Game.radius))
assert(not sim:action(p, "fall"))
advance(615)
assert(not p.state.ragdoll and not p.state.air and not p.down)

-- Without a free landing, swimmers still come ashore on the island they dived from.
for _, island in ipairs(Atlas.islands) do
    p.x, p.z, p.shore = island.port.x, island.port.z, nil
    assert(Shore.rescue(world, p, Game.radius))
    assert((p.x-island.refuge.x)^2 + (p.z-island.refuge.z)^2 < 16)
end
