local Material = require("games.linden.scenery.materials")
local Bed = require("games.linden.scenery.dives.bed")
local Bell = {}
local iron, oak = Material.iron+0x663c28, Material.bark+0x705038
local stone = Material.palette(Material.rock, {0x85867c,0x959387,0xaba58e,0x696e69})
local bronze, green, polished = 0x996c31, 0x30947e, 0xe7ad53
local z = -5.05

Bell.solids = {{0,z,2.1,2.1,3.55}, {-2.15,z,1.05,1.4,3.82}, {2.15,z,1.05,1.4,3.14},
    {3.53,-3.85,1.4,1.4,0.98}, {-4.33,-2.16,1.46,1.3,1.42}}

local function masonry(k,x,levels)
    k:box(x,0.13,z, 1.57,0.43,1.87, stone[2])
    for i=1,levels do
        for sign=-1,1,2 do
            local w = 0.54+sign*0.16*(-1)^i
            k:box(x+sign*(0.555-w/2),0.17+0.34*i,z, w,0.329,1.35, stone[(i+sign)%4+1])
        end
    end
    k:box(x,0.42+0.34*levels,z, 1.28,0.18,1.56, stone[3])
    k:box(x,0.57+0.34*levels,z, 1.22,0.12,1.49, stone[4])
end

local function casting(k)
    local profile = {{0.79,1.07},{0.92,1.14,bronze},{1.04,1.07,polished},{1.10,1.00,bronze},
        {1.19,0.95,green},{1.27,0.94,bronze},{1.36,0.87,green},{1.92,0.685,green},
        {2.34,0.625,green},{2.39,0.65,bronze},{2.49,0.65,polished},{2.54,0.59,bronze},
        {2.67,0.53,green},{2.77,0.31,green},{2.79,0.08,bronze}}
    for i=2,#profile do
        local y,r,color = unpack(profile[i])
        k:tube(0,profile[i-1][1],z, 0,y,z, profile[i-1][2],r,k.detail==0 and 24 or 12,color)
    end
    k:tube(0,0.78,z, 0,0.795,z, 0.947,0.947,16, 0x2a2923)
    k:tube(0,0.79,z, -0.08,0.31,z+0.06, 0.061,0.074,8, iron)
    k:tube(-0.08,0.54,z+0.06, -0.09,0.29,z+0.07, 0.17,0.125,10, bronze)
    for sign=-1,1,2 do
        k:tube(sign*0.22,2.7,z, sign*0.22,3.08,z, 0.085,0.065,8, bronze)
        k:box(sign*0.22,3.01,z, 0.093,0.39,0.46, iron)
    end
    if k.detail > 0 then return end
    for i=1,24 do
        local a = i*math.pi/12
        local x,v = math.sin(a),math.cos(a)
        k:tube(x*0.74,1.84,z+v*0.74, x*0.65,2.21,z+v*0.65, 0.037,0.019,5, i%3==0 and polished or 0x519982)
    end
    k:tube(0,1.84,z+0.69, 0,1.84,z+0.802, 0.216,0.223,12, bronze)
    k:tube(0,1.84,z+0.793, 0,1.84,z+0.817, 0.186,0.176,12, green)
    k:box(0,1.84,z+0.83, 0.044,0.255,0.032, polished)
    k:box(0,1.89,z+0.83, 0.177,0.042,0.033, polished)
end

-- The broken east pier still holds the iron axle. Its rope hangs loose down the side.
function Bell.draw(k)
    masonry(k,-2.15,9)
    masonry(k,2.15,7)
    k:box(0,3.03,z, 4.93,0.31,0.43, oak)
    k:tube(-2.87,3.03,z, 2.98,3.03,z, 0.11,0.11,8, iron)
    k:tube(-2.56,3.46,z+0.15, -1.84,4.27,z+0.07, 0.15,0.084,6, oak)
    k:tube(2.78,3.03,z, 2.93,3.03,z, 0.54,0.54,12, oak)
    k:tube(2.92,3.04,z+0.52, 3.37,1.65,z+0.66, 0.045,0.045,6, 0xc89859)
    k:tube(3.37,1.65,z+0.66, 3.73,0.78,z+1.24, 0.045,0.045,6, 0xc89859)
    casting(k)
    for i=1,15 do
        local x = (-1)^i*(3.46+0.44*(i%4))
        local v = -6.4 + (i*2.7)%7
        Bed.rock(k,x,v,1.66,0.6+i%4*0.26,1.42,i)
        Bed.kelp(k,x+0.67,0,v+0.25,1.02+i%3*0.48,i)
    end
    if k.detail > 0 then return end
    for i=1,8 do
        local x = (-1)^i * (1.42+0.34*i)
        k:box(x,0.11,-3.44+i*0.47, 0.87,0.39,0.51, stone[i%4+1])
        Bed.mussels(k,x,0.29,-3.44+i*0.47,i)
    end
end

return Bell
