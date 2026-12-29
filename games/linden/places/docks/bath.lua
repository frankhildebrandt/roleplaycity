local C = require("games.linden.scenery.traces.palette")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Bath = {}
local slate, tile = M.concrete+0x3e5557, 0x6bb2ad

function Bath.build(site)
    site:box(-5.71,0.65,-5.43, 1.67,1.3,1.57)
    site:box(-5.71,4.52,-5.43, 0.79,6.98,0.79,M.brick+0x884331)
    site:box(-4.22,0.26,-5.36, 0.69,0.52,0.69)
    site:light(-5.48,1.43,-4.81, 4.7,0xff7832,1.43)
    for s = -1, 1, 2 do
        site:box(8+s*2.12,-0.318,-2, 0.24,1,8.44,slate,1)
        site:box(8+s*1.35,0.07,2.1, 1.31,0.19,0.2,slate,1)
        site:box(8+s*0.68,0.47,1.96, 0.11,1.04,1.46)
    end
    site:box(8,-0.32,-6.11, 4,1,0.22,slate,1)
    site:box(8,1.09,-7.21, 6.42,2.18,0.16,C.oak,2)
    site:box(11.04,1.095,-3.94, 0.15,2.19,6.41,C.wood,2)
    site:light(8,0.28,-2.49, 5.9,0x68d6e5,1.23)
    site:label("TAUCHBAD  ·  12 °C",8,1.69,-6.93, 0.33,C.cream)
end

-- A perforated stone cage, a wood scoop and the sand timer mark the hot end of the room.
function Bath.heater(k)
    k:box(0,0.6,0, 1.54,1.2,1.48,slate)
    k:box(0,0.49,0.763, 0.96,0.66,0.058,C.coal)
    k:box(0,0.49,0.804, 0.74,0.47,0.041,0x18ff752c)
    k:post(1.49,0.035,0.07, 0.26,0.451,C.wood,0.32,10)
    if k.detail > 0 then return end
    for i = -2, 2 do
        k:box(i*0.15,0.49,0.833, 0.03,0.48,0.035,C.coal)
        for j = -2, 2 do
            k:oval(i*0.283,1.209+(i+2*j)%3*0.04,j*0.249, 0.148,0.143,0.16,5,
                   (i+j)%3 == 2 and 0x727978 or 0x41494b)
        end
    end
    for i = 0, 1 do k:post(1.49,0.115+i*0.277,0.07, 0.281+i*0.038,0.047,C.iron) end
    k:post(1.49,0.488,0.07, 0.281,0.012,0x416468)
    k:rod(1.43,0.498,0.08, 1.88,1.038,0.06, 0.036,C.pine)
    k:loop(1.49,0.45,0.07, 0.358,0.338,0.02,C.iron,true,8)
    for side = -1, 1, 2 do
        k:box(1.6,1.56+side*0.26,-1.69, 0.237,0.053,0.206,C.oak)
        k:tube(1.6,1.56,-1.69, 1.6,1.56+side*0.23,-1.69, 0.02,0.068,7,C.ochre)
    end
    k:rod(2.79,2.08,-1.75, 2.79,2.08,-1.641, 0.332,C.copper,12)
    k:rod(2.79,2.08,-1.64, 2.79,2.08,-1.626, 0.296,C.cream,12)
    for i = -4, 4 do
        local a = i*math.pi/6
        Paint.face(k,2.79+0.228*math.sin(a),2.08+0.228*math.cos(a),-1.621,
                   0.027,0.069,i > 1 and C.red or C.iron,-30*i)
    end
    k:rod(2.79,2.08,-1.613, 2.93,2.22,-1.613, 0.018,C.coal)
end

function Bath.pool(k)
    Paint.sheet(k,0,0.057,0, 4,8,M.glass+0x55beb7)
    for s = -1, 1, 2 do
        Paint.sheet(k,s*2.12,0.188,0, 0.203,8.34,tile)
        k:cord(0.048,C.tin,{s*0.68,0.03,4.63, s*0.68,0.84,4.63, s*0.68,0.99,4.4,
            s*0.68,0.99,3.54, s*0.68,0.83,3.28, s*0.68,-0.44,3.28})
    end
    k:box(0,1.69,-5.01, 4.2,0.57,0.091,slate)
    if k.detail > 0 then return end
    for i = 0, 17 do
        local x = -1.65 + 3.28*((i*0.569)%1)
        local z = -3.76 + 0.423*i
        Paint.stroke(k,0.067,0.028,i%3 == 0 and 0x94dacf or 0x53a7a5,
                     {x-0.284,z, x-0.113,z+0.036, x+0.289,z-0.063})
    end
    for i = -5, 5 do
        k:box(i*0.58,1.097,-5.089, 0.064,2.21,0.064,C.pine)
        for s = -1, 1, 2 do Paint.sheet(k,s*2.12,0.192,i*0.755, 0.21,0.031,C.cream) end
    end
end

return Bath
