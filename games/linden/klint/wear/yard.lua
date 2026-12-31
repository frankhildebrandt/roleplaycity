local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Repairs = require("games.linden.scenery.traces.models.repairs")
local Paving = require("games.linden.klint.wear.paving")
local Salvage = require("games.linden.klint.freight.salvage")
local cut, filler = M.asphalt+0x35312d, M.concrete+0x89857a
local exposed = M.concrete+0x50493d
local rubber, dust = M.asphalt+0x474440, M.asphalt+0x57524b
local edge = {1,0.64,1.15,0.72,0.97,1.19,0.58,0.83}

-- Inward distance, X on each approach and tread half-width. Both ends meet at the shared slab edge.
local crane = {
    {-17.6,-2.4,1.3,0.016}, {-13,-2.4,0.9,0.069}, {-8,-2.1,1.2,0.042},
    {-3.2,-0.8,2.1,0.087}, {2,1.64,4,0.096}, {7,4.27,5.1,0.073},
    {11,5.3,5.25,0.046}, {16,5.4,5.4,0.083}, {19.5,5.4,5.4,0.061},
}
local stacks = {
    {-17.9,0.3,2.6,0.022}, {-14,1.18,2.4,0.066}, {-8.6,2.3,1.12,0.092},
    {-4.3,2.48,0.66,0.047}, {3,2.1,0.73,0.075}, {9,1.55,1.22,0.093},
    {15,1.35,1.35,0.041}, {19.5,1.35,1.35,0.069},
}
local salvage = {
    {-17.8,0.46,1.41,0.027}, {-13,0.78,1.24,0.094}, {-6,1,1.31,0.068},
    {0,1.29,1,0.042}, {8.1,1.09,0.7,0.092}, {15,1,1,0.052}, {19.5,1,1,0.084},
}
local tanks = {
    {-17.9,-4.3,-2.43,0.021}, {-12,-2.75,-2.08,0.074}, {-5.6,-2.14,-1.97,0.091},
    {1.5,-2,-2.06,0.063}, {8,-1.86,-2.28,0.035}, {15,-2,-2,0.092}, {19.5,-2,-2,0.072},
}
local wheels = {-1.09,-0.87,0.87,1.09}

-- Offset twin tyres across the tangent. Adjacent spans share corners even through the turn.
local function tracks(k,path,side)
    local col = side == 1 and 2 or 3
    local x,z,nx,nz,r
    for i,p in ipairs(path) do
        local a,b = path[math.max(1,i-1)],path[math.min(#path,i+1)]
        local dx,dz = (b[1]-a[1])*side,a[col]-b[col]
        local len = math.sqrt(dx*dx+dz*dz)
        dx,dz = dx/len,dz/len
        local u,v,w = p[col],p[1]*side,p[4]
        if i > 1 then
            for _,offset in ipairs(wheels) do
                local l,m = x+nx*(offset-r),z+nz*(offset-r)
                local q,t = u+dx*(offset+w),v+dz*(offset+w)
                local color = math.abs(offset)>1 and rubber or dust
                k:tri(l,0.031,m,u+dx*(offset-w),0.031,v+dz*(offset-w),q,0.031,t,color)
                k:tri(l,0.031,m,q,0.031,t,x+nx*(offset+r),0.031,z+nz*(offset+r),color)
            end
        end
        x,z,nx,nz,r = u,v,dx,dz,w
    end
    local stop = path[3]
    Paint.spot(k,stop[col],0.032,stop[1]*side,0.61,1.16,M.asphalt+0x393631,edge)
    Paint.spot(k,stop[col]+0.18,0.035,(stop[1]-0.41)*side,0.26,0.44,0x363533,edge)
end

-- The bright running face sits on the rail head. Oxide collects at the sleeper ends.
local function rails(k,side)
    for s=-1,1,2 do
        Paint.sheet(k,s*10,0.109,0,0.086,39,M.iron+0xa09888)
        for i=-7,8,3 do
            local x,z = s*(10.98+0.04*((i+s)%4)),(2*i+0.16)*side
            Paint.spot(k,x,0.032,z,0.32,0.31+i%4*0.09,M.soil+0x76452f,edge)
        end
    end
end

-- A saw cut stops at the expansion joint. The opposite slab has lost its edge.
local function joint(k,width)
    Paint.sheet(k,0,0.002,0.35,width,0.7,cut)
    Paint.sheet(k,0,0.004,0.36,width-0.058,0.644,filler)
    k:tri(-0.88,0.002,-0.01,0.12,0.002,-0.01,-0.36,0.002,-0.23,exposed)
    k:tri(-0.32,0.002,-0.01,0.63,0.002,-0.01,0.16,0.002,-0.16,exposed)
    Paint.stroke(k,0.005,0.043,cut,{-0.36,-0.18,-0.52,-0.45,-0.45,-0.53,-0.74,-0.92,-0.78,-1.23})
    for i=-2,2 do
        Paint.sheet(k,i*0.17,0.006,0.51,0.022,0.24,0x776f61,13)
    end
end

-- Pair the approach with the patched joint on the same working strip.
local function approach(site,side)
    if site.crane then return crane,4.5+side*2 end
    if not site.plant then return stacks,2+side*0.5 end
    if site.plant==Salvage then return salvage,1 end
    return tanks,-2
end

return function(k,site)
    local side = site.z%48<24 and 1 or -1
    local path,x = approach(site,side)
    tracks(k,path,side)
    if site.crane then rails(k,side) end
    joint(k:at(x,0.034,0,side==1 and 0 or 180),site.crane and 2.45 or 1.68)
    if not site.plant then
        Paving.crack(k:at(x-0.9,0.033,side*(4.875-1),90*side),site.z)
        Repairs.nahtverguss(k:at(x,0.034,-side*9.75,9*side))
    else
        Repairs.stopfbeton(k:at(-0.4,0.034,-side*4.875,35))
    end
end
