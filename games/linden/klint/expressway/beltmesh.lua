local Lane = require("games.linden.klint.expressway.auxiliary")
local Mesh = require("games.linden.klint.expressway.mesh")
local Deck = require("games.linden.klint.expressway.deck")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Repairs = require("games.linden.scenery.traces.models.repairs")
local concrete, base = M.concrete+0x79776d, M.concrete+0x555753
local iron, rust, zinc = M.iron+0x323d40, M.iron+0x794435, M.iron+0x5c6360
local Line = require("games.linden.klint.lanes.line")
local road, stripe, yellow = M.road+0x4f4e4c, Line.white, Line.yellow
local rim = Line.rim

-- Intersect each edge of the section with both mitre planes, including the rail caps.
local function ends(p,z)
    return -p.length/2+p.left*z,p.length/2+p.right*z
end

local function face(k,p,y,z,h,v,color,second)
    local a,b = ends(p,z)
    local c,d = ends(p,v)
    k:tri(a,y,z, c,h,v, d,h,v, color)
    k:tri(a,y,z, d,h,v, b,y,z, second or color)
end

local function barrier(k,p,z)
    for s = -1,1,2 do
        local foot,hip,cap = z+0.25*s,z+0.145*s,z+0.11*s
        if s < 0 then
            face(k,p,9,foot,9.43,hip,concrete)
            face(k,p,9.43,hip,10.08,cap,concrete)
        else
            face(k,p,10.08,cap,9.43,hip,concrete)
            face(k,p,9.43,hip,9,foot,concrete)
        end
    end
    face(k,p,10.08,z-0.11,10.08,z+0.11,concrete)
    if k.detail > 0 then return end
    local a,b = ends(p,z)
    local n = math.max(1,math.floor((b-a)/6+0.5))
    for i = 1,n do
        local x = a+(b-a)*(i-0.5)/n
        k:box(x,9.74,z,0.025,0.64,0.297,0x444643)
        k:box(x,9.93,z,0.19,0.081,0.3,z==0 and 0x18e8a649 or 0x18e3d8b5)
    end
end

local function line(k,p,z,paint)
    face(k,p,9.061,z-rim,9.061,z+rim,Line.tints(k,paint,"highway",-rim,rim))
end

local function dash(k,x,y,z,length)
    Line.draw(k,x-length/2,x+length/2,y,z,stripe,"highway",-rim,rim)
end

local function markings(k,p,s,open)
    local z,edge = s*Deck.lane,s*Deck.stripe
    line(k,p,s*0.49,yellow)
    if open then
        local n = math.ceil(p.length/4)
        local step = p.length/n
        for i=1,n do dash(k,(i-0.5)*step-p.length/2,9.065,edge,step/2) end
    else
        line(k,p,edge,stripe)
    end
    local a,b = ends(p,z)
    local n = math.max(1,math.floor(p.length/12+0.5))
    local step = (b-a)/n
    for i = 1,n do dash(k,a+step*(i-0.5),9.061,z,step/3) end
    if k.detail > 0 then return end
    if p.pier then
        local width = 2*Deck.lane-0.59
        Paint.sheet(k,0,9.055,z,0.118,width,iron)
        Paint.sheet(k,0,9.058,z,0.049,width,0x1f2221)
    elseif p.lamp and s == 1 then
        Repairs.nahtverguss(k:at(0,9.054,2.38,34))
    end
end

-- Warren trusses run continuously along the fascia, with transverse floor beams at each panel.
local function girder(k,p,s)
    local z = Deck.girder*s
    local a,b = ends(p,z)
    face(k,p,7.115,z+0.37,7.115,z-0.37,iron)
    face(k,p,7.115,z-0.37,7.33,z-0.37,iron)
    face(k,p,7.33,z-0.37,7.33,z+0.37,iron)
    face(k,p,7.33,z+0.37,7.115,z+0.37,iron)
    if k.detail == 3 then
        face(k,p,7.33,z-0.1,8.45,z-0.1,rust)
        face(k,p,8.45,z+0.1,7.33,z+0.1,rust)
        return
    end
    local n = 2*math.max(1,math.floor((b-a)/6+0.5))
    local step = (b-a)/n
    for i = 0,n-1 do
        local x,h = a+i*step,i%2 == 0 and 7.29 or 8.45
        k:rod(x,h,z,x+step,15.74-h,z,0.146,rust)
        if i%2 == 1 and k.detail < 2 then
            k:box(x,7.87,z,0.17,1.22,0.38,iron)
            k:box(x,8.39,z,0.47,0.28,0.48,rust)
            if k.detail == 0 then
                k:box(x,8.71,(Deck.edge-0.005)*s,0.15,0.43,0.024,0x535147)
                for j = -1,1 do k:box(x+0.15*j,8.39,z+s*0.25,0.061,0.07,0.032,zinc) end
            end
        end
    end
end

local function pier(k)
    k:box(0,-8.72,0,4.52,14.56,Deck.width-1.92,base)
    k:box(0,2.88,0,4.52,8.64,Deck.width-1.92,concrete)
    k:box(0,7.58,0,5.33,0.94,Deck.width-0.05,base)
    if k.detail == 3 then return end
    for s = -1,1,2 do
        k:box(0,4.66,s*(Deck.edge-0.94),0.53,4.82,0.28,rust)
        k:box(0,5.04,s*(Deck.edge-0.77),0.36,0.45,0.16,0x18fa8245)
        if k.detail < 2 then
            k:box(0,6.89,s*(Deck.edge-1.02),4.19,0.31,0.43,iron)
            for i = -1,1 do k:box(i*1.72,0.34,s*(Deck.edge-0.97),0.24,4.01,0.29,base) end
        end
    end
end

return function(k,p)
    local edge = Deck.edge
    face(k,p,8.45,-edge,9.049,-edge,concrete)
    face(k,p,9.049,-edge,9.049,edge,road)
    face(k,p,9.049,edge,8.45,edge,concrete)
    face(k,p,8.45,edge,8.45,-edge,base)
    barrier(k,p,0)
    for s = -1,1,2 do
        local open = p.open=="both" or p.open==s
        if p[s] then
            Lane.draw(k,p[s])
        elseif not open then
            local z = s*Deck.rail
            local a,b = ends(p,z)
            Mesh.rail(k,a,9,z,b,9,z,s,true)
        end
        if k.detail < 3 then markings(k,p,s,open) end
        girder(k,p,s)
    end
    k:box(0,8.03,0,0.48,0.91,Deck.width-1.12,iron)
    if p.pier then pier(k) end
    if p.lamp then Mesh.lamp(k,0,9) end
end
