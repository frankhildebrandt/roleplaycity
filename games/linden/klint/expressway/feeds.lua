local Wharf = require("games.linden.klint.expressway.ramps")
local Buckets = require("engine.world.buckets")
local Frame = require("games.linden.scenery.city.frame")
local M = require("games.linden.scenery.materials")
local deck = require("games.linden.klint.expressway.clover.mesh")
local Feeds = {paths={}}
local origin = {x=0,y=0,z=0,yaw=0}
local bins,spans = Buckets.new(48),{}
local concrete = M.concrete+0x66655e

-- Leave the through lane parallel at both ends of the 44 m acceleration section.
local function centre(u)
    local f = math.max(0,(u-72)/44)
    return 15-9.5*f*f*(3-2*f)
end

function Feeds.height(x,z)
    if x>=376 and x<=492 and math.abs(math.abs(z-12168)-centre(492-x))<=2.2 then
        return math.min(9,(492-x)/8)
    end
    if z < 11796 or z > 12060 then return end
    local offset = x-(x<408 and -168 or 984)
    local u = z-11892
    if offset>0 then u = z <= 11912 and z-11796 or 12060-z end
    if u >= 0 and u <= 116 and math.abs(math.abs(offset)-centre(u)) <= 2.2 then
        return math.min(9,u/8)
    end
end

local function store(p)
    local x,z = (p.a.x+p.b.x)/2+24,(p.a.z+p.b.z)/2+24
    bins:add(p,x,z,x,z)
    spans[#spans+1] = p
end

local function build(cx,s,exit,park)
    local path,prev = {}
    local start = exit and 11912 or s>0 and 12060 or 11892
    for j = 0,116,2 do
        local u = exit and 116-j or j
        local x,y,z = cx+s*centre(u),math.min(9,u/8),start-s*j
        local dx,dz = -s,0
        if park then x,z,dx,dz = 492-u,12168+s*centre(u),0,-s end
        local p = {x=x,y=y,z=z,dx=dx,dz=dz}
        path[#path+1] = p
        if prev then
            local edge = exit and u+2 or u
            local span = {a=prev,b=p,clear=edge<=94,reflect=edge%6==0,bank=edge<=72}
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
        local low,h = math.min(a.y,b.y),math.abs(b.y-a.y)+1.08
        local dx,dz = a.dx+b.dx,a.dz+b.dz
        box(x-dx,z-dz,length+0.13,0.4,low,h,yaw)
        if p.clear then box(x+dx,z+dz,length+0.13,0.4,low,h,yaw) end
        local floor = p.bank and -0.5 or low-1.15
        box(x,z,length,4.4,floor,low-floor-0.18,yaw,0.8)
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
        local x = a.x+2.17*s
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
    if high.y == 9 or high.z==11648 then k:box(high.x,high.y/2-0.5,high.z,4.34,high.y-0.72,0.2,concrete) end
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

local function approach(k,entry)
    k:box(0,0.049,-3.1,5.6,0.125,6.2,M.asphalt+0x333536)
    if k.detail>=3 then return end
    local arrow = k:at(0,0.12,-3,entry and 0 or 180)
    local paint = M.chalk+0xd2cabb
    arrow:box(0,0,0,0.18,0.012,2.52,paint)
    for s=-1,1,2 do
        arrow:box(s*0.36,0,0.73,0.19,0.014,1.33,paint,-s*34)
        k:box(2.07*s,0.12,-3.1,0.11,0.012,6.2,paint)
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
