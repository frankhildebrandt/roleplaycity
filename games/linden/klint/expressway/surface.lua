local Deck = require("games.linden.klint.expressway.deck")
local M = require("games.linden.scenery.materials")
local Repairs = require("games.linden.scenery.traces.models.repairs")
local Spills = require("games.linden.scenery.traces.models.spills")
local iron, concrete = M.iron+0x3e4444, M.concrete+0x79776d
local Line = require("games.linden.klint.lanes.line")
local Asphalt = require("games.linden.klint.expressway.asphalt")
local stripe, yellow = Line.white, Line.yellow
local rim = Line.rim

-- Extrude a trapezoid between vertical end faces. All ramp joints meet on the same station. Asphalt on top may have
-- its own colour for either triangle.
local function cast(k,height,a,b,z,base,top,w,d,color,wall,one,two)
    local ya,yb = height(a),height(b)
    local p,q = ya+base,yb+base
    if wall then p,q = -0.4,-0.4 end
    local u,v = ya+top,yb+top
    local l,r = z-w/2,z+w/2
    local m,n = z-d/2,z+d/2
    local function face(y1,z1,y2,z2,y3,y4,first,second)
        k:tri(a,y1,z1, a,y2,z2, b,y3,z2, first or color)
        k:tri(a,y1,z1, b,y3,z2, b,y4,z1, second or color)
    end
    face(p,l,u,m,v,q)
    face(u,m,u,n,v,v,one,two)
    face(u,n,p,r,q,v)
    if not wall then face(p,r,p,l,q,q) end
    k:tri(a,p,l, a,u,n, a,u,m, color)
    k:tri(a,p,l, a,p,r, a,u,n, color)
    k:tri(b,q,l, b,v,m, b,v,n, color)
    k:tri(b,q,l, b,v,n, b,q,r, color)
end

local function mark(k,height,a,b,z,paint)
    local p,q = height(a)+0.061,height(b)+0.061
    local l,r = z-rim,z+rim
    local one,two = Line.tints(k,paint,"highway",-rim,rim)
    k:tri(a,p,l, a,p,r, b,q,r, one)
    k:tri(a,p,l, b,q,r, b,q,l, two)
end

local function barrier(k,height,a,b,z)
    if k.detail > 1 then
        cast(k,height,a,b,z,0,1.08,0.5,0.28,concrete)
        return
    end
    cast(k,height,a,b,z,0,0.43,0.5,0.29,concrete)
    cast(k,height,a,b,z,0.43,1.08,0.29,0.22,concrete)
    if k.detail == 0 then
        for x = a+3,b-1,6 do
            local y = height(x)
            k:box(x,y+0.74,z,0.025,0.64,0.297,0x444643)
            k:box(x,y+0.93,z,0.19,0.081,0.3,z==0 and 0x18e8a649 or 0x18e3d8b5)
        end
    end
end

local function lane(k,height,a,b,s,junction)
    mark(k,height,a,b,s*0.49,yellow)
    if junction then
        for x=math.floor(a/4)*4,b,4 do
            if x+2>a and x<b then mark(k,height,math.max(a,x),math.min(b,x+2),s*Deck.stripe,stripe) end
        end
    else
        mark(k,height,a,b,s*Deck.stripe,stripe)
    end
    for x = math.floor(a/12)*12,b-1,12 do
        if x+5 > a then mark(k,height,math.max(x+1,a),math.min(x+5,b),s*Deck.lane,stripe) end
    end
    if k.detail > 0 or height(a) ~= height(b) then return end
    local x = (a+b)/2
    local y = height(x)+0.054
    if x%5 < 3 then
        Repairs.nahtverguss(k:at(x+2*s,y,s*2.35,x%29))
    else
        Spills.oelhaut(k:at(x-2*s,y,s*6.9,x%52))
    end
    local drain = s*(Deck.stripe+0.03)
    k:box(x-4,y,drain,0.93,0.007,0.32,iron)
    for i = -3,3 do k:box(x-4+i*0.117,y+0.006,drain,0.052,0.006,0.26,0x191b1d) end
end

-- The through divider is continuous, even beside accelerating traffic.
return function(k,a,b,height,junction,rail)
    local ramp = height(a) ~= height(b)
    local width = Deck.width
    cast(k,height,a,b,0,-0.55,-0.049,width-0.02,width-0.02,concrete,ramp)
    cast(k,height,a,b,0,-0.05,0.049,width,width,Asphalt.plain,false,Asphalt.tints(k,"deck",-width/2,width/2))
    barrier(k,height,a,b,0)
    for s = -1,1,2 do
        if not junction then rail(k,a,height(a),s*Deck.rail,b,height(b),s*Deck.rail,s,true) end
        if k.detail < 3 then lane(k,height,a,b,s,junction) end
        if ramp and k.detail < 2 then
            for x = a+2,b-1,4 do
                local y = height(x)
                local face = s*(Deck.edge-0.01)
                k:box(x,y/2-0.09,face,0.048,y,0.028,0x434847)
                k:box(x+0.28,y*0.64,face,0.077,y*0.44,0.02,0x5c5b51)
            end
        end
    end
end
