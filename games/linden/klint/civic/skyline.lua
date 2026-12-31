local M = require("games.linden.scenery.materials")
local mexico = require("games.linden.klint.quarters.mexico")
local gold,copper,steel = 0xcaa565,M.iron+0x3e7668,M.iron+0x313842
local glass = M.glass+0x39464d
local limestone = M.concrete+0xe2d8c4
local Skyline = {}

-- Recess the upper bays behind the public floors so the entrances read clearly from the street.
local function tower(k,s,w,d,h,rows,bays)
    local cap = 0.36
    k:box(0,(h-cap)/2,0,w,h-cap,d,s.face)
    k:box(0,h-cap/2,0,w+0.52,cap,d+0.52,s.trim)
    for i=0,3 do
        local face = k:at(0,0,0,90*i)
        local width,z = i%2==0 and w or d,(i%2==0 and d or w)/2
        for j=1,rows do
            local y = h*(j-0.5)/rows
            face:box(0,y,z,width-1.6,h/rows*0.57,0.06,glass)
            if k.detail<2 then
                face:box(0,y-h/rows*0.285,z,width-1.24,0.14,0.35,s.stone)
            end
        end
        for j=1,bays-1 do
            face:box((width-1.6)*(j/bays-0.5),h/2,z,0.6,h-2*cap,0.28,s.face)
        end
    end
end

local function clock(k)
    local sides = k.detail<2 and 64 or 28
    k:rod(0,0,0,0,0,0.21,2.52,steel,sides)
    k:rod(0,0,0.21,0,0,0.24,2.28,0x01ffe5ac,sides)
    if k.detail<3 then
        for i=1,12 do
            local x,y = math.sin(i*math.pi/6),math.cos(i*math.pi/6)
            k:rod(x*1.77,y*1.77,0.27,x*2.15,y*2.15,0.27,0.075,steel)
        end
        k:rod(0,0,0.3,-1.19,0.73,0.3,0.12,steel)
        k:rod(0,0,0.32,1.64,1.04,0.32,0.09,steel)
    end
end

function Skyline.hall(k,s)
    local f = k:at(0,0,-s.d/2,180)
    for i=-4,4 do
        if i~=0 then
            local x = i*3.86
            f:box(x,8.85,0.12,0.52,8.71,0.43,s.stone)
            f:box(x,12.95,0.19,0.82,0.38,0.54,gold)
        end
    end
    k:box(0,13.71,0,s.w+0.3,0.53,s.d+0.55,copper)
    tower(k:at(0,13.5,2),s,28,21,12,3,7)
    local bell = k:at(0,13.5,-11)
    tower(bell,s,9,8,24,5,3)
    bell:box(0,27.5,0,9,7,8,s.stone)
    for i=0,3 do
        local side = bell:at(0,27.5,0,i*90)
        clock(side:at(0,0,i%2==0 and 4 or 4.5))
    end
    bell:box(0,31.2,0,10,0.52,9,copper)
    bell:post(0,31.45,0,5.1,7.3,copper,0.65,8)
    bell:post(0,38.75,0,0.18,s.h-52.25,gold,0.034)
    bell:ball(0,39.4,0,0.5,gold)
end

local function scales(k,size)
    k:rod(0,-1.4*size,0,0,1.46*size,0,0.09*size,gold)
    k:rod(-2*size,0.82*size,0,2*size,0.82*size,0,0.087*size,gold)
    k:box(0,-1.38*size,0,1.56*size,0.14*size,0.18*size,gold)
    for side=-1,1,2 do
        local x = 1.65*side*size
        for sign=-1,1,2 do k:rod(x,0.82*size,0,x+sign*0.82*size,-0.46*size,0,0.031*size,gold) end
        k:post(x,-0.79*size,0,0.23*size,0.34*size,gold,0.88*size,16)
    end
end

-- Close the gable on both faces so it also reads from the roofs behind it.
local function pediment(k,s,y,half,rise)
    k:box(0,y+0.36,-0.7,2*half+0.6,0.72,2.3,limestone)
    k:box(0,y+0.74,-0.7,2*half+0.9,0.1,2.5,gold)
    local low,high = y+0.79,y+0.79+rise
    k:tri(-half,low,0.2,half,low,0.2,0,high,0.2,s.trim)
    k:tri(half,low,-1.6,-half,low,-1.6,0,high,-1.6,s.face)
    local length,slope = math.sqrt(half^2+rise^2),math.atan2(rise,half)
    for sign=-1,1,2 do
        for z=-1.6,0.4,0.5 do
            k:rod(sign*(half+0.3),low,z,0,high+0.3*rise/half,z,0.3,limestone)
        end
        for i=1,9 do
            local u = i/10*length
            k:box(sign*(half-u*math.cos(slope)),low+u*math.sin(slope)-0.36,0.27,0.26,0.24,0.16,gold)
        end
    end
end

local function column(k,x,top,sides)
    local stone = limestone
    k:box(x,0.36,0,1.2,0.72,0.72,stone)
    k:post(x,0.72,0,0.5,0.24,stone,0.45,sides)
    k:post(x,0.96,0,0.44,top-1.9,stone,0.37,sides)
    k:post(x,top-0.94,0,0.38,0.3,gold,0.55,sides)
    k:box(x,top-0.32,0,1.24,0.64,0.8,stone)
end

function Skyline.court(k,s)
    local roof = 13.5
    tower(k:at(0,roof,-3),s,30,22,20.5,5,8)
    tower(k:at(0,34,-3),s,20,16,s.h-34,4,5)
    local f = k:at(0,0,s.d/2)
    for sign=-1,1,2 do
        for i=1,4 do column(f,sign*(1.4+i*3.86),roof,k.detail<2 and 20 or 8) end
    end
    f:box(0,roof+0.2,0.2,s.w,0.6,0.9,steel)
    pediment(f:at(0,roof+0.5,0),s,0,12.6,3.7)
    scales(f:at(0,roof+2.9,0.36),0.8)
    if k.detail<2 then
        scales(k:at(1,7,-14.05),0.64)
        scales(k:at(8,11.6,-1.97),0.5)
    end
end

function Skyline.shelter(k,s)
    tower(k:at(0,9,-0.46),s,s.w-0.8,s.d-2,s.h-9,5,5)
    local f = k:at(0,0,s.d/2)
    if k.detail<=1 then
        mexico[s.address](f,s)
        local sun = f:at(0,4.27,0.47)
        for i=0,15 do
            local a = i*math.pi/8
            sun:rod(0.52*math.cos(a),0.52*math.sin(a),0,0.76*math.cos(a),0.76*math.sin(a),0,0.052,gold)
        end
        sun:rod(0,0,-0.23,0,0,0.08,0.48,0xffbb29,24)
    end
    f:box(0,8.69,0.24,s.w,0.36,0.68,s.trim)
    for i=-3,3 do
        local x = i*2.26
        f:box(x,5.23,0.48,1.86,0.36,0.69,0xb64c30)
        f:box(x,5.39,0.48,2,0.076,0.74,0xffcb45)
        if k.detail<2 then
            for j=-2,2 do
                f:ball(x+j*0.33,5.53,0.64,0.22,M.leaves+0x42764b)
                f:ball(x+j*0.33,5.68,0.75,0.099,j%2==0 and 0xec4770 or 0xffc333)
            end
        end
    end
    for side=-1,1,2 do
        local x = side*1.85
        f:box(x,1.53,0.037,0.38,2.98,0.17,s.trim)
        for i=1,8 do f:box(x,i*0.33,0.15,0.19,0.19,0.073,i%2==0 and 0xffba24 or 0xfff1de) end
    end
end

return Skyline
