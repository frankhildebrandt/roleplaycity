local Holdings = require("tests.holdings")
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
    assert(Holdings.start(sim, p, "start 28 "..p.state.look.." Taylor Price") == "saved")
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

-- Follow the paint from the aircraft with no role or door input, then wait for the slider to close.
guest.teamRoles = nil
local function approach(x,z)
    for _ = 1,400 do
        local dx,dz = x-guest.x,z-guest.z
        local d = math.sqrt(dx*dx+dz*dz)
        if d < 0.1 then return end
        sim:input(guest,{x=dx/d,z=dz/d,run=true})
        sim:step()
    end
    error(("Blocked on apron at %.2f / %.2f"):format(guest.x,guest.z))
end
approach(103,13129)
approach(84,13118)
approach(84,13105)
local slider = assert(world:nearDoor(guest,Game.reach))
assert(slider.automatic and not slider.teamOnly and slider.z==13104)
approach(84,13102)
assert(world.open[slider.id])
walk(170,0)
assert(not world.open[slider.id] and world:blocked(84,13104,Game.radius))
approach(84,13094)
-- A shared open door must not let another traveller through.
approach(84,13080.9)
approach(59.85,13080.9)
walk(160,-1)
assert(guest.z>13073 and guest.z<13073.7,guest.z)
assert(not sim:action(guest,"use") and not sim:action(guest,"travel:klint"))
position(agent,60.85,13071.5)
local gate = assert(world:nearDoor(agent,Game.reach))
assert(gate.checkpoint and sim:action(agent,"use") and world.open[gate.id])
assert(Protocol.readSnapshot(Protocol.snapshot(sim,guest),Game).open[gate.id])
walk(60,-1)
assert(guest.z>13073.35 and not world:blocked(59.85,13073,Game.radius))
position(agent,65.54,13075.3)
walk(180,0)
assert(not world.open[gate.id])
assert(not world:blocked(agent.x,agent.z,Game.radius))
assert(sim:action(agent,"use") and agent.state.sitting)
assert(math.abs(agent.x-66.4)<0.02 and math.abs(agent.z-13075.58)<0.02)
walk(9,0)
position(guest,66.5,13078.15)
agent.teamRoles = {leadership=true}
assert(sim:action(agent,"use") and not agent.state.sitting and not guest.cleared)
walk(9,0)
assert(not sim:action(agent,"use") and not guest.cleared)
position(guest,70,13081)
agent.teamRoles = {team=true}
assert(sim:action(agent,"use") and agent.state.sitting)
walk(9,0)
position(guest,66.5,13078.15)
local second = passenger(3,"Second")
position(second,67.22,13078.15)
assert(not sim:action(agent,"use") and not guest.cleared and not second.cleared)
position(second,90,13078.6)
assert(sim:action(agent,"use") and guest.cleared and not second.cleared)
walk(9,0)
assert(agent.state.sitting and sim:action(agent,"use") and not agent.state.sitting)
local copy = Game.spawn(4,"Passenger")
assert(Game.profile.restore(world,copy,{},Game.profile.encode(guest),Game.radius) and copy.cleared)
approach(66.5,13081)
approach(59.85,13081)
approach(59.85,13069)
assert(world.open[gate.id])
approach(59.85,13059)
approach(84,13059)
approach(84,13052)
assert(not sim:action(guest,"travel:kai"))
assert(sim:action(guest,"travel:klint") and guest.z<11600)

-- Even an open exit cannot release a visitor who has not been admitted.
position(guest,84,13052)
approach(84,13059)
guest.cleared=nil
walk(100,-1)
assert(guest.z>13056.35 and guest.z<13056.7)
position(guest,59.85,13069)
walk(100,1)
assert(guest.z<13073 and guest.z>13072.3)
position(guest,84,13102)
walk(80,1)
assert(guest.z<13103.65 and guest.z>13103.3)

-- Police on duty use the counter entrance and both staff corridors without a team role.
agent.teamRoles=nil
agent.state.duty=3
position(agent,102,13061.4)
position(guest,102,13060.25)
guest.cleared=true
assert(sim:action(agent,"use"))
position(agent,104,13061.4)
walk(70,1)
assert(world.open[world:nearDoor(guest,Game.reach).id] and guest.z<13062.15)
assert(not sim:action(guest,"use"))
guest.state.duty=7
walk(20,1)
assert(guest.z<13062.15)
guest.state.duty=1
guest.cleared=nil
approach(102,13065.4)
approach(103,13065.4)
approach(103,13076)
approach(103,13069.8)
approach(97,13069.8)
approach(97,13076)
approach(97,13069.8)
approach(103,13069.8)
approach(103,13076)
position(guest,109.7,13076)
local cell=assert(world:nearDoor(guest,Game.reach))
assert(cell.custody and sim:action(guest,"use") and world.open[cell.id])
position(guest,65.54,13075.3)
position(second,66.5,13078.15)
assert(not sim:action(guest,"use") and not second.cleared)
position(guest,59.85,13076)
approach(59.85,13069)
position(guest,84,13059)
approach(84,13052)

-- The transverse gate checks every visitor even when held open by another officer.
position(agent,89.87,13076.46)
position(guest,89.06,13076.46)
guest.state.duty=nil
guest.cleared=true
assert(sim:action(agent,"use"))
position(agent,93,13080)
for i=1,52 do
    sim:input(guest,{x=1,z=0,run=true})
    sim:step()
end
assert(guest.x>90.35 and guest.x<90.64 and world.open[world:nearDoor(guest,Game.reach).id])
assert(not sim:action(guest,"use"))
guest.state.duty=2
approach(94,13076.46)
approach(97,13076.46)
approach(97,13070)
approach(103,13070)
approach(103,13064.5)
approach(110.85,13064.5)
approach(110.85,13060.35)
approach(110.85,13064.5)
approach(107.82,13064.5)
approach(107.82,13071.88)
assert(sim:action(guest,"use"))
approach(107.82,13075)

-- A rostered officer can reach the lockers before starting duty. Only active officers enter the armory.
world.roster=require("games.linden.duty.roster").new()
world.roster.list["Passenger:0"]=4
guest.state.duty=nil
position(guest,102,13060.25)
approach(102,13064.5)
approach(114.65,13064.5)
walk(50,1)
assert(guest.z<13066.15 and not sim:action(guest,"use"))
approach(114.65,13060.65)
walk(60,0)
assert(sim:action(guest,"duty") and guest.state.duty==4)
approach(114.65,13069.3)
approach(114.65,13060.65)
walk(60,0)
assert(sim:action(guest,"duty") and not guest.state.duty)
approach(114.65,13064.5)
approach(102,13064.5)
approach(102,13060.25)
