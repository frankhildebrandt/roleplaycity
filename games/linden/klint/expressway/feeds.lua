local Lane = require("games.linden.klint.expressway.auxiliary")
local Wharf = require("games.linden.klint.expressway.ramps")
local Width = require("games.linden.klint.expressway.width")
local avenue = require("games.linden.klint.lanes.profile").road
local Buckets = require("engine.world.buckets")
local Frame = require("games.linden.scenery.city.frame")
local M = require("games.linden.scenery.materials")
local deck = require("games.linden.klint.expressway.clover.mesh")
local Feeds = {paths={}}
local origin = {x=0,y=0,z=0,yaw=0}
local bins,spans = Buckets.new(48),{}
local concrete = M.concrete+0x66655e

local join = 132-Lane.run/2

-- Finish outside the two through lanes, parallel to the new shoulder.
local function centre(u)
    local f = math.max(0,(u-72)/(join-72))
    return Lane.ramp-(Lane.ramp-Lane.centre)*f*f*(3-2*f)
end

local function onRamp(v,u)
    if u<=join and math.abs(math.abs(v)-centre(u))<=Width.taper(join-u)+Width.flare(u/8) then
        return math.min(9,u/8)
    end
end

function Feeds.height(x,z)
    if x>=492-join and x<=492 then return onRamp(z-12168,492-x) end
    if z < 11796 or z > 12060 then return end
    return onRamp(x-(x<408 and -168 or 984),math.min(z-11796,12060-z))
end

local function store(p)
    local x,z = (p.a.x+p.b.x)/2+24,(p.a.z+p.b.z)/2+24
    Width.terminal(p)
    bins:add(p,x,z,x,z)
    spans[#spans+1] = p
end

local function build(cx,s,exit,park)
    local path,prev = {}
    local start = 11928+s*(exit and join-132 or 132)
    for j = 0,join,2 do
        local u = exit and join-j or j
        local x,y,z = cx+s*centre(u),math.min(9,u/8),start-s*j
        local dx,dz = -s,0
        if park then x,z,dx,dz = 492-u,12168+s*centre(u),0,-s end
        local p = {x=x,y=y,z=z,dx=dx,dz=dz,half=Width.taper(join-u)}
        path[#path+1] = p
        if prev then
            local edge = exit and u+2 or u
            local span = {a=prev,b=p,clear=true,reflect=edge%6==0,bank=edge<=72,arrow=edge==48}
            store(span)
        end
        prev = p
    end
    Feeds.paths[#Feeds.paths+1] = path
end

for _,cx in ipairs({-168,984}) do
    build(cx,1)
    build(cx,-1)
    build(cx,1,true)
    build(cx,-1,true)
end

build(0,-1,false,true)
build(0,1,true,true)
Wharf.build(store)
for _,path in ipairs(Wharf.paths) do Feeds.paths[#Feeds.paths+1] = path end

-- Keep the elevated merge open below, including the side street at z=11976.
function Feeds.colliders(box)
    for _,p in ipairs(spans) do
        local a,b = p.a,p.b
        local x,z = (a.x+b.x)/2,(a.z+b.z)/2
        local yaw = math.atan2(a.z-b.z,b.x-a.x)
        local length = math.sqrt((b.x-a.x)^2+(b.z-a.z)^2)+0.06
        Width.barriers(box,p,0,0)
        local low = math.min(a.y,b.y)
        local floor = p.bank and -0.5 or low-1.15
        box(x,z,length,2*(Width.half+Width.flare(low)),floor,low-floor-0.18,yaw,0.8)
    end
end

local function retainingWall(k,p)
    local a,b = p.a,p.b
    if math.min(a.y,b.y) < 1 then return end
    if a.z==b.z then
        k = k:at(0,0,0,-90)
        a,b = {x=a.z,y=a.y,z=-a.x},{x=b.z,y=b.y,z=-b.x}
    end
    local l,r = math.min(a.z,b.z),math.max(a.z,b.z)
    local h,t = a.y-0.94,b.y-0.94
    if a.z>b.z then h,t=t,h end
    for s = -1,1,2 do
        local x = a.x+(Width.half-0.03)*s
        local v,w = l,r
        local y,u = h,t
        if s<0 then v,w,y,u = r,l,t,h end
        k:tri(x,-0.26,v,x,y,v,x,u,w,concrete)
        k:tri(x,-0.26,v,x,u,w,x,-0.26,w,concrete)
        if p.reflect and k.detail < 2 then
            k:box(x,y/2,v,0.028,y,0.042,0x444843)
        end
    end
    local high = a.y>b.y and a or b
    if high.y == 9 or high.z==11648 then k:box(high.x,high.y/2-0.5,high.z,2*Width.half-0.06,high.y-0.72,0.2,concrete) end
end

-- Bridge the kerb cut between a street and the foot of its ramp.
local mouths = Buckets.new(48)
for _,path in ipairs(Feeds.paths) do
    local entry = path[1].y==0
    local a,b = path[entry and 1 or #path],path[entry and 2 or #path-1]
    local yaw = math.atan2(b.x-a.x,b.z-a.z)
    local p = {x=a.x,y=0,z=a.z,yaw=yaw,entry=entry}
    mouths:add(p,a.x+24,a.z+24,a.x+24,a.z+24)
end

-- Climb from the edge of the street to the first ramp face twelve metres from its centreline.
function Feeds.apron(distance)
    return 0.03+(0.049-0.03)*(distance-avenue)/(12-avenue)
end

local function approach(k,entry)
    local road = M.road+0x333536
    local w,h,t = Width.mouth,Feeds.apron(avenue),Feeds.apron(12)
    local start = avenue-12
    k:tri(-w,h,start,-w,t,0,w,t,0,road)
    k:tri(-w,h,start,w,t,0,w,h,start,road)
    if k.detail>=3 then return end
    local arrow = k:at(0,(h+t)/2+0.012,start/2,entry and 0 or 180)
    local paint = M.chalk+0xd2cabb
    arrow:box(0,0,0,0.18,0.012,2.52,paint)
    for s=-1,1,2 do
        arrow:box(s*0.36,0,0.73,0.19,0.014,1.33,paint,-s*34)
        local stripe = (Width.stripe+Width.flare(0))*s
        local l,r = stripe-0.055,stripe+0.055
        local a,b = h+0.01,t+0.01
        k:tri(l,a,start,l,b,0,r,b,0,paint)
        k:tri(l,a,start,r,b,0,r,a,start,paint)
    end
end

function Feeds.draw(g,cell,detail)
    for _,p in ipairs(mouths:at(cell.x,cell.z) or {}) do
        approach(Frame.new(g,detail==3 and origin or cell,p,detail),p.entry)
    end
    local list = bins:at(cell.x,cell.z)
    if not list then return end
    local k = Frame.new(g,detail==3 and origin or cell,origin,detail)
    for _, p in ipairs(list) do
        deck(k,p)
        if p.bank then retainingWall(k,p) end
    end
end

return Feeds
