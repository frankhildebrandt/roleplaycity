local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Court = {width = 20, depth = 34, top = 0.022}
local iron, rust = M.iron+0x343e3b, M.iron+0x823822
local chalk, key = M.chalk+0xe2dabc, M.asphalt+0x864939
local rubber = M.wear+0x383735
local sin, cos, pi, abs = math.sin, math.cos, math.pi, math.abs

function Court.populate(cell, x, z)
    for side = -1, 1, 2 do
        cell.solids[#cell.solids+1] = {x=x, z=z+side*16.5, w=19.9, d=0.11, h=3.12}
        cell.solids[#cell.solids+1] = {x=x, z=z+side*15.3, w=0.26, d=0.26, h=3.6}
    end
end

-- Spend the hidden faces of the painted lines on close-up sole marks.
local function marking(k, x, y, z, w, h, d, color)
    if k.detail == 0 then return Paint.sheet(k,x,y+h/2,z,w,d,color) end
    k:box(x,y,z,w,h,d,color)
end

-- A pivot leaves a short curve and a thinner trace from the edge of the sole.
local function pivot(k, x, y, z, angle)
    local sole = k:at(x,y,z,angle)
    Paint.stroke(sole,0,0.043,rubber,{-0.16,0.06, -0.064,0.012, 0.055,0, 0.15,0.021})
    Paint.sheet(sole,-0.081,0,0.09,0.124,0.016,rubber,21)
end

-- Sweep the paint as a flat band so the running surface stays continuous.
local function arc(k, z, radius, angle)
    local y = 0.038
    for i = 1, 36 do
        local a, b = angle*((i-1)/18-1), angle*(i/18-1)
        local u, v, s, t = sin(a), -cos(a), sin(b), -cos(b)
        local r = radius+0.08
        k:tri(r*u,y,z+r*v, radius*u,y,z+radius*v, r*s,y,z+r*t, chalk)
        k:tri(r*s,y,z+r*t, radius*u,y,z+radius*v, radius*s,y,z+radius*t, chalk)
    end
end

local function hoop(k)
    k:post(0,0,15.3, 0.13,3.54,iron,0.10)
    k:rod(0,3.46,15.3,0,3.46,12.85, 0.093,iron)
    k:rod(0,2.4,15.3,0,3.46,13.43, 0.074,iron)
    k:box(0,3.45,12.8, 1.8,1.05,0.09,M.wear+0xc9c5b2)
    if k.detail > 1 then return end
    for s = -1, 1, 2 do
        k:box(0,3.28+s*0.215,12.75, 0.62,0.05,0.018,rust)
        k:box(s*0.285,3.28,12.75, 0.05,0.44,0.018,rust)
    end
    k:box(0,3.045,12.66, 0.18,0.064,0.22,rust)
    k:loop(0,3.05,12.35, 0.226,0.226,0.021,0xc3572f,false,16)
    if k.detail > 0 then return end
    for i = 1, 12 do
        local a = i*pi/6
        for s = -1, 1, 2 do
            local b = a+s*0.78
            k:rod(0.225*sin(a),3.05,12.35+0.225*cos(a), 0.13*sin(b),2.68,12.35+0.13*cos(b), 0.006,0xb7b9af)
        end
    end
end

local function backstop(k)
    for i = -3, 3 do k:post(i*3.3,0,16.5, 0.057,3.15,iron) end
    for _, y in ipairs({0.18, 3.08}) do k:box(0,y,16.5, 19.8,0.073,0.068,iron) end
    if k.detail > 0 then return end
    for i = -63, 63 do
        local a, b = math.max(-9.9,i*0.18-1.45), math.min(9.9,i*0.18+1.45)
        for side = -1, 1, 2 do
            k:rod(a,1.63+side*(a-i*0.18),16.5, b,1.63+side*(b-i*0.18),16.5, 0.008,iron,3)
        end
    end
end

-- Runs have rubbed the paint in front of both hoops. A forgotten ball and a bottle lie at the fence.
local function worn(k)
    for side = -1, 1, 2 do
        for i = 1, 7 do
            local x, z = ((i*5)%7-3)*0.62, side*(8.9+(i*3)%7*0.52)
            Paint.spot(k,x,0.036,z, 0.42+i%3*0.13,0.3+i%2*0.14,M.asphalt+(abs(x) < 2.3 and 0x7e4a3d or 0x47635f),
                {1,0.86,1.08,0.94,0.79,0.9,1.04,0.83,0.96,0.88,1.05})
        end
    end
    k:ball(-7.9,0.145,15.9,0.12,0xb8622b)
    k:post(8.6,0.022,15.7, 0.033,0.19,0x6f9db0,0.03,8)
end

function Court.draw(k)
    k:box(0,0,0, Court.width,2*Court.top,Court.depth,M.asphalt+0x425754)
    k:box(0,0.017,0, 15,0.016,28,M.asphalt+0x416363)
    if k.detail == 3 then return end
    if k.detail == 0 then worn(k) end
    marking(k,0,0.03,0, 15,0.008,0.08,chalk)
    arc(k,0,1.76,pi)
    for i = 0, 1 do
        local endline = k:at(0,0,0,180*i)
        marking(endline,0,0.032,14, 15,0.006,0.08,chalk)
        marking(endline,7.5,0.03,0, 0.08,0.006,28,chalk)
        marking(endline,0,0.027,11.1, 4.9,0.006,5.8,key)
        marking(endline,0,0.032,8.2, 4.9,0.006,0.08,chalk)
        for side = -1, 1, 2 do
            marking(endline,side*2.45,0.031,11.1, 0.08,0.006,5.8,chalk)
            marking(endline,side*6.66,0.031,12.6, 0.08,0.006,2.8,chalk)
        end
        if k.detail == 0 then
            local side = 1-2*i
            pivot(endline,0.22*side,0.028,7.97,14*side)
            pivot(endline,-0.25*side,0.028,7.74,-32*side)
            pivot(endline,1.26*side,0.033,12.08-0.27*side,59*side)
        end
        arc(endline,8.2,1.76,pi)
        arc(endline,12.35,6.71,1.40)
        backstop(endline)
        hoop(endline)
    end
end

return Court
