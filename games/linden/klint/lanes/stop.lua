local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Stop = {}
local iron,steel = M.iron+0x343936,M.iron+0x777c77
local white,red = 0xe7ddc9,M.iron+0x922c24

local function octagon(k,r,z,color)
    for i=1,8 do
        local a,b = (i-0.5)*math.pi/4,(i+0.5)*math.pi/4
        k:tri(0,0,z,r*math.cos(a),r*math.sin(a),z,r*math.cos(b),r*math.sin(b),z,color)
    end
end

local function plate(k)
    local board = k:at(0.13,2.45,0,90)
    octagon(board,0.476,0,white)
    octagon(board,0.435,0.007,red)
    octagon(k:at(0.11,2.45,0,-90),0.476,0,steel)
    if k.detail>1 then return end
    for s=-1,1,2 do
        board:box(0,s*0.26,-0.05,0.37,0.065,0.081,steel)
        Paint.face(board,0,s*0.28,0.013,0.031,0.031,white)
    end
end

-- Five Points has a lamp on each approach. The park side streets only need a short post.
function Stop.draw(k,short)
    if short then
        k:post(0,0.12,0,0.056,2.57,steel)
    else
        k:post(0,0.12,0,0.19,0.51,iron,0.156,10)
        k:post(0,0.63,0,0.097,5.48,iron,0.069,8)
        k:post(0,0.61,0,0.158,0.06,steel)
        k:rod(0,5.87,0,-0.73,6.42,2.38,0.065,iron,8)
        k:rod(0,5.18,0,-0.58,6.27,1.84,0.041,steel,6)
        k:box(-0.74,6.41,2.49,0.47,0.18,1.06,iron)
        k:box(-0.74,6.31,2.49,0.39,0.054,0.94,0x18ffdd9b)
        if k.detail<2 then
            k:box(0.109,1.84,0,0.045,0.234,0.76,white)
            k:box(0.134,1.84,0,0.012,0.2,0.726,red)
        end
    end
    plate(k)
end

function Stop.label(fonts,p)
    local x,z,yaw = p.x+0.15*p.c,p.z-0.15*p.s,p.yaw+math.pi/2
    fonts.bold:sign("STOP",x,2.45,z,0.186,yaw,white,0.02)
    if p.stop then fonts.bold:sign("ALL WAY",x,1.84,z,0.111,yaw,white,0.02) end
end

return Stop
