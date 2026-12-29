local M = require("games.linden.scenery.materials")
local Fixtures = require("games.linden.places.cape.fixtures")
local Pad = require("games.linden.places.cape.helipad")
local dispatch = require("games.linden.places.cape.dispatch")
local red, ink, white = M.iron+0xbd3c27, 0x233d49, 0xfff0cc
local timber, deck = M.planks+0xc78d58, M.concrete+0x9b9e93

local function canopy(k)
    k:box(-1.32,4.49,-0.1, 14.92,0.294,12.76,M.roof+0x384651,0,-0.116)
    k:box(-1.32,5.134,6.21, 14.94,0.388,0.21,red)
    if k.detail == 3 then return end
    for s = -1, 1, 2 do
        local x = -1.32+s*6.765
        k:tri(x,3.718,3.78, x,3.718,-5.45, x,4.881,3.78,red)
        k:tri(x,3.718,-5.45, x,3.718,3.78, x,4.881,3.78,red)
        k:box(x,4.231,-0.73, 0.274,0.31,9.24,ink,0,-0.116)
        k:box(x,4.721,3.91, 0.338,0.304,4.61,timber,0,-0.116)
        k:tube(x,2.669,3.746, x,4.95,6.031, 0.137,0.137,4,timber)
    end
    if k.detail > 1 then return end
    for i = 0, 5 do
        k:box(-6.92+i*2.236,4.878,4.872, 0.124,0.215,2.637,timber,0,-0.116)
    end
    for _, x in ipairs({-4.91,0.15,3.83}) do
        k:box(x,4.732,5.436, 1.77,0.112,0.241,0x18fff2dc)
    end
    k:box(-1.32,5.282,6.332, 14.9,0.074,0.072,white)
end

local function facade(k)
    k:box(-1.32,-0.128,0.354, 13.824,0.284,11.882,deck)
    k:box(-1.32,3.895,3.833, 13.85,0.92,0.118,red)
    for s = -1, 1, 2 do k:box(s*2.23,1.753,3.839, 0.239,3.52,0.32,ink) end
    k:panel(-5.09,1.975,3.83,4.91,1.719,M.lit+0x4e7586)
    if k.detail >= 2 then return end
    k:box(5.623,1.06,-0.83, 0.074,0.194,9.23,white)
    k:box(-8.069,2.19,-0.761, 0.377,1.641,5.92,timber)
    for i = -1, 1 do
        k:box(-8.069,2.19,-0.761+1.904*i, 0.41,1.338,1.776,M.lit+0x4e7586)
    end
    Fixtures.board(k,0,3.877,3.964, 6.69,0.793,ink,white)
    k:box(-5.09,1.975,3.864, 4.99,1.834,0.174,ink)
    for i = -1, 1 do k:box(-5.09+i*1.602,1.98,3.981, 1.51,1.645,0.074,M.lit+0x4e7586) end
    k:box(-5.09,1.042,3.993, 5.211,0.141,0.31,white)
    k:box(3.92,1.8,3.871, 2.67,2.79,0.17,red)
    Fixtures.ring(k,3.92,1.87,3.983, 1.001,1.099,24,white,true)
    k:tri(3.117,1.493,3.989, 4.339,1.493,3.989, 3.747,2.579,3.989,white)
    k:tri(3.768,1.493,3.996, 4.779,1.493,3.996, 4.318,2.218,3.996,white)
    k:box(0,-0.066,7.672, 4.351,0.168,2.88,deck)
    for s = -1, 1, 2 do
        k:box(s*1.886,0.023,4.98, 0.108,0.019,7.92,0xffd661)
        k:box(s*2.232,3.22,4.056, 0.177,0.282,0.17,0x18ffb347)
    end
    if k.detail == 0 then
        for i = 0, 4 do
            k:box(-5.09,0.15+i*0.171,3.827, 5.78,0.058,0.103,0x9f4b2f)
        end
    end
end

local function draw(k)
    Pad.draw(k)
    canopy(k)
    if k.detail == 3 then
        k:box(-1.32,1.557,-0.82, 13.75,4.69,9.24,red)
        return
    end
    facade(k)
    if k.detail < 2 then
        dispatch(k)
        for _, x in ipairs({-4.57,2.04}) do
            k:box(x,3.621,-0.2, 2.16,0.134,0.22,0x18fff0c1)
            for s = -1, 1, 2 do k:box(x+s*0.976,3.957,-0.2, 0.045,0.594,0.051,ink) end
        end
    end
end

return function(site)
    site:box(-1.32,1.837,-5.392, 13.8,3.958,0.329,timber)
    site:box(-5.11,1.683,3.621, 6.159,3.511,0.332,timber)
    site:box(3.75,1.683,3.621, 3.376,3.511,0.332,timber)
    site:box(-1.32,4.094,3.621, 13.8,1.397,0.332,red)
    for s = -1, 1, 2 do
        site:box(-1.32+s*6.765,1.796,-0.826, 0.32,3.914,9.25,red)
        site:bench(-4.57,s*1.71,-s,timber,ink)
    end
    for i = -2, 2 do
        site:box(-1.32,4.49+i*0.293,i*2.53-0.1, 14.92,0.49,2.53)
    end
    site:box(3.34,0.557,0.52, 0.93,1.13,2.48)
    site:box(2.222,1.179,-4.58, 4.259,2.38,0.925)
    site:box(-4.57,0.414,0, 2.56,0.838,1.057)
    Pad.install(site)
    site:sign("BERGWACHT   GRATWIND",0,3.89,4.08,0.454,white)
    site:sign("SUCHGEBIET  NORD",-4.24,2.69,-4.929,0.226,white)
    site:light(0.15,4.414,5.436, 8.67,0xffe6c6,1.53,true)
    site:light(-4.57,3.34,-0.2, 6.77,0xffd89e,1.13)
    site:light(2.04,3.34,-0.2, 6.6,0xe4f6ff,0.95)
    return draw
end
