local Game = require("games.linden")
local Site = require("games.linden.klint.kcpd.site")
local Steps = require("games.linden.klint.kcpd.steps")
local KCPD = require("games.linden.klint.kcpd")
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
for s=-1,1,2 do
    visit(s,{10,21.5,35})
    walk(s*3.1,18)
    walk(s*3.1,26.8)
    walk(s*3.5,26.8)
    toggle("open")
    for _,x in ipairs({5.875,8.625}) do
        walk(s*x,26.8)
        walk(s*x,27.15)
        toggle("open")
        walk(s*x,29.24)
        walk(s*x,27.15)
        toggle("close")
        walk(s*x,26.8)
    end
    walk(s*3.5,26.8)
    toggle("close")
    walk(s*3.1,26.8)
    walk(s*3.1,18)
    walk(0,18)
end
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
visit(-1,{13,28,40})
visit(1,{14,27,31,38})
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
-- Runtime.afterStep also settles the vehicles and the stretchers, which this world lacks.
world.vehicles = world.vehicles or {settle = function() end}
world.litters = world.litters or {step = function() end, visit = function() end}
local heads = setmetatable({},{__index=function() return {earY=Site.heights[0]+1.62} end})
local function switch(p,name)
    assert(Game.action(world,p,{p},name))
end
for _,pair in ipairs({{listener(-13,22),a,b},{listener(-13,37),b,a}}) do
    local suspect,here,there = pair[1],pair[2],pair[3]
    assert(gain(world,suspect,here)==0,"The mirror is soundproof while the loudspeaker is off")
    assert(not Game.action(world,suspect,{suspect},"listen"),"Only the monitor room has the switch")
    switch(here,"listen")
    local heard,_,_,box = gain(world,suspect,here,heads)
    assert(heard>0.8 and box.tone=="speaker" and math.abs(box.z-here.z)<3)
    assert(math.abs(gain(world,suspect,here)-heard)<0.05,"Server and client disagree")
    assert(gain(world,here,suspect)==0 and gain(world,suspect,there)==0)
    local seen
    world:openDoorsNear(here,Game.visibility,function(id) seen = seen or id==box.id end)
    assert(seen,"The switch must reach every client nearby")
    -- An open door lets the box be heard in the corridor. The interview itself never leaks.
    local corridor = listener(-7,here.z<Site.z+29.5 and 27.25 or 31.75)
    assert(gain(world,suspect,corridor)==0)
    local door = require("games.linden.klint.kcpd.lobby.loudspeaker").near(here).monitor.door
    world.open[door.id] = true
    assert(gain(world,suspect,corridor)>0.1)
    world.open[door.id] = nil
    suspect.state.mode = 1
    assert(gain(world,suspect,here)==0,"The microphone misses a whisper")
    suspect.state.mode = 2
    here.state.sitting = true
    switch(here,"listen")
    assert(gain(world,suspect,here)==0 and not world.open[box.id])

    -- The other direction has its own switch and only picks up the desk.
    assert(not Game.action(world,suspect,{suspect},"talk"))
    switch(here,"talk")
    local answer,_,_,talk = gain(world,here,suspect,heads)
    assert(answer>0.7 and talk.tone=="speaker" and talk.id~=box.id and math.abs(talk.z-suspect.z)<5)
    assert(gain(world,suspect,here)==0 and gain(world,there,suspect)==0)
    local back = listener(-13,here.z<Site.z+29.5 and 28.6 or 30.4)
    assert(gain(world,back,suspect)==0,"The back of the room must stay private")
    here.state.mode = 1
    assert(gain(world,here,suspect)==0)
    here.state.mode = 2
    switch(here,"listen")
    assert(gain(world,suspect,here)>0.8 and gain(world,here,suspect)>0.7)
    seen = nil
    world:openDoorsNear(suspect,Game.visibility,function(id) seen = seen or id==talk.id end)
    assert(seen)
    Game.afterStep(world,{suspect,here},1/60)
    assert(world.open[talk.id])
    Game.afterStep(world,{suspect,back},1/60)
    assert(not world.open[talk.id] and world.open[box.id],"An unmanned desk switches the microphone off")
    switch(here,"listen")
end
do
    local ids = {}
    for _,cell in ipairs({world.grid:at(Site.x-12,Site.z+27),world.grid:at(Site.x-12,Site.z+32)}) do
        for _,d in ipairs(cell.doors) do ids[d.id] = d end
    end
    for _,d in pairs(ids) do assert(not d.switchId or not ids[d.switchId]) end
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

-- Every light below the canopy hangs from the middle of a glowing panel, near and far.
local function canopyPanels(detail)
    local cell,panels = {x=624,z=12000},{}
    local origin = detail==3 and {x=0,z=0} or cell
    local g = setmetatable({},{__index=function() return function() end end})
    function g:box(x,y,z,w,h,d,color)
        z = z+origin.z-Site.z
        if color==0x18ffe3b9 and math.abs(y-Site.heights[0]-3.39)<0.03 and z>-2.11 and z<0.09 then
            panels[#panels+1] = {x=x+origin.x-Site.x,z=z,w=w,d=d,bottom=y-h/2-Site.heights[0]}
        end
    end
    KCPD.draw(g,cell,detail)
    return panels
end
local canopyLights = {}
KCPD.lights({light=function(_,x,y,z,_,tint,power)
    x,y,z = x-Site.x,y-Site.heights[0],z-Site.z
    if tint==0xffdfac then canopyLights[#canopyLights+1] = {x=x,y=y,z=z,power=power} end
end},{x=624,z=12000},1)
-- By day only the rooms and the garage keep their light. Lamps on the street front, in the garden and on the decks rest.
for _,cell in ipairs({{x=624,z=12000},{x=624,z=12048},{x=672,z=12000},{x=672,z=12048}}) do
    KCPD.lights({light=function(_,x,y,z)
        assert(y<0 or Site.inside(x,z),("Lamp by day at %.2f / %.2f / %.2f"):format(x,y,z))
    end},cell,0)
end
for detail=0,3 do
    local panels = canopyPanels(detail)
    assert(#panels==#canopyLights and #panels==3)
    for _,lamp in ipairs(canopyLights) do
        local mine
        for _,p in ipairs(panels) do
            if math.abs(p.x-lamp.x)<0.001 and math.abs(p.z-lamp.z)<p.d/2 then mine = p end
        end
        assert(mine,"No panel above the canopy light at "..lamp.x)
        assert(mine.bottom>lamp.y and mine.bottom-lamp.y<0.3)
        assert(math.abs(lamp.power/mine.w-0.73/1.42)<0.001)
    end
end
