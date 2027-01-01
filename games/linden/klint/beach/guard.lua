-- The lifeguard looks out to sea from a white timber chair. Local +Z faces the water.
local M = require("games.linden.scenery.materials")
local C = require("games.linden.scenery.traces.palette")
local white, red, board = M.planks+0xe9e4d6, M.lacquer+0xc23a2c, M.lacquer+0xe5b53c
-- Collision parts are {x, z, width, depth, height, bottom}.
local Guard = {parts={{0,0,1.5,1.7,3,-0.3},{1.5,0.2,0.5,0.5,0.9,0}}}

local function ring(k,x,y,z)
    for i = 0,7 do
        local a,b = i*math.pi/4,(i+1)*math.pi/4
        k:rod(x+0.3*math.cos(a),y+0.3*math.sin(a),z,x+0.3*math.cos(b),y+0.3*math.sin(b),z,0.07,i%2 == 0 and red or C.cream,5)
    end
end

function Guard.draw(k)
    for s = -1,1,2 do
        k:rod(s*0.72,-0.3,0.78,s*0.5,1.75,0.4,0.055,white,4)
        k:rod(s*0.72,-0.3,-0.8,s*0.5,2.75,-0.42,0.055,white,4)
        k:box(s*0.56,2.05,0,0.08,0.06,0.9,white)
    end
    k:box(0,1.72,0,1.2,0.07,0.95,white)
    k:box(0,2.38,-0.42,1.1,0.55,0.05,white,0)
    if k.detail > 2 then return end
    for i = 1,4 do
        local t = (i*0.36+0.3)/2.05
        k:box(0,i*0.36,0.78-0.38*t,1.44-0.4*t,0.05,0.09,white)
        k:box(0,i*0.42,-0.72,1.36-0.1*i,0.05,0.05,white)
    end
    k:rod(-0.5,2.7,-0.42,-0.5,4.3,-0.46,0.025,white,4)
    k:tri(-0.5,4.25,-0.46,-0.5,3.75,-0.45,-1.25,4,-0.55,red)
    k:tri(-0.5,4.25,-0.46,-1.25,4,-0.55,-0.5,3.75,-0.45,red)
    k:rod(0.95,0.02,-0.5,0.74,2.05,-0.34,0.09,board,6)
    k:post(1.5,0,0.2,0.24,0.82,M.iron+0x3e5f58,0.26,k.detail == 0 and 12 or 7)
    if k.detail > 1 then return end
    ring(k,0,1.1,0.62)
    k:box(0.2,1.78,0.1,0.5,0.05,0.5,C.coral,12)
end

return Guard
