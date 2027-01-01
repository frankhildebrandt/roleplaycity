local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local drape = require("games.linden.klint.clubs.velvet")
local Walls = {}
local gold,plaster = M.lacquer+0xc59b5d,M.plaster+0x2f5c52
local black,mesh = M.lacquer+0x221f23,0x141619
local silver,facet,shade = M.glass+0x4b6158,M.glass+0xa9b8a6,M.glass+0x2b3d37
local bulb = 0x01ffd9a0
-- Pilasters stand between the shells, the pictures and the mirrors of each side wall.
local pilasters = {[-1]={-1.1,-5.3,-6.95,-11.05,-12.75,-16.6},[1]={-1.1,-5.3,-7.05,-10.95,-12.75,-16.85}}
local mirrors = {{-1,-6.125},{1,-6.175},{-1,-11.9},{1,-11.85}}
local speakers = {{-1,-5.3},{1,-5.3},{-1,-12.75},{1,-12.75}}

-- Flutes run between a plain base on the panelling and a stepped gilt capital.
local function pilaster(k)
    k:box(0,2.27,0.05,0.36,2.36,0.1,plaster)
    k:bevel(0,3.37,0.07,0.46,0.16,0.14,gold,0.02,0.012)
    k:bevel(0,1.16,0.065,0.42,0.14,0.13,plaster,0.016,0.01)
    if k.detail>0 then return end
    for i=-2,2 do k:box(i*0.064,2.27,0.103,0.026,1.9,0.008,M.plaster+0x173a34) end
    for i=-2,2 do k:tri(i*0.064-0.03,3.14,0.108,i*0.064+0.03,3.14,0.108,i*0.064,3.27,0.118,gold) end
    k:box(0,3.1,0.104,0.36,0.022,0.012,gold)
end

-- Foxed glass in a stepped frame. The two sconces light a guest from both sides.
local function mirror(k)
    k:box(0,2.14,0.012,1.02,1.72,0.024,gold)
    k:box(0,2.14,0.026,0.9,1.6,0.006,silver)
    if k.detail>0 then return end
    for s=-1,1,2 do
        k:box(s*0.41,2.14,0.03,0.07,1.6,0.004,s<0 and facet or shade)
        k:box(0,2.14+s*0.76,0.03,0.75,0.07,0.004,s>0 and facet or shade)
    end
    for s=-1,1,2 do
        k:box(s*0.47,2.14,0.032,0.035,1.66,0.03,black)
        k:box(0,2.14+s*0.82,0.032,0.97,0.035,0.03,black)
        for t=-1,1,2 do k:box(s*0.36,2.14+t*0.71,0.031,0.17,0.012,0.006,gold,0) end
    end
    for i=-2,2 do k:rod(0,3,0.03,i*0.13,3.2-math.abs(i)*0.045,0.03,0.012,gold,6) end
    k:box(0,1.22,0.07,0.9,0.03,0.14,black)
    k:post(-0.27,1.235,0.08,0.035,0.11,bulb,0.03,12)
    for i,c in ipairs({0x8a3b32,0xd9b072,0x6b7f4a}) do k:ball(0.2+i*0.045,1.33+i%2*0.05,0.075,0.032,c) end
    k:post(0.29,1.235,0.075,0.03,0.09,gold,0.045,12)
end

-- Gilt bead and recessed panel fill the wall between two pilasters.
local function moulding(k,w)
    for s=-1,1,2 do
        k:box(s*w/2,2.24,0.01,0.022,1.84,0.02,gold)
        k:box(0,2.24+s*0.92,0.01,w+0.022,0.022,0.02,gold)
    end
end

-- Compact cabinets in lacquer and brass hang on the pilasters and turn towards the dance floor.
local function speaker(k,turn)
    k:box(0,2.72,0.13,0.05,0.05,0.14,black)
    local f = k:at(0,2.72,0.32,turn)
    f:bevel(0,0,0,0.3,0.52,0.28,black,0.03,0.02,true)
    f:box(0,0,0.141,0.25,0.46,0.006,mesh)
    for i,p in ipairs({{-0.09,0.095},{0.13,0.05}}) do
        f:loop(0,p[1],0.147,p[2],p[2],0.008,gold,true,i==1 and 20 or 14)
        f:rod(0,p[1],0.143,0,p[1],0.15,p[2]*0.4,gold,10)
    end
end

-- Velvet swept to the sides softens both shop windows.
local function windows(k)
    local plan = {x=2.06,z=0,outer=2.3,leading=1.05,grip=0.11,hem=0.21,top=2.84,tie=1.25,floor=0.03,cloth=2.3}
    for s=-1,1,2 do
        local f = k:at(s*4.62,0,-0.36,180)
        f:rod(-2.35,2.87,0,2.35,2.87,0,0.022,gold,8)
        for t=-1,1,2 do
            f:ball(t*2.36,2.87,0,0.045,gold)
            drape.tied(f,t,plan,0x8d5f27)
            f:post(t*plan.x,1.22,0,0.125,0.05,gold,nil,12)
        end
        drape(f,0,2.68,0.17,4.66,0.42,0.03,22,0x1d5146,M.velvet)
    end
end

-- Turning heels leave fine arcs in the wax, most of them near the middle of the dance floor.
local function scuffs(k)
    for i=1,22 do
        local a,r = i*2.4,0.5+i*37%25*0.1
        local x,z,step = r*math.cos(a),-9+r*math.sin(a),0.16
        local points = {}
        for j=0,3 do
            points[#points+1] = x+0.11*math.cos(a+j*step*4)
            points[#points+1] = z+0.11*math.sin(a+j*step*4)
        end
        Paint.stroke(k,0.0265+i*0.0001,0.006,i%3==0 and 0x4a2c20 or 0xb08258,points)
    end
end

function Walls.draw(k)
    for s=-1,1,2 do
        for _,z in ipairs(pilasters[s]) do pilaster(k:at(s*6.998,0,z,-s*90)) end
    end
    for _,m in ipairs(mirrors) do mirror(k:at(m[1]*6.998,0,m[2],-m[1]*90)) end
    if k.detail>0 then return end
    for _,p in ipairs(speakers) do
        speaker(k:at(p[1]*6.9,0,p[2],-p[1]*90),p[1]*(p[2]> -9 and 1 or -1)*32)
    end
    for s=-1,1,2 do
        k:box(s*6.985,3.45,-9,0.03,0.03,17.9,gold)
        moulding(k:at(s*6.998,0,-3.2,-s*90),3.66)
        moulding(k:at(s*6.998,0,s<0 and -14.67 or -14.8,-s*90),s<0 and 3.3 or 3.56)
        moulding(k:at(s*6.998,0,-9,-s*90),s<0 and 3.56 or 3.36)
    end
    windows(k)
    scuffs(k)
end

return Walls
