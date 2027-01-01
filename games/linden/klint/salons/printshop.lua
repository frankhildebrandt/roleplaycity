local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local iron,steel,oak = M.iron+0x2c3134,M.iron+0xaab2b5,M.planks+0x6d4a33
local copper,brass,paper = 0xb96a3c,0xc79a52,0xefe4cd
local Printshop = {}

local function legs(k,w,h,d)
    for s=-1,1,2 do for t=-1,1,2 do k:box(s*(w/2-0.05),h/2,t*(d/2-0.05),0.07,h,0.07,oak) end end
end

-- The bed runs between two rollers. A star wheel on the right turns the upper one.
function Printshop.press(k)
    for s=-1,1,2 do
        k:bevel(s*0.46,0.62,0,0.09,1.24,0.34,iron,0.02)
        k:box(s*0.46,0.04,0,0.13,0.08,0.86,iron)
        k:post(s*0.46,1.24,0,0.022,0.16,steel,nil,8)
        k:box(s*0.46,1.4,0,0.16,0.03,0.04,brass)
        k:rod(-0.42,0.34,s*0.7,0.42,0.34,s*0.7,0.03,iron,6)
        for t=-1,1,2 do k:rod(t*0.42,0,s*0.78,t*0.42,0.82,s*0.7,0.03,iron,6) end
    end
    k:rod(-0.42,0.98,0,0.42,0.98,0,0.115,steel,20)
    k:rod(-0.42,0.76,0,0.42,0.76,0,0.07,steel,16)
    k:box(0,0.855,0.12,0.78,0.03,1.66,M.planks+0xa57b52)
    k:box(0,0.885,0.18,0.72,0.022,1.2,M.wear+0xc9bda6)
    k:box(0,0.873,0.72,0.34,0.008,0.28,copper)
    for i=0,5 do
        local a = i*math.pi/3
        k:rod(0.58,0.98,0,0.58,0.98+0.48*math.sin(a),0.48*math.cos(a),0.018,steel,6)
        k:rod(0.58,0.98+0.44*math.sin(a),0.44*math.cos(a),0.58,0.98+0.54*math.sin(a),0.54*math.cos(a),0.026,oak,8)
    end
    k:rod(0.4,0.98,0,0.63,0.98,0,0.045,iron,10)
end

-- Flat drawers keep the paper. Rolls and today's prints lie on top.
function Printshop.planChest(k)
    k:box(0,0.44,0,1.8,0.8,0.76,oak)
    k:box(0,0.02,0,1.7,0.04,0.66,iron)
    k:box(0,0.86,0,1.88,0.04,0.82,M.planks+0x8d6844)
    for i=0,5 do
        k:box(0,0.12+i*0.128,0.385,1.72,0.112,0.014,M.planks+0x7b5539)
        for s=-1,1,2 do k:box(s*0.5,0.12+i*0.128,0.4,0.13,0.02,0.02,brass) end
    end
    for i=0,5 do k:box(-0.5+i%2*0.008,0.884+i*0.004,0.03,0.62,0.004,0.46,paper,i*3-7) end
    for i=0,3 do k:rod(0.3,0.92+math.floor(i/3)*0.07,-0.2+i%3*0.085,0.84,0.92+math.floor(i/3)*0.07,-0.18+i%3*0.085,0.04,i==1 and 0xb89e78 or paper,10) end
end

-- Ink, rollers and a wiped copper plate are left from the morning edition.
function Printshop.inkBench(k)
    legs(k,1.9,0.84,0.72)
    k:box(0,0.86,0,1.9,0.05,0.74,M.planks+0x8d6844)
    k:box(0,0.3,0,1.76,0.03,0.6,oak)
    k:box(-0.45,0.895,0.06,0.62,0.02,0.44,0xd9dedb)
    Paint.spot(k,-0.5,0.907,0.05,0.16,0.1,0x1d1c20,{1,0.8,1.1,0.9,1.05,0.75,0.95})
    k:rod(-0.35,0.94,0.14,-0.13,0.94,0.06,0.034,0x2b2a2c,12)
    k:rod(-0.24,0.94,0.1,-0.19,0.95,0.26,0.012,oak,6)
    k:box(0.2,0.89,0.1,0.3,0.008,0.24,copper,11)
    for i=0,4 do
        k:post(0.5+i*0.11,0.885,-0.2+i%2*0.05,0.045,0.09,({0x24262a,0x7a2b2b,0x2f5268,0xc79a52,0x24262a})[i+1],nil,12)
    end
    k:bevel(0.62,0.905,0.16,0.26,0.05,0.18,0xc9bda6,0.02)
    for i=0,7 do k:box(-0.5,0.32+i*0.012,0,0.66,0.01,0.46,paper,i*5%7-3) end
    for i=0,2 do k:post(0.3+i*0.24,0.315,0,0.09,0.2,({0x6d7a80,0x8a3b2e,0x50606a})[i+1],nil,12) end
end

-- Damp sheets hang between two hooks. The cord sags under them.
function Printshop.line(k,width,count,sheet)
    local function y(x) return -0.16*(1-(2*x/width)^2) end
    local points = {}
    for i=0,12 do
        local x = (i/12-0.5)*width
        points[#points+1],points[#points+2],points[#points+3] = x,y(x),0
    end
    k:cord(0.005,0x8b7b62,points)
    for i=0,count-1 do
        local x = ((i+0.5)/count-0.5)*width*0.94
        local h = k:at(x,y(x)-0.25,0,i*5%9-4)
        h:box(0,0,-0.002,0.36,0.48,0.003,paper)
        sheet(h,i)
        for s=-1,1,2 do h:box(s*0.12,0.24,0,0.014,0.06,0.022,M.planks+0xb08a5a) end
    end
end

return Printshop
