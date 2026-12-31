local C = require("games.linden.scenery.traces.palette")
local Paint = require("games.linden.scenery.traces.paint")
local Parts = require("games.linden.scenery.traces.parts")
local Coffee = require("games.linden.scenery.traces.models.coffee")
local Seat = require("games.linden.seats")
local teal, brass, glow = 0x174d51, 0xe9a64a, 0x18ffca70
local fruit = {C.coral, C.yellow, C.rose, C.mint}

local function drink(k, tint)
    k:post(0,0,0, 0.053,0.169,tint,0.079,6)
    k:post(0,0.166,0, 0.082,0.017,C.cream,0.082,6)
    k:rod(0,0.164,0, 0.076,0.313,0, 0.009,C.teal)
    k:rod(-0.066,0.188,-0.018, -0.066,0.188,0.012, 0.053,C.yellow,7)
end

-- Recess the service side. Staff can walk from either end to all three stations.
local function counter(k)
    k:box(0,0.482,0, 16.8,1.016,0.782,teal)
    k:box(0,1.053,0, 16.92,0.128,1.025,C.pine)
    k:box(0,0.182,0.39, 16.83,0.303,0.102,C.oak)
    k:box(0,0.889,0.411, 16.86,0.054,0.071,glow)
    if k.detail == 2 then return end
    for i = -10, 10 do
        Paint.face(k,i*0.794,0.583,0.4, 0.348,0.34,i%2 == 0 and brass or C.mint,45)
        Paint.face(k,i*0.794,0.583,0.408, 0.196,0.196,teal,45)
    end
    if k.detail > 0 then return end
    for i = -1, 1 do
        local station = k:at(i*5.42,1.117,0)
        Parts.tray(station,-0.811,0,0, 0.773,0.076,0.409,C.wood)
        for j = -1, 1 do drink(station:at(-0.811+j*0.233,0.023,0),fruit[(i+j)%4+1]) end
        station:post(0.47,0,0, 0.132,0.159,C.iron,0.185)
        for j = 0, 3 do station:ball(0.47+0.11*math.cos(j*2.39),0.17,0.093*math.sin(j*2.39),0.079,fruit[j+1]) end
        Coffee.kassenbon(station:at(0.96,0,0.171))
        station:post(1.427,0,0, 0.093,0.25,glow)
        station:post(1.427,0.25,0, 0.114,0.066,brass,0.033)
    end
end

-- The shelves are shallow. A painted silhouette replaces each bottle at middle distance.
local function bottle(k, x, y, tint)
    if k.detail == 0 then
        k:post(x,y,0.11, 0.056,0.185,tint,0.048,5)
        k:post(x,y+0.185,0.11, 0.024,0.103,tint,0.017,4)
        Paint.face(k,x,y+0.092,0.169, 0.093,0.068,C.cream)
    else
        Paint.face(k,x,y+0.099,0.115, 0.114,0.198,tint)
        Paint.face(k,x,y+0.243,0.115, 0.05,0.09,tint)
    end
end

-- The six small menus on the back of the shelves are painted directly on the wood.
local function menu(k)
    Paint.face(k,0,0.343,0.005, 0.342,0.686,C.oak)
    Paint.face(k,0,0.343,0.007, 0.303,0.629,0x35463d)
    Paint.face(k,0,0.577,0.01, 0.201,0.034,C.yellow)
    for i = 1, 4 do
        Paint.face(k,-0.037,0.56-i*0.106,0.01, 0.121+i%2*0.044,0.02,C.cream)
        Paint.face(k,0.096,0.56-i*0.106,0.01, 0.049,0.018,C.paper)
    end
end

local function shelves(k)
    k:box(0,1.075,-0.134, 3.32,2.212,0.176,teal)
    k:box(0,0.453,0, 3.35,0.952,0.594,C.wood)
    k:box(0,2.244,0, 3.59,0.148,0.713,C.wood)
    if k.detail > 1 then return end
    for i = 1, 3 do
        local h = 0.508+i*0.43
        k:box(0,h,0.114, 3.35,0.081,0.379,C.pine)
        for j = -3, 3 do bottle(k,j*0.397,h+0.041,fruit[(i*3+j)%4+1]) end
    end
    for s = -1, 1, 2 do
        k:box(1.61*s,1.532,0.142, 0.076,1.311,0.285,C.wood)
        if k.detail == 0 then menu(k:at(s*1.14,1.21,-0.23,180)) end
    end
end

local function nameboard(k)
    k:box(0,2.865,0, 5.18,0.816,0.161,teal)
    for s = -1, 1, 2 do
        k:box(0,2.865+s*0.36,0.094, 5.139,0.054,0.043,brass)
        k:rod(2.49*s,2.851,0, 3.19*s,2.851,0, 0.066,C.rope)
        if k.detail < 2 then k:ball(2.282*s,2.865,0.114,0.108,glow) end
    end
end

local function tableSet(k, item)
    local seat = Seat.chairOffset
    k:post(0,-0.03,0, 0.38,0.831,C.oak,0.302,8)
    k:post(0,0.798,0, 0.49,0.072,C.pine,0.49,10)
    for s = -1, 1, 2 do
        local x = seat*s
        k:post(x,0,0,0.183,0.391,0x87512e,0.147,7)
        k:bevel(x,0.434,0,0.495,0.089,0.472,fruit[item.seed%4+1],0.027)
        if k.detail<2 then
            for _,y in ipairs({0.041,0.331}) do
                k:post(x,y,0,0.195-0.092*y,0.036,C.iron,nil,7)
            end
        end
        if k.detail == 0 then drink(k:at(s*0.256,0.87,0),fruit[(item.seed+s)%4+1]) end
    end
    if k.detail < 2 then
        for s = -1, 1, 2 do k:post(0,0.412+0.284*s,0, 0.365-s*0.026,0.058,C.iron,nil,8) end
    end
end

return {
    models = {
        summer_sails = require("games.linden.places.summer.segel"),
        summer_counter = {16.92,1.025,1.117, draw = counter},
        summer_shelf = {3.35,0.594,2.32, draw = shelves, light = {2.092,1.007,5.67}},
        summer_barname = {parts = {}, draw = nameboard, sign = {2.865,0.127,0.557}, light = {2.426,0,6.6}},
        summer_barrel = {2.29,1,1.03, draw = tableSet, seat = Seat.chairOffset, table = true},
    },
    place = function(put)
        put("summer_sails",0,-8.51)
        put("summer_barname",0,-4.65,0,"BUNTES LEE")
        put("summer_counter",0,-8.03)
        for i = -1, 1 do put("summer_shelf",i*5.64,-11.16) end
        for side = -1, 1, 2 do
            put("summer_barrel",side*2.48,-2.88)
            put("summer_barrel",side*6.67,-2.88)
            put("box",side*9.51,-2.61)
        end
    end,
}
