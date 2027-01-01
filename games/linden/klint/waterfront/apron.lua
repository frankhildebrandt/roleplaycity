local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Quays = require("games.linden.klint.quays")
local slab, joint = M.concrete+0x6a665e, M.concrete+0x47443e
local patch, rust, soot = M.concrete+0x7c786f, M.concrete+0x6b5242, M.concrete+0x4c4944
local inner, lift = Quays.width/2-0.06, 0.016
local outline = {1,0.72,1.12,0.84,0.95,1.18,0.66,0.9}

-- The broken rim ends at the same place for both sections that share it.
local function rim(k,p,x)
    local u,v = p.x+x*k.c,p.z-x*k.s
    return Quays.apron+0.28+0.26*math.sin(u*2.3+v*1.7)
end

-- Ends follow the bisector. A tight inside bend closes to a point instead of folding over.
local function ends(p,left,right)
    local half = p.w/2
    return function(side,z)
        local x = half-z*(side<0 and left or right)
        return side*math.max(0.02,x)
    end
end

-- A sawn repair, rust washed out of the coping and a crack that wanders off towards the town.
local function wear(k,p,seed,y)
    local x = (seed%5-2)*p.w*0.13
    if seed%4==0 then
        local w,d,turn = 1.1+seed%7*0.22,0.8+seed%3*0.45,seed%5-2
        Paint.sheet(k,x,y+0.008,2.4,w+0.07,d+0.07,joint,turn)
        Paint.sheet(k,x,y+0.011,2.4,w,d,patch,turn)
    end
    if seed%3==1 then Paint.spot(k,-x,y+0.007,1.5,0.5,0.8,rust,outline,slab) end
    if seed%3==2 then Paint.spot(k,-x,y+0.007,3,1.5,0.9,soot,outline,slab) end
    if seed%7<2 then
        local points, u = {}, x
        for i = 0,6 do
            points[2*i+1],points[2*i+2] = u,0.95+i*0.66
            u = u+0.26*math.sin(seed+i*2.1)+0.12
        end
        Paint.stroke(k,y+0.01,0.032,joint,points)
    end
end

-- The slab behind the coping. It hides where the coarse land drops to the sea bed.
return function(k,p,left,right)
    local y = lift-p.y
    local at = ends(p,left,right)
    local a,b = at(-1,inner),at(1,inner)
    local n = k.detail<2 and math.max(1,math.floor(p.w/3.5)) or 1
    local x,u = a,at(-1,rim(k,p,-p.w/2))
    local z = rim(k,p,-p.w/2)
    for i = 1,n do
        local t = i/n
        local w = rim(k,p,p.w*(t-0.5))
        local m,q = a+(b-a)*t,at(-1,w)+(at(1,w)-at(-1,w))*t
        k:tri(x,y,inner,u,y,z,q,y,w,slab)
        k:tri(x,y,inner,q,y,w,m,y,inner,slab)
        x,u,z = m,q,w
    end
    if k.detail>0 then return end
    Paint.sheet(k,b-0.03,y+0.009,(inner+Quays.apron)/2,0.11,Quays.apron-inner-0.1,joint)
    if p.w>6 then wear(k,p,math.floor(p.x*71+p.z*53)%997,y) end
end
