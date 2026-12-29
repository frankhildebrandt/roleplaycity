local Material = require("games.linden.scenery.materials")
local Bed = require("games.linden.scenery.dives.bed")
local Wreck = {}
local iron, lichen = Material.iron+0x804835, 0x497654
local planks = Material.palette(Material.planks, {0x845234,0xb5804c,0x563e32,0xad6d43,0x305953})
local z, deck = -5.15, 1.21
local hull = {{-6.2,1.08},{-4.9,1.68},{-1.6,1.87},{1.6,1.87},{4.25,1.62},{5.67,1.04},{6.77,0.07}}

Wreck.solids = {
    {-0.41,z,10.36,3.54,deck}, {5.4,z,1.64,1.8,1.47}, {-3.4,z,2.38,2.65,3.44},
    {-0.2,z-1.46,10.3,0.23,2.31}, {-3.81,z+1.53,3.42,0.19,2.14}, {3.57,z+1.56,2.72,0.21,2.11},
    {-3.93,-1.37,1.67,1.44,0.97}, {-5.91,z,0.71,2.34,1.38}, {-4.32,z-0.4,0.76,0.62,4.61},
    {4.7,z-0.34,0.51,0.55,3.87},
}

-- Change the beam and sheer at each rib. Missing boards expose the frames of the opened bow.
local function shell(k)
    for i=2,#hull do
        local x,a = unpack(hull[i-1])
        local u,b = unpack(hull[i])
        local rise = 0.044*math.max(0,i-4)
        local strips = math.ceil((u-x)/0.31)
        for j=1,strips do
            local t = (j-0.5)/strips
            local r = a + (b-a)*t
            if i < 6 or j%3 ~= 0 then
                k:box(x+(u-x)*t,deck-0.07+rise,z, (u-x)/strips-0.009,0.137,r*1.94,planks[1+j%2])
            end
        end
        for sign=-1,1,2 do
            for j=0,5 do
                local y = 0.12+j*0.22
                local f = sign*(0.78+j*0.042)
                if sign < 0 or i ~= 4 or j < 3 then
                    Bed.beam(k,x,y,z+f*a, u,y+rise,z+f*b, 0.133,0.209, j>3 and planks[5] or planks[(i+j)%3+1])
                end
            end
            for j=0,2 do
                local t = j/3
                local p,r = x+(u-x)*t, sign*(a+(b-a)*t)
                k:tube(p,-0.05,z+0.74*r, p,1.4+rise,z+1.02*r, 0.087,0.061,5, planks[3])
            end
        end
    end
    k:box(-6.19,0.68,z, 0.16,1.37,2.28, planks[4])
    Bed.beam(k,6.17,-0.18,z, 6.96,1.67,z, 0.2,0.24, planks[3])
end

local function wheelhouse(k)
    local x = -3.48
    k:box(x,1.69,z, 2.45,0.95,2.55, planks[5])
    k:box(x,2.17,z, 2.57,0.14,2.68, planks[2])
    k:box(x,3.31,z, 2.76,0.18,2.88, planks[3])
    k:box(x,3.416,z, 2.87,0.057,2.96, iron)
    for side=-1,1,2 do
        for i=-1,1 do k:box(x+i*1.14,2.73,z+side*1.18, 0.13,1.07,0.13, planks[2]) end
    end
    k:tube(x+0.22,2.18,z+0.25, x+0.47,2.69,z+0.59, 0.11,0.08,7, iron)
    for i=0,9 do
        local a,b = i*math.pi/5,(i+1)*math.pi/5
        local u,y = x+0.47+0.34*math.cos(a),2.69+0.34*math.sin(a)
        k:tube(x+0.47,2.69,z+0.59, u,y,z+0.59, 0.02,0.026,5, planks[2])
        k:tube(u,y,z+0.59, x+0.47+0.34*math.cos(b),2.69+0.34*math.sin(b),z+0.59, 0.035,0.035,5, iron)
    end
    k:tube(x-0.54,3.41,z-0.27, x-0.96,4.49,z-0.48, 0.25,0.245,9, iron)
    k:tube(x-0.96,4.49,z-0.48, x-1.01,4.61,z-0.51, 0.31,0.31,9, planks[3])
    k:lifeRing(x-0.27,1.75,z+1.35)
end

local function fence(k,x,u,v)
    for j=0,3 do
        k:box(x+(u-x)*j/3,1.72,v, 0.122,1.24,0.13, planks[3])
        if j<3 then k:box((x+u)/2,1.51+j*0.365,v, u-x,0.128,0.105,planks[4]) end
    end
end

function Wreck.draw(k)
    shell(k)
    wheelhouse(k)
    fence(k,-5.7,-2.36,z+1.53)
    fence(k,2.18,4.78,z+1.57)
    fence(k,-1.94,4.19,z-1.54)
    for i=1,3 do
        Bed.beam(k,2.21,1.16+i*0.33,z+1.56, 1.64,0.61+i*0.33,z+3.38, 0.128,0.126, planks[2])
    end
    k:tube(1.63,0.78,z+3.39, 1.63,1.72,z+3.39, 0.086,0.086,4, planks[3])
    Bed.beam(k,2.21,1.91,z+1.56, 1.64,0.91,z+3.38, 0.137,0.105, planks[3])
    if k.detail > 0 then return end
    for i=1,9 do
        local x = -4.95+i*1.02
        Bed.kelp(k,x,-0.05,z+2.06,0.5+0.7*math.sin(i*2.7)^2,i)
        Bed.mussels(k,x,deck,z-1.18,i)
    end
    for i=1,3 do
        local x = -4.45+i*0.42
        k:tube(x,0,-1.31, x+0.17,0.79,-1.43, 0.43,0.43,9, planks[1])
        k:tube(x+0.11,0.55,-1.4, x+0.13,0.65,-1.41, 0.45,0.45,9, iron)
        Bed.kelp(k,x+0.1,0.69,-1.38,0.56,i)
    end
    k:tube(4.4,1.32,z, 4.9,3.83,z-0.62, 0.1,0.08,6, planks[1])
    k:tube(4.9,3.81,z-0.62, 5.24,4.1,z-0.68, 0.088,0.019,5, lichen)
    k:tube(4.9,3.71,z-0.62, 6.49,1.49,z, 0.027,0.026,4, iron)
end

return Wreck
