local P = require("games.linden.klint.motors.highside.palette")
local M = require("games.linden.scenery.materials")
local Machine = require("games.linden.klint.motors.highside.machine")
local signet = require("games.linden.klint.motors.highside.signet")
local Walls = {}
local height = 1.3

-- Painted lower wall with the orange line of the office front. The wall stands at local Z 0.
function Walls.dado(k,w)
    k:box(0,height/2,0.015,w,height,0.03,M.plaster+0x2b383f)
    k:box(0,height+0.03,0.017,w,0.06,0.034,P.paint)
    k:box(0,0.06,0.022,w,0.12,0.044,P.black)
end

-- The house sign, painted large on the bricks.
function Walls.mural(k)
    signet(k,1.9,P.orange,M.iron+0xe9e0cc)
end

-- Spare wheels hang from a rail above the lower wall.
function Walls.wheels(k,count)
    local w = count*0.78
    k:box(0,0.02,0.05,w,0.07,0.1,P.iron)
    for i=1,count do
        local x = (i-(count+1)/2)*0.78
        k:rod(x,0.02,0.05,x,0.02,0.24,0.014,P.chrome,8)
        Machine.wheel(k,x,-0.2,0.17,90,i%2==1)
    end
end

-- Compressor: a lying tank on wheels, the pump on top, a gauge and the coiled hose.
function Walls.compressor(k)
    k:rod(-0.48,0.42,0,0.48,0.42,0,0.24,P.orange,20)
    for s=-1,1,2 do
        k:tube(s*0.48,0.42,0,s*0.56,0.42,0,0.24,0.13,20,P.orange)
        k:rod(-0.38,0.11,s*0.22,-0.3,0.11,s*0.22,0.11,P.rubber,16)
        k:rod(s*0.3,0.24,0,s*0.3,0.02,s*0.1,0.02,P.iron,6)
    end
    k:box(0,0.68,0,0.72,0.03,0.3,P.iron)
    k:bevel(0.2,0.84,0,0.22,0.28,0.26,P.iron,0.02)
    k:rod(-0.3,0.84,0,-0.02,0.84,0,0.11,P.slate,16)
    k:rod(0.34,0.84,0,0.38,0.84,0,0.17,P.black,20)
    if k.detail>0 then return end
    for i=0,5 do k:box(0.2,0.76+i*0.035,0,0.25,0.01,0.29,P.steel) end
    k:rod(-0.18,0.62,0.18,-0.18,0.62,0.235,0.045,P.cream,14)
    k:rod(-0.18,0.62,0.235,-0.165,0.645,0.237,0.004,0xc43a2b,4)
    for i=0,4 do k:loop(0.62+i*0.008,0.3+i*0.02,0.12,0.15,0.15,0.011,P.ink,true,18) end
end

return Walls
