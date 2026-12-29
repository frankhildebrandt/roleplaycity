local Game = require("games.linden")
local Simulation = require("engine.simulation")
local Collision = require("games.linden.vehicles.collision")
local Protocol = require("engine.protocol")
local Flight = require("games.linden.admin.flight")
local sim = Simulation.new(Game)
local world = sim.world

local function passenger(id, name)
    local p = assert(sim:join(id, name))
    Game.characters.join(p)
    assert(Game.characters.request(sim, p, "start 28 "..p.state.look.." Taylor Price") == "saved")
    return sim.players[id]
end

-- Sweep the complete fence, including every post, both building corners and the closed main entrance.
local function sealed(x,z)
    assert(world:blocked(x,z,Game.radius),("Perimeter at %.2f / %.2f"):format(x,z))
    assert(Collision.blocked(world.vehicles,{},x,0,z,0))
end
for x=-370,232,0.5 do
    sealed(x,13056)
    sealed(x,13320)
end
for z=13056,13320,0.5 do
    sealed(-370,z)
    sealed(232,z)
end

local guest = passenger(1,"Passenger")
local agent = passenger(2,"Officer")
agent.teamRoles = {team=true}
guest.teamRoles = {leadership=true}
assert(Flight.set(sim,guest,"noclip")=="busy")
assert(require("games.linden.admin.vehicles").spawn(sim,guest,1) == "busy")
assert(not sim:action(guest,"travel:klintfield"))
local function position(p,x,z)
    p.x,p.z=x,z
    sim.interest:update(p)
    world.occupants:update(p)
end
local function walk(ticks,dz)
    for i=1,ticks do
        sim:input(guest,{x=0,z=dz,run=true})
        sim:step()
    end
end

-- A normal player must get stuck twice. Verify replicated door state and unattended closure.
local function escort(z)
    walk(330,-1)
    assert(guest.z>z and guest.z<z+0.7,guest.z)
    assert(not sim:action(guest,"use") and not sim:action(guest,"travel:kai"))
    position(agent,85,z-1.6)
    local d = assert(world:nearDoor(agent,Game.reach))
    assert(sim:action(agent,"use") and world.open[d.id])
    local snapshot = Protocol.readSnapshot(Protocol.snapshot(sim,guest),Game)
    assert(snapshot.open[d.id])
    walk(35,0)
    for i=1,60 do
        walk(1,-1)
        if guest.z<=z+0.08 then break end
    end
    assert(math.abs(guest.z-z)<0.15)
    position(agent,88,z-8)
    walk(1,0)
    assert(world.open[d.id])
    walk(45,-1)
    walk(75,0)
    assert(guest.z<z-0.8 and not world.open[d.id] and world:blocked(84,z,Game.radius))
end

position(guest,84,13094)
escort(13073)
escort(13056)
assert(sim:action(guest,"travel:kai") and guest.z<10)
