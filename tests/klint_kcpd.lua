local Game = require("games.linden")
local Site = require("games.linden.klint.kcpd.site")
local Steps = require("games.linden.klint.kcpd.steps")
local Levels = require("games.linden.levels")
local world = require("engine.world").new(Game.layout)
local p = Game.spawn(1,"Robin")
local players = {p}

-- Only the Klint entrance runner belongs behind these doors.
local mats,statues = 0,0
for _,item in ipairs(world.objects.all) do
    if item.shape.id=="kcpd_watch" then
        assert(item.x==Site.x and item.z==Site.z+62 and math.abs(item.y-2.035)<0.001)
        statues = statues+1
    end
    if Site.inside(item.x,item.z) then
        local id = item.shape.id
        assert(id~="polizei_fussmatte" and id~="polizei_revierkarte" and id~="polizei_lagebild",id)
        if id=="kcpd_mat" then mats = mats+1 end
    end
end
assert(mats==1 and statues==1)
-- No paving or props from the garden may replace either road or its sidewalk.
for _,x in ipairs({600,605,608,610,686,688,692,696}) do
    assert(not Site.ground(x,12049))
    assert(not world:blocked(x,12049,Game.radius))
end
for _,item in ipairs(world.objects.all) do
    if item.z>12037 and item.z<12061 and item.x>600 and item.x<696 then
        local bounds = item.shape.bounds
        local half = (math.abs(item.c)*bounds.w+math.abs(item.s)*bounds.d)/2
        assert(item.x-half>=611 and item.x+half<=685,item.shape.id)
    end
end
for _,dx in ipairs({-4,4}) do
    assert(not world:blocked(Site.x+dx,Site.z+62,Game.radius))
end
assert(world:blocked(Site.x,Site.z+62,Game.radius))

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

local function elevator(direction)
    walk(0,20-1.6*direction)
    p.move = {x=0,z=direction}
    Game.updateDoors(world,players,0.65,Game.radius)
    p.move = nil
    walk(0,20+2*direction)
    Game.updateDoors(world,players,3,Game.radius)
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
walk(0,11.1)
toggle("open")
walk(0,12.9)
toggle("close")
elevator(1)
local other = Game.spawn(2,"Taylor")
other.x,other.z,other.state.floor = p.x,p.z,1
assert(not Game.action(world,p,{p,other},"lift:1"))
assert(not Game.action(world,p,players,"lift:7"))
ride(1)
elevator(-1)
visit(-1,{9,22,33})
visit(1,{9,19.5,24.5,33})
elevator(1)
ride(2)
elevator(-1)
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
elevator(1)
ride(5)
elevator(-1)
for s=-1,1,2 do
    walk(s*3.4,18)
    walk(s*3.4,33.2)
    walk(s*3.95,33.2)
    toggle("open")
    walk(s*6.23,33.2)
    walk(s*6.23,36.98)
    walk(s*7.84,36.98)
    walk(s*7.84,40.93)
    for _,x in ipairs({5.95,8.15,10.35,12.55}) do
        walk(s*x,40.93)
        walk(s*x,41.55)
        toggle("open")
        walk(s*x,43.32)
        walk(s*x,41.55)
        toggle("close")
        walk(s*x,40.93)
    end
    walk(s*7.84,40.93)
    walk(s*7.84,36.98)
    walk(s*6.23,36.98)
    walk(s*6.23,33.2)
    walk(s*3.95,33.2)
    toggle("close")
    walk(s*3.4,33.2)
    walk(s*3.4,18)
    walk(0,18)
end
elevator(1)
ride(6)
elevator(-1)
for s=-1,1,2 do
    walk(0,16)
    walk(s*3.65,16)
    toggle("open")
    walk(s*6.8,16)
    walk(s*6.8,19)
    toggle("open")
    walk(s*6.8,22)
    walk(s*6.8,19)
    toggle("close")
    walk(s*6.8,16)
    local route = {{11,16},{11,27.3},{5.8,27.3},{5.8,38.95},{7,38.95}}
    for _,v in ipairs(route) do walk(s*v[1],v[2]) end
    toggle("open")
    walk(s*7,43)
    walk(0,43)
    assert(Levels.view(world,6):blocked(Site.x+s*7,Site.z+45.83,Game.radius))
    walk(s*7,43)
    walk(s*7,38.95)
    toggle("close")
    for j=#route,1,-1 do walk(s*route[j][1],route[j][2]) end
    walk(s*6.8,16)
    walk(s*3.65,16)
    toggle("close")
    walk(0,16)
end
elevator(1)
ride(3)
elevator(-1)
walk(3,18)
walk(3,35)
walk(3,39.3)
assert(Levels.view(world,3):blocked(Site.x+3,Site.z+39.9,Game.radius))
walk(3,18)
walk(0,18)
walk(0,11.95)
elevator(1)
ride(4)
elevator(-1)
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
elevator(1)
ride(0)
require("tests.klint_stairs")(world)

-- Both the server mix and positional client audio use this same gain.
local function listener(x,z)
    return {x=Site.x+x,z=Site.z+z,state={floor=0,mode=2}}
end
local gain = Game.voice.gain
local a,b = listener(-13,27),listener(-13,32)
for _,pair in ipairs({{listener(-13,22),a,b},{listener(-13,37),b,a}}) do
    assert(gain(world,pair[1],pair[2])>0.9)
    assert(gain(world,pair[2],pair[1])==0 and gain(world,pair[1],pair[3])==0)
end
local link = world.objects.kcpdRooms.link
world.open[link.id] = true
assert(gain(world,a,b)>0 and gain(world,b,a)>0)
world.open[link.id] = nil
assert(gain(world,a,b)==0)
assert(gain(world,listener(10,17),listener(12,17))==0)
local inmate,lawyer = listener(7,36.6),listener(7,34.4)
assert(gain(world,inmate,lawyer)>0.8 and gain(world,lawyer,inmate)>0.8)
assert(gain(world,inmate,listener(7,40))==0 and gain(world,listener(7,30),lawyer)==0)
assert(gain(world,inmate,listener(12,36))==0)

-- The west path disappeared when the player's heading culled the neighbouring east tile.
for _,cx in ipairs({624,672}) do
    local drawn = {surfaces=0}
    function drawn:plant() return true end
    function drawn:still() end
    function drawn:box(x,y,z,w,h,d)
        assert(math.abs(x)+w/2<=24 and math.abs(z)+d/2<=24)
        if w>3 then self.surfaces = self.surfaces+1 end
    end
    require("games.linden.klint.kcpd.memorial").draw(drawn,{x=cx,z=12048},0)
    assert(drawn.surfaces==2)
end
