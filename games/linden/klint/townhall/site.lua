-- Measures of the Old Town Hall. U runs east and v south from the middle of the house, heights start at the ground floor.
local M = require("games.linden.scenery.materials")
local Site = {
    x=667,z=12099,w=32,d=19,y=0.97,drop=0.9,
    plot={left=-22,right=18,back=-16,front=16.5},
    porch={half=3.2,front=-11.4,opening=1.6},
    terrace={half=4.8,front=-13.2},
    steps={half=3,count=6,tread=0.32},
    ramp={left=-15.6,right=-4.8,back=-12.9,front=-11.4},
    stairs={x=-4.6,z=2},
    lift={x=-7.67,z=0.5,half=1.1,door=1.85},
    tower={proud=0.5},
    lobby={left=-8.9,right=-2.7,front=4.6},
    podium={left=3.4,back=5.8,height=0.32,edge=0.32,ramp={left=14.4,back=1.9}},
}

Site.house = {
    address="26 Blackwater Boulevard",name="OLD TOWN HALL",townhall=true,x=Site.x,z=Site.z,y=Site.y,w=Site.w,d=Site.d,
    front=-1,top=1,recess=0.05,reach=1.23,stairs={Site.stairs},face=M.exterior(M.brick)+0x7c4a3b,trim=0x27483d,stone=M.concrete+0xd9ceb4,
    finish={wall=0xe9e0ca,trim=0xb08d52,panel=0x6a4833,base=0x33241b,floor=0xbcb198,joint=0x94886f,ceiling=0xf1ebdd},
}

function Site.locate(x,z)
    return x-Site.x,z-Site.z
end

function Site.inside(x,z)
    local u,v = Site.locate(x,z)
    return math.abs(u)<=Site.w/2 and math.abs(v)<=Site.d/2
end

-- The house gives its name to the plot and to the pavement in front of it.
function Site.location(x,z,floor)
    local u,v = Site.locate(x,z)
    local p = Site.plot
    if u<p.left or u>p.right or v<p.back-5 or v>p.front then return end
    return floor==1 and "Old Town Hall · 1. OG" or "Old Town Hall"
end

-- The stage of the assembly hall has one step along its front and a ramp beside the outer wall.
local function stage(u,v)
    local p = Site.podium
    if u<p.left then return end
    if v>=p.back then return p.height end
    if u>=p.ramp.left then
        if v>=p.ramp.back then return p.height*(v-p.ramp.back)/(p.back-p.ramp.back) end
    elseif v>=p.back-p.edge then return p.height/2 end
end

-- Steps lead up from the pavement, the ramp from the car park. Both end on the terrace before the porch.
local function forecourt(u,v)
    local t,s,r = Site.terrace,Site.steps,Site.ramp
    if v>=-Site.d/2 or math.abs(u)>Site.w/2 then return -Site.drop end
    if math.abs(u)<=t.half and v>=t.front then return 0 end
    if math.abs(u)<=s.half and v<t.front then
        local step = math.floor((t.front-v)/s.tread)+1
        return -Site.drop*math.min(s.count,step)/s.count
    end
    if u>=r.left and u<=r.right and v>=r.back and v<=r.front then
        return -Site.drop*(r.right-u)/(r.right-r.left)
    end
    return -Site.drop
end

-- Heights of the forecourt and the stage. Elsewhere in the house the ordinary floor applies.
function Site.ground(x,z)
    local u,v = Site.locate(x,z)
    local p = Site.plot
    if u<p.left or u>p.right or v<p.back or v>p.front then return end
    local y
    if Site.inside(x,z) then y = stage(u,v) else y = forecourt(u,v) end
    return y and Site.y+y
end

local function within(u,v,left,right,back,front)
    return u>=left and u<=right and v>=back and v<=front
end

-- The upper floor belongs to the team. Visitors only reach the lobby before its stairs and its lift.
function Site.internal(level,x,z)
    if level~=1 or not Site.inside(x,z) then return false end
    local u,v = Site.locate(x,z)
    local a,l,e = Site.stairs,Site.lift,Site.lobby
    return not (within(u,v,e.left,e.right,l.door,e.front)
        or within(u,v,a.x-1.77,a.x+1.77,a.z-6.6,a.z)
        or within(u,v,l.x-l.half,l.x+l.half,l.door-2.7,l.door))
end

return Site
