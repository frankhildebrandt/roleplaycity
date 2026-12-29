local C = require("games.linden.scenery.traces.palette")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Diner = require("games.linden.places.docks.diner")
local Parking = require("games.linden.places.docks.parking")
local Stop = {distance = 14}
local red, teal, silver = 0xb3312d, 0x297272, 0xb8c3b9
local neon, lemon = 0x18ff5a37, 0x18ffe39c

function Stop.build(site)
    for s = -1, 1, 2 do
        site:box(s*8.74,1.66,0, 0.18,3.32,9.96,teal)
        site:box(s*4.86,1.66,4.87, 7.64,3.32,0.18)
        site:box(s*1.63,1.48,6.52, 0.17,2.96,0.17,silver,2)
    end
    site:box(0,1.66,-4.88, 17.34,3.32,0.2,teal)
    site:box(0,3.39,0, 18.59,0.22,10.64,silver)
    site:box(0,3,5.67, 4.12,0.239,2.35,red)
    site:box(0,4.24,4.87, 10.91,1.45,0.31,red)
    site:box(8.42,3.07,12.58, 0.46,6.14,0.46)
    site:box(8.42,7.13,12.58, 3.84,2.04,3.84)
    site:light(0,2.8,6.64, 6.3,0xffac74,1.1,true)
    site:light(8.42,5.5,12.58, 9.2,0xff9b54,1.17)
    site:label("KOLBEN & KANNE",0,4.24,5.063, 1.08,C.cream)
    for s = -1, 1, 2 do
        local yaw = s == 1 and 0 or 180
        site:label("DINER",8.42,4.78,12.58+s*0.28, 0.83,C.cream,yaw)
        site:label("24 h",8.42,3.42,12.58+s*0.28, 0.86,C.cream,yaw)
    end
    Diner.build(site)
    Parking.build(site)
end

-- Enamel coffee cup and steam trails above the double-sided roadside pylon.
local function pylon(k)
    k:post(0,0,0, 0.221,6.26,teal,0.181)
    k:post(0,5.92,0, 2.03,0.299,red,2.38,12)
    k:post(0,6.21,0, 1.23,1.84,C.cream,1.79,14)
    k:post(0,8.05,0, 1.84,0.165,red,1.84,14)
    k:loop(-1.68,7.18,0, 0.88,0.558,0.212,C.cream,true,9)
    k:box(0,4.78,0, 3.75,1.34,0.48,red)
    k:box(0,3.42,0, 2.46,1.16,0.48,teal)
    if k.detail > 2 then return end
    k:post(0,8.202,0, 1.69,0.023,0x56372b,1.69,14)
    for i = -1, 1 do
        local x = 0.76*i
        k:cord(0.062,lemon,{x,8.21,0, x+0.192,8.84,0, x-0.18,9.53,0, x+0.16,10.45-0.44*math.abs(i),0})
    end
    k:post(0,6.09,0, 2.335,0.069,neon,2.361,12)
end

local function windows(k)
    k:box(0,0.47,0, 7.68,0.94,0.19,teal)
    k:box(0,2.955,0, 7.68,0.74,0.194,silver)
    k:box(0,0.925,0, 7.69,0.116,0.316,C.cream)
    k:box(0,2.77,0.11, 7.69,0.212,0.214,red)
    for i = -2, 2 do k:box(i*1.898,1.787,0, 0.083,1.637,0.135,silver) end
    if k.detail > 1 then return end
    for i = 1, 3 do k:box(0,i*0.204,0.108, 7.59,0.062,0.053,silver) end
    k:box(0,2.77,0.232, 7.63,0.063,0.055,neon)
end

function Stop.draw(k)
    pylon(k:at(8.42,0,12.58))
    Parking.draw(k)
    k:box(0,3.676,0, 17.97,0.38,9.97,teal)
    for side = -1, 1, 2 do
        windows(k:at(side*4.86,0,4.87))
        k:box(side*8.883,1.83,-0.05, 0.136,1.48,8.47,M.glass+0x92b0a9)
        k:box(0,4.24+side*0.644,5.04, 10.76,0.071,0.058,lemon)
    end
    if k.detail > 2 then return end
    Paint.sheet(k,-8,0.018,2, 43.8,32,M.asphalt+0x727978)
    Paint.sheet(k,0,0.032,0, 17.42,9.76,0xf1dfbc)
    k:box(0,3.474,5.328, 18.66,0.116,0.083,neon)
    k:box(0,2.842,6.61, 3.96,0.078,0.104,lemon)
    k:box(0,2.768,4.86, 2.14,0.511,0.21,teal)
    for side = -1, 1, 2 do
        k:box(side*8.98,3.476,0, 0.115,0.118,10.63,neon)
        k:box(side*1.032,1.41,4.88, 0.113,2.82,0.267,red)
        for i = -2, 2 do k:box(side*8.963,1.83,i*2.08, 0.05,1.58,0.106,silver) end
    end
    if k.detail < 2 then Diner.draw(k) end
end

return Stop
