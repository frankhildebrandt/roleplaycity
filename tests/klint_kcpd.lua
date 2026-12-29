local Game = require("games.linden")
local Site = require("games.linden.klint.kcpd.site")
local Steps = require("games.linden.klint.kcpd.steps")
local Levels = require("games.linden.levels")
local world = require("engine.world").new(Game.layout)
local p = Game.spawn(1,"Robin")
local players = {p}

-- Only the Klint entrance runner belongs behind these doors.
local mats = 0
for _,item in ipairs(world.objects.all) do
    if Site.inside(item.x,item.z) then
        local id = item.shape.id
        assert(id~="polizei_fussmatte" and id~="polizei_revierkarte" and id~="polizei_lagebild",id)
        if id=="kcpd_mat" then mats = mats+1 end
    end
end
assert(mats==1)

local function walk(x,z)
    local n = p.state.floor
    local level = Levels.view(world,n)
    level:move(p,Site.x+x-p.x,Site.z+z-p.z,Game.radius)
    Levels.advance(world,p)
    assert(p.state.floor==n)
    assert(math.abs(p.x-Site.x-x)+math.abs(p.z-Site.z-z)<0.001,
        ("KCPD %d blocked toward %.2f / %.2f at %.2f / %.2f"):format(n,x,z,p.x-Site.x,p.z-Site.z))
    return level:height(p.x,p.z)
end

local function ride(n)
    assert(Game.action(world,p,players,"lift:"..n))
    assert(p.state.floor==n and math.abs(walk(0,22)-Site.heights[n])<0.001)
    assert(Levels.supports(world.objects,n,p.x,p.z) or n==0)
end

local function toggle(verb)
    local action,d = Game.interaction(world,p,players)
    assert(action==verb and d.floor==p.state.floor,("KCPD floor %d at %.2f / %.2f got %s"):format(
        p.state.floor,p.x-Site.x,p.z-Site.z,tostring(action)))
    assert(Game.action(world,p,players,"use"))
    Game.updateDoors(world,players,0.8,Game.radius)
    assert(Levels.view(world,p.state.floor):blocked(d.x,d.z,Game.radius)==(verb=="close"))
end

local function visit(s,doors)
    walk(s*3.1,18)
    for _,z in ipairs(doors) do
        walk(s*3.1,z)
        walk(s*3.5,z)
        toggle("open")
        walk(s*5.45,z)
        walk(s*3.5,z)
        toggle("close")
        walk(s*3.1,z)
    end
    walk(s*3.1,18)
    walk(0,18)
end

-- Use a civilian, starting at street level. Exercise each tread and the automatic entrance.
p.x,p.z,p.state.floor = Site.x,Site.z-3.1,0
assert(not Game.action(world,p,players,"lift:2"))
for i=1,7 do
    local y = walk(0,Steps.front.start+(i-0.5)*Steps.front.depth)
    assert(math.abs(y-(0.15+i*0.12))<0.001)
end
walk(0,0.75)
p.move={x=0,z=1}
Game.updateDoors(world,players,0.8,Game.radius)
p.move=nil
walk(0,22)
local other = Game.spawn(2,"Taylor")
other.x,other.z,other.state.floor = p.x,p.z,1
assert(not Game.action(world,p,{p,other},"lift:1"))
assert(not Game.action(world,p,players,"lift:7"))
ride(1)
walk(0,18)
visit(-1,{9,22,33})
visit(1,{9,19.5,24.5,33})
walk(0,22)
ride(2)
walk(0,18)
visit(-1,{10,20,28,37})
visit(1,{10,18,22,28,35.5,42.5})
walk(0,5)
toggle("open")
walk(0,3)
toggle("close")
for s=-1,1,2 do
    walk(16*s,3)
    walk(16*s,47)
    walk(0,47)
    if s<0 then
        toggle("open")
        walk(0,45)
        walk(0,47)
        toggle("close")
        walk(-16,47)
        walk(-16,3)
        walk(0,3)
    end
end
toggle("open")
walk(0,45)
toggle("close")
walk(3,45)
walk(3,18)
walk(0,18)
walk(0,22)
ride(3)
walk(0,18)
walk(3,18)
walk(3,35)
walk(0,35)
assert(Levels.view(world,3):blocked(Site.x,Site.z+45.9,Game.radius))
walk(3,35)
walk(3,18)
walk(0,18)
walk(0,22)
ride(4)
walk(0,18)
walk(-3,18)
walk(-3,37)
toggle("open")
walk(-11,37)
for i=-2,2 do
    walk(-11+2.6*i,37)
    walk(-11+2.6*i,31.7)
    walk(-11+2.6*i,37)
end
walk(-3,37)
toggle("close")
walk(-3,18)
walk(0,18)
walk(0,22)
ride(0)
