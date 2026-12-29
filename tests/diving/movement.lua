local Game = require("games.linden")
local Stations = require("games.linden.diving.stations")
local Shore = require("games.linden.diving.shore")
local Simulation = require("engine.simulation")
local World = require("engine.world")
local world = World.new(Game.layout)
local dt, down, up = Simulation.dt, {x=0, z=0, control=true}, {x=0, z=0, control=true, run=true}

local function go(p, move, seconds, reached)
    for _ = 1, math.ceil(seconds/dt) do
        Game.step(world, p, move, dt)
        if reached and reached(p.state) then return true end
    end
    return not reached
end

local function use(p)
    return Game.action(world, p, {p}, "use")
end

-- Walk to the buoy and back without teleporting between exercise phases.
for _, rack in ipairs(Stations) do
    local p, site = Game.spawn(1, "Mira"), rack.site
    local state, code = p.state, p.state.look
    local dx, dz = math.sin(site.yaw), -math.cos(site.yaw)
    local out, back = {x=dx, z=dz, run=true}, {x=-dx, z=-dz, run=true}
    p.x, p.z, p.yaw = site.x, site.z, -site.yaw
    assert(not use(p) and not state.tank)
    p.x, p.z = rack.x - dx*1.6, rack.z - dz*1.6
    assert(use(p) and state.tank == 1 and use(p) and not state.tank and use(p))
    p.x, p.z = site.x, site.z
    assert(go(p, out, 24, function(s) return s.depth end))
    assert(state.depth == 0 and not state.lift and not state.ragdoll and p.shore)
    assert(not Game.action(world, p, {p}, "jump") and not Game.action(world, p, {p}, "fall"))
    assert(not Game.action(world, p, {p}, "emote:1") and not Game.action(world, p, {p}, "take"))
    assert(go(p, out, 45, function() return (p.x-site.dive.x)^2 + (p.z-site.dive.z)^2 < 0.1 end))
    assert(Game.location(world, p) == site.name and state.tank == 1 and p.speed > 2.8)
    go(p, down, 8)
    assert(math.abs(state.depth - site.dive.depth + Shore.clearance) < 0.02 and state.tank < 1 and state.air == 1)
    assert(not Game.action(world, p, {p}, "travel:kai"))
    local held, before = state.depth, state.tank
    go(p, nil, 1)
    assert(held == state.depth and state.tank < before)
    local saved = assert(Game.profile.encode(p))
    local q = Game.spawn(1, "Mira")
    assert(Game.profile.restore(world, q, {}, saved, Game.radius))
    assert(q.x == p.shore.x and q.z == p.shore.z and not q.state.depth and not q.state.tank)
    assert(go(p, up, 8, function(s) return s.depth == 0 end))
    before = state.tank
    assert(go(p, back, 48, function(s) return not s.depth end))
    assert(not state.ragdoll and state.look == code and state.tank == before)
    assert(go(p, back, 18, function() return not p.wading end) and not p.shore)
    p.x, p.z = rack.x - dx*1.6, rack.z - dz*1.6
    assert(use(p) and not state.tank and use(p) and state.tank == 1)
end

-- The general dry-land collision contract remains in place for loads, vehicles and destinations.
local p = Game.spawn(1, "Mira")
p.x, p.z, p.yaw, p.state.carry = 3295, -2119, -math.pi/2, 1
assert(Shore.layer(world, p, -3) == world)
world:move(p, 40, 0, Game.radius)
assert(not world.terrain.blocked(p.x, p.z) and p.x < 3302)

-- A cached shoreline sweep can start on dry sand. Ordinary actions stay available up to the waterline.
local beach = Game.spawn(1, "Nora")
beach.x, beach.z, beach.yaw = 3300,-2119,-math.pi/2
local out = {x=1,z=0}
go(beach, out, 0.15)
assert(beach.wading and not world.terrain.blocked(beach.x, beach.z))
assert(Game.action(world, beach, {beach}, "fall") and beach.state.ragdoll)
assert(Game.action(world, beach, {beach}, "fall") and not beach.state.ragdoll)
world.props = {use = function() return true end}
go(beach, out, 0.1)
assert(beach.wading and Game.action(world, beach, {beach}, "take"))
assert(go(beach, out, 10, function() return world:height(beach.x, beach.z) < world.terrain.sea-0.2 end))
assert(beach.shore and not beach.state.depth)
assert(not Game.action(world, beach, {beach}, "fall"))
assert(not Game.action(world, beach, {beach}, "take"))
assert(Game.action(world, beach, {beach}, "travel:kai") and not beach.shore and not beach.wading)
