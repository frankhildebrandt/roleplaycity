local M = require("games.linden.scenery.materials")
local plum,brass = M.planks+0x35161c,M.lacquer+0xb98a4a
local deep,seam,arm = 0.62,0.008,0.13
local low,top = 0.45,1.01
-- The back turns through the corner on this radius instead of meeting in an edge.
local bend = 0.48

-- Only the close view rounds the upholstery. Farther away plain boxes keep the outline.
local function rounding(k) return k.detail==0 and 1 or 0 end

-- Upholster a straight run of the back between two distances from the corner. Its frame faces local +Z.
local function straight(k,side,from,to,color)
    local w = to-from
    k:bevel(side*(from+to)/2,(low+top)/2,0.07,w,top-low,0.14,color,0.05*rounding(k),0.05,true)
    if k.detail>0 then return end
    local n = math.floor(w/0.19+0.5)
    for i=1,n do k:bevel(side*(from+(i-0.5)*w/n),(low+top)/2,0.15,w/n-0.012,top-low-0.08,0.05,color,0.024,0.02) end
end

-- Carry the same channels around the corner and close the gap towards both walls with a ledge.
local function turn(k,color)
    local n = k.detail==0 and 4 or 2
    local step = math.pi/2/n
    for i=1,n do
        local a = (i-0.5)*step
        local f = k:at(bend-(bend-0.07)*math.cos(a),0,bend-(bend-0.07)*math.sin(a),90-math.deg(a))
        f:bevel(0,(low+top)/2,0,2*bend*math.tan(step/2),top-low,0.14,color,0.05*rounding(k),0.05,true)
        if k.detail==0 then f:bevel(0,(low+top)/2,0.08,2*(bend-0.15)*math.tan(step/2),top-low-0.08,0.05,color,0.024,0.02) end
        local u,v = bend-(bend-0.05)*math.cos(a-step/2),bend-(bend-0.05)*math.sin(a-step/2)
        local s,t = bend-(bend-0.05)*math.cos(a+step/2),bend-(bend-0.05)*math.sin(a+step/2)
        k:tri(0,top-0.03,0,u,top-0.03,v,s,top-0.03,t,plum)
        k:tri(0,top-0.03,0,s,top-0.03,t,u,top-0.03,v,plum)
    end
end

-- One wing of the couch with its plinth, two cushions and a rounded armrest. The side gives its direction along X.
local function wing(k,side,length,color)
    local x,w = side*(deep+length)/2,(length-arm-deep)/2
    k:box(x,0.12,deep/2-0.03,length-deep,0.22,deep-0.08,plum)
    k:box(x,0.215,deep-0.066,length-deep,0.018,0.012,brass)
    for i=1,2 do k:bevel(side*(deep+(i-0.5)*w),0.345,deep/2,w-seam,0.23,deep,color,0.07*rounding(k),0.06,true) end
    k:bevel(side*(length-arm/2),0.44,deep/2,arm,0.42,deep,color,0.05*rounding(k),0.05,true)
    straight(k,side,bend,length,color)
end

-- A velvet corner couch in one piece. The frame starts in the corner of the room. The wings run along local +X and +Z.
return function(k,right,left,color)
    k:box(deep/2,0.12,deep/2,deep,0.22,deep,plum)
    k:bevel(deep/2,0.345,deep/2,deep-seam,0.23,deep-seam,color,0.07*rounding(k),0.06,true)
    turn(k,color)
    wing(k,1,right,color)
    wing(k:at(0,0,0,90),-1,left,color)
end
