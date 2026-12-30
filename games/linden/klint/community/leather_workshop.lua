local M = require("games.linden.scenery.materials")
local Goods = require("games.linden.klint.community.leather_goods")
local black,copper,tin = 0x1b1a20,0xc9764a,0xcfd6dd
local ebony,hide = M.lacquer+0x24212a,M.wear+0x8c5231
local Workshop = {}

-- Rolled hides lie on four brackets above the bench.
local function rolls(k)
    for s=-1,1,2 do
        k:box(s*0.85,1.92,0.04,0.05,0.9,0.08,black)
        for row=0,1 do
            k:box(s*0.85,1.55+row*0.5,0.24,0.05,0.04,0.44,black)
            k:box(s*0.85,1.6+row*0.5,0.45,0.05,0.12,0.03,black)
        end
    end
    for i=0,5 do
        local row,column = math.floor(i/3),i%3
        local r = 0.06+(i*2%3)*0.006
        local y,z,half = 1.57+row*0.5+r,0.13+column*0.14,1.02+(i%2)*0.1
        k:rod(-half,y,z,half,y,z,r,i%3==1 and hide or Goods.cloth(i),12)
        k:rod(-half-0.03,y,z,half+0.03,y,z,0.02,0xb99b74,8)
    end
end

-- Punch pliers: two crossed handles, a jaw and the wheel with its hollow punches.
local function punch(k)
    for s=-1,1,2 do
        k:cord(0.011,black,{s*0.045,0.012,0.19,s*0.034,0.012,0.08,-s*0.008,0.014,0})
        k:rod(-s*0.008,0.014,0,-s*0.014,0.016,-0.075,0.01,tin,6)
    end
    k:post(0,0.012,-0.075,0.031,0.014,copper,0.031,12)
    for i=0,5 do
        local a = i*math.pi/3
        k:rod(0.028*math.cos(a),0.019,-0.075+0.028*math.sin(a),0.043*math.cos(a),0.019,-0.075+0.043*math.sin(a),0.004,tin)
    end
end

-- The seat, thread and tools stay within reach of the cutting mat.
function Workshop.bench(k)
    k:bevel(0,0.85,0.4,2.6,0.09,0.76,ebony,0.015)
    k:box(0,0.26,0.4,2.4,0.05,0.6,ebony)
    for s=-1,1,2 do
        for t=-1,1,2 do k:box(s*1.2,0.405,0.4+t*0.31,0.09,0.81,0.09,black) end
    end
    rolls(k)
    if k.detail>0 then return end
    k:box(-0.1,0.899,0.42,0.95,0.008,0.56,0x2f4a48)
    k:box(-0.24,0.908,0.42,0.5,0.01,0.3,hide,8)
    punch(k:at(0.24,0.903,0.44,-28))
    for i=0,2 do
        k:post(0.62+i*0.12,0.895,0.2,0.036,0.09,i==1 and copper or tin,0.036,10)
        k:rod(-0.72+i*0.09,0.91,0.32,-0.7+i*0.09,0.91,0.46,0.013,0xa9713f,6)
        k:rod(-0.7+i*0.09,0.91,0.46,-0.69+i*0.09,0.91,0.56,0.004,tin)
    end
    for i=0,3 do k:rod(-0.75+i*0.5,0.36,0.4,-0.45+i*0.5,0.36,0.4,0.075,Goods.cloth(i),10) end
end

function Workshop.stool(k)
    k:post(0,0.56,0,0.17,0.05,hide,0.18,16)
    for i=0,2 do
        local a = i*2*math.pi/3
        k:rod(0.1*math.cos(a),0.56,0.1*math.sin(a),0.2*math.cos(a),0,0.2*math.sin(a),0.017,black,6)
    end
    k:loop(0,0.24,0,0.158,0.158,0.009,copper,false,16)
end

-- Two leather panels are laced together inside an upright black frame.
function Workshop.frame(k)
    for s=-1,1,2 do
        k:box(s*0.52,0.84,0,0.07,1.6,0.07,ebony)
        k:box(s*0.52,0.04,0,0.09,0.08,0.62,ebony)
        k:box(s*0.27,1.02,0,0.36,0.88,0.014,M.wear+0x5c3524)
        for i=0,4 do k:rod(s*0.44,0.66+i*0.18,0,s*0.49,0.66+i*0.18,0,0.006,copper) end
    end
    k:box(0,1.6,0,1.1,0.07,0.07,ebony)
    k:box(0,0.36,0,1,0.07,0.05,ebony)
    if k.detail>0 then return end
    for i=0,8 do
        local y = 0.63+i*0.095
        for s=-1,1,2 do
            k:loop(s*0.115,y,0.01,0.011,0.011,0.004,tin,true,8)
            if i<8 then k:rod(s*0.115,y,0.016,-s*0.115,y+0.095,0.016,0.005,copper) end
        end
    end
end

return Workshop
