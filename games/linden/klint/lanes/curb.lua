local Curb = {}
local min = math.min
local Grime = require("games.linden.klint.grime")
local M = require("games.linden.scenery.materials")
local Line = require("games.linden.klint.lanes.line")
local face, bevel = M.concrete+0x9a9587, M.concrete+0xd7d0bc
local walk, joint = M.flags+0x79776f, M.concrete+0x474640
local gutter = M.asphalt+0x282b2c
local granite = M.palette(M.concrete,{0xb7b2a1,0xc0baac,0xb1aa9b,0xbab5a8})

-- The strip is wound from the gutter to the back of the pavement, facing the road and sky.
local function strip(k,a,b,l,h,r,t,color,second)
    local ax,az = a.x-k.ox,a.z-k.oz
    local bx,bz = b.x-k.ox,b.z-k.oz
    local u,v = ax+a.nx*l,az+a.nz*l
    local x,z = bx+b.nx*l,bz+b.nz*l
    local m,n = ax+a.nx*r,az+a.nz*r
    local p,q = bx+b.nx*r,bz+b.nz*r
    local left,right = 0.041+h*a.h,0.041+h*b.h
    local top,endHeight = 0.041+t*a.h,0.041+t*b.h
    if r==1.5 and a.crossing then top,endHeight=0.172,0.172 end
    k:tri(u,left,v, m,top,n, p,endHeight,q,color)
    k:tri(u,left,v, p,endHeight,q, x,right,z,second or color)
end

local function along(a,b,t)
    local depth = a.depth or 1.5
    return {depth=depth+((b.depth or 1.5)-depth)*t,x=a.x+(b.x-a.x)*t,z=a.z+(b.z-a.z)*t,
        nx=a.nx+(b.nx-a.nx)*t,nz=a.nz+(b.nz-a.nz)*t,h=a.h+(b.h-a.h)*t}
end

-- Joints need a raised kerb. On a fully dropped one they would share a plane with the stone.
local function stones(k,a,b)
    local length = math.sqrt((b.x-a.x)^2+(b.z-a.z)^2)
    local n = math.max(1,math.floor(length/1.26+0.5))
    local start = a
    for i=1,n do
        local finish = i==n and b or along(a,b,i/n)
        local tint = math.floor(start.x*1.7+start.z*3.1)
        strip(k,start,finish,0.048,0.15,0.31,0.147,granite[tint%4+1])
        if length>0.38 and start.h>0 then
            local edge = along(a,b,(i-1)/n+0.021/length)
            strip(k,start,edge,-0.005,0.01,-0.005,0.13,joint)
            strip(k,start,edge,0,0.154,i%2==1 and 1.49 or 0.32,i%2==1 and 0.138 or 0.153,joint)
            local deep = min(start.depth or 1.5,edge.depth or 1.5)
            if i%2==1 and deep>1.6 then strip(k,start,edge,1.49,0.138,deep-0.01,0.138,joint) end
        end
        start = finish
    end
end

-- Extend slabs behind the lamp line to the house fronts. Keep the inner radius clear at turns.
local function rear(k,a,b)
    local da,db = a.depth or 1.5,b.depth or 1.5
    local x,z = a.x-k.ox,a.z-k.oz
    local u,v = b.x-k.ox,b.z-k.oz
    local ax,az,bx,bz = x+a.nx*da,z+a.nz*da,u+b.nx*db,v+b.nz*db
    local h,t = 0.041+0.131*a.h,0.041+0.131*b.h
    if a.crossing then h,t=0.172,0.172 end
    if da>1.5 then k:tri(x+1.5*a.nx,h,z+1.5*a.nz,ax,h,az,bx,t,bz,walk) end
    if db>1.5 then k:tri(x+1.5*a.nx,h,z+1.5*a.nz,bx,t,bz,u+1.5*b.nx,t,v+1.5*b.nz,walk) end
    if k.detail then
        k:tri(ax,h,az,ax,-0.025,az,bx,-0.025,bz,face)
        k:tri(ax,h,az,bx,-0.025,bz,bx,t,bz,face)
    end
end

function Curb.top(k,a,b)
    strip(k,a,b,0,0.116,0.048,0.15,bevel)
    if k.detail==0 then stones(k,a,b) else strip(k,a,b,0.048,0.15,0.31,0.147,granite[1]) end
    strip(k,a,b,0.31,0.147,1.5,0.131,walk)
    rear(k,a,b)
end

function Curb.draw(k,p)
    if k.detail==3 then return end
    local a,b = p.a,p.b
    k.ox,k.oz = p.x,p.z
    strip(k,a,b,0,0,0,0.116,face)
    Curb.top(k,a,b)
    if p.stripe or not p.corner and not a.crossing and not b.crossing and a.h==1 and b.h==1 then
        strip(k,a,b,-0.4,0.017,-0.16,0.017,Line.tints(k,Line.white,"street",-0.18,0.06))
    end
    if k.detail<2 then strip(k,a,b,-0.157,0.015,0,0.015,gutter) end
    if k.detail==0 then Grime.lane(k,p) end
end

return Curb
