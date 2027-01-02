local Hatch = require("games.linden.places.summer.hatch")
local Obstacles = require("games.linden.places.summer.hindernisse")
local C = require("games.linden.scenery.traces.palette")
local Paint = require("games.linden.scenery.traces.paint")
local Cloth = require("games.linden.places.summer.cloth")
local jade, orange, cream = 0x125446, 0xea562f, 0xffefc6
local balls = {0xef7042,0xffcb43,0x64cca2,0xfeeee1,0xf09795}

local function kiosk(k)
    Hatch.draw(k,jade,cream)
    k:box(0,2.892,0, 3.63,0.649,2.56,jade)
    k:box(0,3.252,0, 3.928,0.119,2.892,orange)
    k:post(0,3.298,0, 0.043,1.614,C.wood)
    Cloth.pennant(k,0,4.91,0,1.293,0.729,orange)
    if k.detail > 1 then return end
    for i = -5, 5 do
        local x, tint = i*0.343, i%2 == 1 and orange or cream
        Cloth.triangle(k,x-0.171,2.603,1.26, x+0.171,2.603,1.26, x+0.171,2.339,1.959,tint)
        Cloth.triangle(k,x-0.171,2.603,1.26, x+0.171,2.339,1.959, x-0.171,2.339,1.959,tint)
        k:hem(2.339, function()
            Cloth.triangle(k,x-0.171,2.339,1.959, x,2.139,1.959, x+0.171,2.339,1.959,tint)
        end)
    end
    if k.detail > 0 then return end
    for i = 1, 5 do
        k:ball(i*0.143-1.11,1.152,1, 0.071,balls[i])
        k:box(0.617,1.082+0.009*i,1, 0.456,0.009,0.268,C.cream)
        Paint.sheet(k,0.448+i*0.058,1.134,1, 0.008,0.214,jade)
    end
    k:rod(0.942,1.113,1.019,1.226,1.113,0.988,0.012,orange)
end

local function putters(k)
    k:box(0,0.132,0, 1.419,0.288,0.428,C.wood)
    k:box(0,0.681,-0.14, 1.389,1.106,0.127,jade)
    if k.detail == 2 then return end
    for i = 1, 5 do
        local x = (i-3)*0.251
        k:post(x,0.276,0.029, 0.024,0.972,C.zinc,nil,4)
        k:post(x,1.067,0.029, 0.047,0.223,balls[i],nil,5)
        k:box(x+0.063,0.319,0.029, 0.198,0.083,0.116,C.iron)
    end
    if k.detail == 0 then k:box(0,0.883,0.087, 1.392,0.073,0.11,C.pine) end
end

local function tee(k)
    k:box(0,0.597,0, 0.119,1.231,0.116,C.oak)
    k:box(0,1.043,0, 0.598,0.514,0.128,jade)
    k:box(0,1.312,0, 0.719,0.067,0.206,orange)
end

-- The felt and ball are scenery. Visitors can enter at the tee and walk between the kerbs.
local function lane(k, item)
    local tint = balls[item.seed%#balls+1]
    k:box(0,-0.01,0, 2.48,0.074,8.38,0x268358)
    for s = -1, 1, 2 do k:box(s*1.193,0.058,0, 0.126,0.171,8.4,cream) end
    k:box(0,0.058,-4.132, 2.26,0.171,0.136,cream)
    k:post(0,0.038,-3.264, 0.029,1.366,cream,nil,4)
    Cloth.pennant(k,0,1.416,-3.264,0.559,0.298,orange)
    if k.detail == 2 then return end
    k:post(0,0.027,-3.264, 0.138,0.012,C.coal,nil,9)
    Paint.sheet(k,0,0.035,3.53,1.327,0.574,0x96bf60)
    k:ball(0,0.093,3.53,0.059,tint)
    if k.detail == 0 then
        for i = 0, 4 do
            Paint.sheet(k,0,0.033,1.322+i*0.348,0.033,0.169,cream)
            for s = -1, 1, 2 do Paint.sheet(k,s*1.193,0.147,i*1.65-3.3,0.129,0.186,orange) end
        end
    end
end

local lanes = {"summer_gate","summer_loop","summer_mill","summer_cutter","summer_beacon"}
return {
    models = {
        summer_kiosk = {parts = Hatch.parts, draw = kiosk, sign = {2.89,1.312,0.429}, light = {2.23,1.35,5.7}},
        summer_putters = {1.42,0.43,1.3, draw = putters},
        summer_tee = {0.549,0.174,1.35, draw = tee, sign = {1.043,0.09,0.35}},
        summer_lane = {draw = lane, parts = {
            {0.126,8.4,0.144, x=-1.193}, {0.126,8.4,0.144, x=1.193},
            {2.26,0.136,0.144, z=-4.132}, {0.069,0.069,1.407, z=-3.264},
        }},
        summer_gate = {1.98,1.18,2.41, draw = Obstacles.gate},
        summer_loop = {1.088,1.93,1.94, draw = Obstacles.loop},
        summer_mill = {1.76,1.94,3.6, draw = Obstacles.mill},
        summer_cutter = {1.834,1.834,2.28, draw = Obstacles.cutter},
        summer_beacon = {1.268,1.268,3.54, draw = Obstacles.beacon, light = {2.89,0.558,6.1}},
    },
    place = function(put)
        put("summer_kiosk",-5.51,-3.93,0,"BOJENBOGEN")
        put("summer_putters",-2.752,-3.72)
        put("bench",4.18,-4.635)
        put("bench",7.36,-4.635)
        put("lantern",8.43,-2.14)
        put("lantern",-10.56,-10.93,90)
        for i, hazard in ipairs(lanes) do
            local x = (i-3)*4.06
            put("summer_tee",x-1.193,-8.591,0,tostring(i))
            put("summer_lane",x,-13.21)
            put(hazard,x,-13.21)
        end
    end,
}
