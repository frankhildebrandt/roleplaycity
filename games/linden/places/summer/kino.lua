local C = require("games.linden.scenery.traces.palette")
local Paint = require("games.linden.scenery.traces.paint")
local Posters = require("games.linden.scenery.traces.models.posters")
local Hatch = require("games.linden.places.summer.hatch")
local red, ink, gold = 0xbb3e39, 0x203546, 0xffc859

local function tickets(k)
    Hatch.draw(k,red,C.cream)
    k:box(0,2.82,0, 3.72,0.49,2.81,red)
    k:box(0,3.11,0, 3.89,0.14,2.96,ink)
    k:box(0,2.82,1.43, 2.25,0.78,0.15,ink)
    if k.detail > 1 then return end
    for s = -1, 1, 2 do
        k:box(0,2.82+s*0.331,1.52, 2.17,0.045,0.042,gold)
        for i = 1, 3 do k:ball(s*(1.053+i*0.221),2.82,1.442,0.078,0x18ffcf75) end
    end
    if k.detail > 0 then return end
    Posters.kinobogen(k:at(-1.689,1.08,0,-90))
    Posters.kinobogen(k:at(1.689,1.08,0,90))
    k:box(-0.81,1.22,0.96, 0.438,0.28,0.31,C.iron)
    k:box(-0.81,1.427,0.91, 0.36,0.175,0.106,ink)
    Paint.face(k,-0.81,1.424,0.969, 0.29,0.115,C.mint)
    for i = 1, 3 do
        local x = i*0.165-0.448
        k:box(x,1.095,1.08, 0.133,0.03,0.216,C.paper)
        Paint.sheet(k,x,1.112,1.103, 0.112,0.032,red)
    end
    for i = 1, 2 do
        local x = 0.522+i*0.32
        k:post(x,1.08,0.997, 0.091,0.248,red,0.132)
        k:post(x,1.285,0.997, 0.128,0.041,C.cream,0.134)
        for j = 1, 8 do
            k:oval(x+math.cos(j*2.39)*0.084,1.35+j%2*0.052,0.997+math.sin(j*2.39)*0.083,
                0.059,0.054,0.055,5,j%2 == 0 and C.cream or gold)
        end
    end
end

local function pair(k)
    for s = -1, 1, 2 do
        local x = 0.502*s
        k:box(x,0.199,0,0.142,0.398,0.298,ink)
        if k.detail<2 then
            k:box(x,0.028,0,0.376,0.056,0.526,ink)
            k:box(x,0.36,0,0.872,0.069,0.167,ink)
        end
        k:bevel(x,0.428,-0.065,0.835,0.105,0.531,red,0.029,0.023,true)
        k:bevel(x,0.782,0.227,0.849,0.685,0.156,red,0.029,0.044,true)
        if k.detail < 2 then
            k:box(x,0.827,0.31, 0.739,0.461,0.037,0x893034)
            k:box(x,1.074,0.307, 0.848,0.045,0.032,gold)
            if k.detail == 0 then Paint.face(k,x,0.974,0.339,0.134,0.056,C.cream) end
        end
    end
    if k.detail == 2 then return end
    for i = -1, 1 do
        k:box(i*0.965,0.473,0, 0.095,0.416,0.116,ink)
        k:bevel(i*0.965,0.691,-0.042,0.125,0.068,0.504,0xc3894d,0.022)
    end
end

local function projector(k)
    k:box(0,0.545,0, 0.91,1.11,0.93,ink)
    k:box(0,1.345,0, 0.554,0.48,0.865,C.iron)
    k:tube(0,1.36,-0.431, 0,1.36,-0.691, 0.122,0.175,8,ink)
    if k.detail > 1 then return end
    k:box(0,1.048,0, 0.93,0.1,0.982,C.oak)
    k:box(0,0.558,0.471, 0.784,0.816,0.032,0x345368)
    k:box(0.269,0.572,0.513, 0.048,0.173,0.071,gold)
    k:box(0,1.345,0.438, 0.433,0.269,0.024,ink)
    for i = -1, 1 do
        k:rod(i*0.134,1.338,0.444, i*0.134,1.338,0.494, 0.042,i == 1 and C.red or C.zinc,6)
        k:box(-0.458,0.62+i*0.082,0, 0.022,0.033,0.578,C.zinc)
    end
    k:rod(0,1.36,-0.68, 0,1.36,-0.699, 0.136,0x18ffe7ac,10)
    for s = -1, 1, 2 do
        k:rod(-0.085,1.814,s*0.293, 0.085,1.814,s*0.293, 0.276,C.zinc,12)
        for i = 0, 4 do
            local y, z = 1.814+math.cos(i*1.257)*0.157, s*0.293+math.sin(i*1.257)*0.157
            k:rod(-0.089,y,z, 0.089,y,z, 0.074,ink,6)
        end
    end
end

return {
    models = {
        summer_screen = {12.28,0.94,7.79, draw = require("games.linden.places.summer.leinwand"), light = {4,2.65,8.2}},
        summer_tickets = {parts = Hatch.parts, draw = tickets, sign = {2.82,1.537,0.44}, light = {2.246,1,5.9}},
        summer_pair = {2.065,0.68,1.13, draw = pair, seat = 0.502},
        summer_projector = {0.931,1.39,2.09, draw = projector},
    },
    place = function(put)
        put("summer_screen",0,-18)
        put("summer_tickets",-4.94,-3.3,0,"Lichtbucht")
        put("summer_projector",3.9,-3.16)
        put("chalk",-2.57,-3.08,0,"20 UHR")
        for s = -1, 1, 2 do
            for i = 0, 3 do put("summer_pair",s*2.04,-6.32-i*2.45) end
            put("lantern",s*6.19,-9.25,180)
        end
    end,
}
