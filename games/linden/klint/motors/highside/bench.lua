local P = require("games.linden.klint.motors.highside.palette")
local Tools = require("games.linden.klint.motors.highside.tools")
local Parts = require("games.linden.scenery.traces.parts")
local Bench = {height=0.92}
local top,depth,module = Bench.height,0.68,1.16

local function handle(k,x,y,w)
    k:box(x,y,depth+0.032,w,0.016,0.012,P.chrome)
    for s=-1,1,2 do k:box(x+s*(w/2-0.02),y,depth+0.016,0.012,0.012,0.03,P.chrome) end
end

-- Shallow drawers for tools on top, deep ones for spares below.
local function drawers(k,x,color)
    local y = 0.11
    for i,h in ipairs({0.22,0.17,0.13,0.11,0.09}) do
        k:bevel(x,y+h/2,depth-0.008,module-0.07,h-0.012,0.022,color,0.005)
        if k.detail==0 then
            handle(k,x,y+h*0.62,i<3 and 0.56 or 0.8)
            k:box(x-0.42,y+h*0.3,depth+0.004,0.1,0.026,0.004,P.cream)
        end
        y = y+h
    end
end

local function doors(k,x,color)
    for s=-1,1,2 do
        k:bevel(x+s*(module-0.06)/4,0.47,depth-0.008,(module-0.09)/2,0.71,0.022,color,0.006)
        if k.detail==0 then
            k:rod(x+s*0.045,0.5,depth+0.03,x+s*0.045,0.72,depth+0.03,0.009,P.chrome,8)
            for i=0,4 do k:box(x+s*0.29,0.25+i*0.03,depth+0.004,0.3,0.01,0.004,P.black) end
        end
    end
end

local function vice(k,x)
    k:post(x,top,0.47,0.09,0.03,P.iron,0.08,14)
    k:box(x,top+0.07,0.45,0.09,0.09,0.2,P.slate)
    for s=0,1 do
        k:box(x,top+0.135,0.48+s*0.11,0.19,0.07,0.035,P.slate)
        k:box(x,top+0.155,0.5+s*0.072,0.17,0.035,0.008,P.chrome)
    end
    k:rod(x,top+0.07,0.54,x,top+0.07,0.7,0.015,P.chrome,10)
    k:rod(x-0.1,top+0.07,0.69,x+0.1,top+0.07,0.69,0.007,P.chrome,8)
    for s=-1,1,2 do k:ball(x+s*0.1,top+0.07,0.69,0.013,P.chrome) end
end

-- Small bins in two rows, tilted towards the mechanic and filled with bolts.
local function bins(k,x)
    for row=0,1 do
        for i=0,4 do
            local u,y = x+(i-2)*0.15,top+0.02+row*0.15
            local color = (i+row)%3==0 and P.ink or 0x35586b
            Parts.tray(k,u,y,0.16,0.135,0.1,0.2,color,0.008)
            for n=0,3 do k:rod(u-0.03+n*0.02,y+0.055+n%2*0.01,0.13,u-0.025+n*0.02,y+0.06,0.2,0.008,n%2==0 and P.steel or P.brass,4) end
        end
        k:box(x,top+0.006+row*0.15,0.15,0.78,0.012,0.24,P.iron)
    end
    for s=-1,1,2 do k:box(x+s*0.39,top+0.15,0.1,0.014,0.3,0.14,P.iron) end
end

local function lamp(k,x)
    k:post(x,top,0.12,0.055,0.02,P.black,0.05,14)
    k:cord(0.009,P.steel,{x,top+0.02,0.12,x-0.13,top+0.34,0.15,x+0.12,top+0.56,0.34})
    k:tube(x+0.12,top+0.58,0.35,x+0.17,top+0.47,0.44,0.03,0.085,12,P.orange)
    k:tube(x+0.165,top+0.481,0.431,x+0.171,top+0.468,0.442,0.074,0.074,12,0x01ffe6b8)
end

-- What lies about after a day of work: cans, a roll of paper, the open manual and a mug.
local function clutter(k)
    for i,color in ipairs({0xc43a2b,0x2f5d73,0xe2b23a,0xe9e0cc}) do
        local x = -0.62+i*0.085
        k:post(x,top,0.16+(i%2)*0.03,0.033,0.17,color,0.033,12)
        k:post(x,top+0.17,0.16+(i%2)*0.03,0.033,0.022,P.chrome,0.014,12)
        k:post(x,top+0.192,0.16+(i%2)*0.03,0.013,0.018,P.black)
    end
    k:post(0.04,top,0.2,0.085,0.22,0xdfe5e4,0.085,16)
    k:post(0.04,top+0.22,0.2,0.022,0.002,0x8a7a62)
    for s=-1,1,2 do
        k:box(-0.3+s*0.11,top+0.012,0.5,0.215,0.018,0.3,0xefe8d6,-6)
        for i=0,5 do k:box(-0.3+s*0.11,top+0.0215,0.4+i*0.035,0.16,0.001,0.009,0x62696c,-6) end
    end
    k:box(-0.17,top+0.0222,0.53,0.14,0.001,0.1,0x9db1b4,-6)
    k:post(0.28,top,0.47,0.042,0.095,P.ink,0.042,14)
    k:post(0.28,top+0.095,0.47,0.036,0.001,0x2a1a12,0.036,12)
    k:loop(0.335,top+0.05,0.47,0.026,0.03,0.006,P.ink,true,10)
end

-- Spanners fall in size from left to right. The 13 is missing, as in every workshop.
local function wall(k,w)
    k:box(0,1.72,0.02,w,1.24,0.04,P.board)
    for s=-1,1,2 do
        k:box(s*w/2,1.72,0.03,0.05,1.3,0.06,P.iron)
        k:box(0,1.72+s*0.635,0.03,w,0.05,0.06,P.iron)
    end
    if k.detail>0 then return end
    local b = k:at(0,0,0.042)
    for i=0,11 do
        local length = 0.36-i*0.019
        Tools.hang(b,"spanner",-w/2+0.24+i*0.115,2.1-length*0.4,length,i==5)
    end
    for i=0,6 do Tools.hang(b,"driver",-w/2+0.24+i*0.1,1.45+(i%2)*0.02,0.3-i*0.015) end
    for i=0,3 do Tools.hang(b,"pliers",-w/2+1.16+i*0.16,1.44,0.25-i*0.02) end
    for i=0,3 do Tools.hang(b,"hammer",-0.95+i*0.22,1.98,0.38-i*0.04) end
    for i=0,5 do Tools.hang(b,"ratchet",0.1+i*0.15,2.0,0.4-i*0.04,i==2) end
    for i=0,2 do Tools.hang(b,"whip",1.2+i*0.2,1.96,0.38) end
    for i=0,4 do Tools.hang(b,"driver",2+i*0.15,2.02,0.4-i*0.03) end
    for i=0,5 do Tools.hang(b,"spanner",-0.95+i*0.14,1.46,0.3-i*0.025) end
    k:rod(w/2-2.06,1.5,0.1,w/2-0.3,1.5,0.1,0.01,P.chrome,8)
    for i=0,13 do
        local r = 0.032-i*0.0013
        k:rod(w/2-1.98+i*0.12,1.5,0.06,w/2-1.98+i*0.12,1.5,0.14,r,P.chrome,10)
        k:rod(w/2-1.98+i*0.12,1.5,0.139,w/2-1.98+i*0.12,1.5,0.142,r*0.62,P.black,6)
    end
end

-- The bench stands against a wall at local Z 0 and is as wide as its cabinets.
function Bench.draw(k,count)
    local w = count*module
    k:box(0,0.05,0.3,w-0.06,0.1,0.52,P.black)
    k:box(0,0.49,0.33,w,0.79,0.66,P.slate)
    for i=1,count do
        local x = (i-(count+1)/2)*module
        if i%3==2 then doors(k,x,P.slate) else drawers(k,x,P.orange) end
    end
    k:bevel(0,top-0.025,0.36,w+0.06,0.05,0.76,P.oak,0.01)
    wall(k:at(0.58,0,0),w-1.5)
    k:box(0.58,2.46,0.13,w-1.6,0.05,0.1,P.iron)
    k:box(0.58,2.43,0.13,w-1.7,0.014,0.07,0x01fff1d8)
    if k.detail>0 then return end
    vice(k,w/2-0.55)
    bins(k,-w/2+0.5)
    lamp(k,w/2-1.3)
    clutter(k)
end

function Bench.width(count)
    return count*module
end

return Bench
