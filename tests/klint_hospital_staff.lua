local Game = require("games.linden")
local Levels = require("games.linden.levels")
local Atlas = require("games.linden.island.atlas")
local place = require("games.linden.character.position")
local Site = require("games.linden.klint.hospital.site")
local world = require("engine.world").new(Game.layout)
local level = Levels.view(world,Site.top)
local nobody = {}

local function person(id,rank,roles)
    local p = Game.spawn(id,"Person "..id)
    p.rank,p.teamRoles,p.state.floor = rank,roles,Site.top
    return p
end

local function rank(base,right)
    return {job={base=base},may=function(_,name) return name=="doors" and right end}
end

-- Positive distances lie on the side the sign faces, which is the lobby.
local function stand(p,door,distance)
    p.x,p.z = door.x+distance*door.sin,door.z+distance*door.cos
end

local function head(p,door,side)
    p.move = {x=-side*door.sin,z=-side*door.cos}
end

local function wait(players,seconds)
    for _=1,seconds*30 do Game.updateDoors(world,players,1/30,Game.radius) end
end

-- Walk at a door for three seconds and report whether the way through was ever free.
local function cross(p,door,side,players)
    stand(p,door,2*side)
    head(p,door,side)
    for _=1,90 do
        Game.updateDoors(world,players,1/30,Game.radius)
        level:move(p,p.move.x*0.06,p.move.z*0.06,Game.radius)
    end
    local v = (p.x-door.x)*door.sin+(p.z-door.z)*door.cos
    p.move = nil
    return v*side<0
end

local function away(p) p.x,p.z,p.move = Site.x+24,Site.z+40,nil end

local doors = {}
for _,d in ipairs(world.objects.klintDoors) do
    if d.access=="clinic" then doors[#doors+1] = d end
end
assert(#doors==3,#doors)

local visitor = person(1)
local medic = person(2,rank(2,true))
for _,door in ipairs(doors) do
    assert(door.floor==Site.top and not door.lockId and door.id>16100500)
    for side=-1,1,2 do
        stand(visitor,door,0.7*side)
        assert(Site.internal(Site.top,visitor.x,visitor.z)==(side<0),door.id)
    end

    local both = {visitor,medic}
    for side=-1,1,2 do
        for _,stranger in ipairs({visitor,person(3,rank(2,false)),person(4,rank(1,true))}) do
            away(medic)
            local group = {stranger,medic}
            assert(not cross(stranger,door,side,group),"A stranger passed door "..door.id)
            stand(stranger,door,0.7*side)
            assert(not Game.action(world,stranger,group,"use") and not world.open[door.id])
        end
        away(visitor)
        wait(both,3)
        assert(cross(medic,door,side,both),"Staff stopped at door "..door.id)
        wait(both,3)
        assert(not world.open[door.id],"The door stayed open "..door.id)
        local team = person(5,nil,{team=true})
        assert(cross(team,door,side,{team,medic}))
        away(team)
        wait({team,medic},3)
    end

    for side=-1,1,2 do
        stand(medic,door,-0.9*side)
        assert(Game.action(world,medic,both,"use") and world.open[door.id])
        assert(cross(visitor,door,side,both),"The visitor could not follow "..door.id)
        away(visitor)
        away(medic)
        wait(both,3)
        assert(not world.open[door.id])
    end

    local alone = {visitor}
    assert(not cross(visitor,door,1,alone),"The empty storey let somebody in "..door.id)
    wait(alone,3)
    assert(cross(visitor,door,-1,alone),"Nobody may stay locked in "..door.id)
    away(visitor)
    wait(alone,3)
    assert(not world.open[door.id])
end

-- Flood the storey from its three lobbies with every staff door shut. Nothing may lead past them.
local step = 0.25
local seen,queue = {},{}
local function visit(x,z)
    local key = x.." "..z
    if seen[key] or not Site.inside(x,z) or level:blocked(x,z,Game.radius) then return end
    assert(not Site.internal(Site.top,x,z),("Way around the staff doors at %.2f / %.2f"):format(x,z))
    seen[key],queue[#queue+1] = true,{x,z}
end
Game.updateDoors(world,nobody,0,Game.radius)
visit(Site.x+Site.lift.x,Site.z+Site.lift.z)
visit(Site.x+Site.lift.x,Site.z+29)
for _,axis in ipairs(Site.cores) do
    visit(Site.x+axis-1,Site.z+15)
    visit(Site.x+axis-1,Site.z+18)
end
assert(#queue==6,#queue)
local i = 1
while queue[i] do
    local x,z = unpack(queue[i])
    visit(x+step,z) visit(x-step,z) visit(x,z+step) visit(x,z-step)
    i = i+1
end

-- Whoever returns to a crowded lobby never ends up behind its staff door, and the other way round.
local function back(x,z)
    local p = person(20)
    local crowd = {}
    for i=-2,2 do
        for j=-2,2 do
            local other = person(#crowd+30)
            other.x,other.z = x+i*0.62,z+j*0.62
            if Site.internal(Site.top,other.x,other.z)==Site.internal(Site.top,x,z) then crowd[#crowd+1] = other end
        end
    end
    assert(place(world,p,crowd,Site.top,{x=x,z=z,yaw=0},nil,Game.radius))
    return p
end
for _,door in ipairs(doors) do
    for side=-1,1,2 do
        stand(visitor,door,1.1*side)
        local p = back(visitor.x,visitor.z)
        assert(Site.internal(p.state.floor,p.x,p.z)==(side<0) or side<0 and p.state.floor==0,door.id)
    end
end

-- People come round where they fell or at a refuge outside. No bunk upstairs replaces a public bed.
local spawn = Game.spawn(9,"Nia")
assert(not Site.internal(0,spawn.x,spawn.z))
for _,spot in ipairs({spawn,{x=Site.x+24,z=Site.z+30}}) do
    for _,start in ipairs({spawn,false}) do
        local refuge = Atlas.fallback(spot,start or nil)
        assert(not Site.inside(refuge.x,refuge.z))
    end
end
print("Klint hospital · staff storey behind "..#doors.." doors")
