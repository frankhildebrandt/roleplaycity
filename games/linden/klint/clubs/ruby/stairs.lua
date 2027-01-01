local M = require("games.linden.scenery.materials")
local Loft = require("games.linden.klint.clubs.ruby.loft")
local Stairs = {}
local s = Loft.stair
local boards,runner,brass = M.planks+0x4a2328,M.wear+0x5a1826,M.lacquer+0xb98a4a
local wall,amber = M.wear+0x682434,0x01ffb070
local wide = s.first[1]-s.first[2]

-- One step with a carpet runner. The nosing points down the lane.
local function step(k,x,z,width,top,height,side)
    k:box(x,top-height/2,z,s.tread,height,width,boards)
    k:box(x,top+0.004,z,s.tread,0.008,width-0.3,runner)
    k:rod(x-side*s.tread/2,top-0.01,z-width/2,x-side*s.tread/2,top-0.01,z+width/2,0.012,brass,6)
end

-- Two triangles between the slopes of a lane, seen from both sides.
local function slope(k,z,x1,x2,low1,low2,high1,high2)
    for t=-1,1,2 do
        local v = z+t*0.04
        local a,b = {x1,low1,v},{x2,low2,v}
        local c,d = {x2,high2,v},{x1,high1,v}
        if t<0 then a,b,c,d = b,a,d,c end
        k:tri(a[1],a[2],a[3],b[1],b[2],b[3],c[1],c[2],c[3],wall)
        k:tri(a[1],a[2],a[3],c[1],c[2],c[3],d[1],d[2],d[3],wall)
    end
end

-- The wall between the lanes ends in a handrail that follows the upper lane.
local function divider(k)
    local z = -1.46
    local high,low = Loft.y+0.95,Loft.y/2+0.95
    slope(k,z,s.x,s.turn,0,0,high,low)
    k:box((2.3+s.x)/2,Loft.under/2,z,s.x-2.3,Loft.under,0.08,wall)
    k:box(s.x,high/2,z,0.03,high,0.1,brass)
    k:box(s.turn,low/2,z,0.03,low,0.1,brass)
    k:rod(s.x,high,z,s.turn,low,z,0.032,brass,8)
end

local function rails(k)
    local half = Loft.y/2
    k:rod(s.x,0.95,-0.3,s.turn,half+0.95,-0.3,0.022,brass,8)
    k:rod(s.turn,half+0.95,-2.54,s.x,Loft.y+0.95,-2.54,0.022,brass,8)
    for i=0,3 do
        local x = s.x+0.3+i*0.8
        local y = (x-s.x)/s.run*half
        k:rod(x,y+0.95,-0.3,x,y+0.95,-0.235,0.01,brass,6)
        k:rod(x,Loft.y-y+0.95,-2.54,x,Loft.y-y+0.95,-2.61,0.01,brass,6)
        k:box(x,y+0.34,-1.414,0.12,0.03,0.014,amber)
        k:box(x,Loft.y-y+0.24,-2.614,0.12,0.03,0.014,amber)
    end
end

-- The underside of the upper lane and a wall below it close the coat room.
function Stairs.draw(k)
    if k.detail>0 then return end
    local half,z = Loft.y/2,(s.second[1]+s.second[2])/2
    for i=1,s.count do
        step(k,s.x+(i-0.5)*s.tread,(s.first[1]+s.first[2])/2,wide,i*s.rise,s.rise+0.05,1)
        step(k,s.x+(i-0.5)*s.tread,z,s.second[1]-s.second[2],Loft.y-(i-1)*s.rise,s.rise+0.05,-1)
    end
    k:box((s.turn+6.98)/2,half-0.06,-1.44,6.98-s.turn,0.12,2.4,boards)
    k:tri(s.x,Loft.under-0.1,-1.5,s.turn,half-0.2,-2.62,s.turn,half-0.2,-1.5,wall)
    k:tri(s.x,Loft.under-0.1,-1.5,s.x,Loft.under-0.1,-2.62,s.turn,half-0.2,-2.62,wall)
    k:box(4.8,1.3,z,0.06,2.6,1.12,wall)
    k:box(4.83,Loft.y-0.1,-0.2,4.3,0.5,0.18,wall)
    divider(k)
    rails(k)
end

function Stairs.lights(lamp) lamp(5.4,5.5,-1.5,5.6,0xffa468,0.9) end

return Stairs
