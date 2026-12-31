local Holdings = require("tests.holdings")
local Game = require("games.linden")
local Simulation = require("engine.simulation")
local Permissions = require("engine.permissions")
local Arrivals = require("games.linden.klint.airport.arrivals")

local store = {records={}}
function store:read(name) return self.records[name] end
function store:write(name,data)
    self.records[name] = data
    return true
end

local function create(sim,id,name)
    local p = assert(sim:join(id,name))
    Game.characters.join(p)
    local line = "start 28 "..Holdings.basic(p.state.look).." Marlene Holt"
    assert(Game.characters.request(sim,p,line) == "saved",name)
    return sim.players[id]
end

local function move(sim,p,x,z)
    p.x,p.z = x,z
    sim.world.occupants:update(p)
end

-- Full capacity uses every reserved spot once, keeping the route and the gate clear.
local sim = Simulation.new(Game,store)
for i = 1,128 do
    local p = create(sim,i,"Guest"..i)
    if i == 1 then assert(p.x == 102.922 and p.z == 13132.060 and p.yaw == math.rad(2.1)) end
    assert(Arrivals.zone(p.x,p.z) == "apron")
    for j = 1,i-1 do
        local other = sim.players[j]
        assert((p.x-other.x)^2+(p.z-other.z)^2 >= (2*Game.radius)^2)
    end
    assert(not sim.world:blocked(p.x,p.z,Game.radius))
end
local occupied = sim.players[1]
local second = sim.players[2]
sim:leave(2)
move(sim,occupied,second.x,second.z)
local replacement = create(sim,2,"Replacement")
assert(replacement.x == 102.922 and replacement.z == 13132.060)

-- A saved location wins over the network slot, including after a complete restart.
move(sim,replacement,92.03,13092.47)
replacement.yaw = 0.41
sim:leave(2)
sim = Simulation.new(Game,store)
local p = assert(sim:join(11,"Replacement"))
assert(p.restored and p.x == 92.03 and p.z == 13092.47 and p.yaw == 0.41)
assert(not Game.action(sim.world,p,sim.players,"travel:klint"))

-- Neither rank nor access to the admin menu implies control of security doors.
local function door(x,z,dx,dz)
    move(sim,p,x+dx,z+dz)
    local d = assert(sim.world:nearDoor(p,Game.reach))
    assert(d.teamOnly and not d.automatic and d.x == x and d.z == z)
    for _,role in ipairs({"leadership","support","admin","moderation","development","whitelist","unknown"}) do
        p.teamRoles = {[role]=true}
        assert(not Permissions.allows(p,"airportDoors"))
        assert(not Game.action(sim.world,p,sim.players,"use") and not sim.world.open[d.id])
    end
    p.teamRoles = {team=true}
    assert(Permissions.allows(p,"airportDoors") and not Permissions.allows(p,"adminMenu"))
    assert(Game.action(sim.world,p,sim.players,"use") and sim.world.open[d.id])
    Game.updateDoors(sim.world,sim.players,1,Game.radius)
    assert(not sim.world:blocked(x,z,Game.radius))
    p.teamRoles = nil
    assert(not Game.action(sim.world,p,sim.players,"use") and sim.world.open[d.id])
    p.teamRoles = {team=true}
    assert(Game.action(sim.world,p,sim.players,"use"))
    Game.updateDoors(sim.world,sim.players,1,Game.radius)
    assert(sim.world:blocked(x,z,Game.radius))
    assert(not Game.action(sim.world,p,sim.players,"travel:klint"))
end

door(57,13080.9,1.1,0)
door(57,13086.5,1.1,0)
door(61,13091,0,-1.1)
door(100,13078,-1.1,0)
for i = 0,4 do door(111,13076+i*6,-1.1,0) end

-- Displacement cannot cross the cell bars, the checkpoint or the perimeter.
local function displaced(x,z)
    move(sim,p,x,z)
    local record = assert(Game.profile.encode(p))
    local copy = Game.spawn(12,"Copy")
    assert(Game.profile.restore(sim.world,copy,sim.players,record,Game.radius))
    assert((copy.x-x)^2+(copy.z-z)^2 >= (2*Game.radius)^2)
    assert(Arrivals.zone(x,z) and Arrivals.zone(copy.x,copy.z) == Arrivals.zone(x,z))
end
for i = 0,4 do displaced(111.48,13076+i*6) end
displaced(59.85,13073.6)
displaced(84,13056.6)
displaced(56.5,13080.9)

-- A completely obstructed cell must not return a valid pose in the hall or at the normal spawn.
move(sim,p,115,13076)
local noRoom = setmetatable({}, {__index=sim.world})
function noRoom:blocked(x,z,radius)
    return Arrivals.zone(x,z) == 1 or sim.world:blocked(x,z,radius)
end
assert(not Game.profile.restore(noRoom,Game.spawn(12,"Copy"),sim.players,Game.profile.encode(p),Game.radius))

-- Returning players outside the airport stay there until an authorized reset.
move(sim,p,0,6)
sim:leave(p.id)
sim = Simulation.new(Game,store)
p = assert(sim:join(1,"Replacement"))
assert(p.x == 0 and p.z == 6 and p.created)
p.resetGranted,p.teamRoles,p.whitelisted = true,{team=true},true
local action = "reset 32 "..Holdings.basic(p.state.look).." Ava Reed"
assert(Game.characters.request(sim,p,action) == "reset")
p = sim.players[1]
assert(p.x == 79.25 and p.z == 13086 and p.resetUsed and p.teamRoles.team and not p.whitelisted)
sim:leave(1)
p = assert(sim:join(3,"Replacement"))
assert(p.x == 79.25 and p.z == 13086 and p.resetUsed)
require("tests.klint_clearance")
require("tests.klint_whitelist")
require("tests.klint_terminal")
require("tests.klint_terminal_lintels")
require("tests.klint_airport_walkway")
require("tests.klint_airport_tug")
require("tests.klint_airport_fleet")
