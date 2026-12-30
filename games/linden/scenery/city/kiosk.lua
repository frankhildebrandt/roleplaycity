local stores = require("games.linden.brands.stores")
local C = require("games.linden.scenery.traces.palette")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Posters = require("games.linden.scenery.traces.models.posters")
local Coffee = require("games.linden.scenery.traces.models.coffee")
local Stains = require("games.linden.scenery.corners.props").stains
local roof, edge, gold = M.roof+0x557366, 0x254244, 0xe7b364
local colors = {0x225d5a, 0x2b5266, 0x843d35, 0x4b6a44}
local papers = {Posters.regattaplakat, Posters.fischwoche, Posters.kinobogen, Posters.flohmarkt}

local function snacks(k, kind)
    if kind == "popcorn" then
        k:post(0,0,0, 0.106,0.245,C.red,0.144,10)
        k:post(0,0.231,0, 0.154,0.029,C.cream,0.154,10)
        Paint.face(k,0,0.145,0.134, 0.137,0.056,C.cream)
        k:oval(0,0.268,0, 0.134,0.09,0.132,6,C.paper)
        for i = 1, 8 do
            k:oval(0.083*math.cos(i*2.39),0.28+i%3*0.017,0.093*math.sin(i*2.39),
                0.057,0.053,0.054,4,i%2 == 0 and C.cream or C.yellow)
        end
    elseif kind == "fishbar" then
        k:box(0,0.013,0, 0.46,0.026,0.309,C.cream)
        k:oval(0,0.056,0, 0.169,0.055,0.098,8,0xbd7538)
        k:oval(0,0.097,0, 0.174,0.026,0.127,5,0x759843)
        k:oval(0,0.128,0, 0.191,0.034,0.074,6,C.tin)
        k:oval(0,0.173,0, 0.157,0.069,0.095,7,0xeaab5c)
    else
        Coffee.zeitung(k)
    end
end

local function display(k, x, y, i, kind)
    if kind == "popcorn" then
        k:oval(x,y+0.151,-0.084, 0.121,0.135,0.084,6,i%2 == 0 and C.red or C.ochre)
        k:box(x,y+0.267,-0.07, 0.193,0.031,0.058,C.cream)
    elseif kind == "fishbar" then
        k:oval(x,y+0.135,-0.084, 0.114,0.109,0.106,6,i%2 == 0 and C.moss or C.coral)
        k:box(x,y+0.245,-0.084, 0.154,0.034,0.124,C.navy)
    else
        k:oval(x,y+0.112,-0.084, 0.136,0.098,0.117,6,i%2 == 0 and 0xcf7733 or 0xdb913a)
        k:box(x,y+0.194,-0.07, 0.108,0.028,0.037,C.cream,17)
    end
end

-- Tins, packets and baked rolls fill the shelves behind the serving hatch.
local function shelves(k, item)
    k:box(0,1.708,-0.28, 3.08,1.4,0.07,0x523a30)
    for row = 1, 3 do
        local y = 0.978 + row*0.32
        k:box(0,y,-0.121, 3.05,0.05,0.316,C.wood)
        if k.detail == 0 then
            for i = 1, 8 do
                local x = i*0.182 - 1.436
                local tint = colors[(item.seed+i*3+row)%#colors+1]
                k:box(x,y+0.151,-0.05, 0.162,0.25,0.174,tint)
                Paint.face(k,x,y+0.186,0.041, 0.115,0.033,C.cream)
            end
            for i = 1, 4 do display(k, i*0.313+0.032, y, i, item.kind) end
        end
    end
    k:box(0,2.23,0.32, 2.67,0.065,0.094,0x18ffdda4)
    if k.detail ~= 0 then return end
    k:box(-0.88,1.191,1.02, 0.35,0.187,0.32,edge)
    k:box(-0.88,1.34,0.914, 0.321,0.201,0.072,0x326161)
    Paint.face(k,-0.88,1.35,0.953, 0.264,0.115,0x017eb89d)
    snacks(k:at(0.984,1.106,1.042),item.kind)
    Coffee.pappbecher(k:at(0.39,1.106,1.082))
end

local function awning(k, paint)
    for i = -5, 5 do
        local x = i*0.326
        local cloth = i%2 == 1 and C.cream or paint
        local u, v = x-0.163, x+0.163
        k:tri(u,2.668,0.978, u,2.44,1.77, v,2.44,1.77,cloth)
        k:tri(u,2.668,0.978, v,2.44,1.77, v,2.668,0.978,cloth)
        k:tri(u,2.668,0.978, v,2.668,0.978, v,2.44,1.77,cloth)
        k:tri(u,2.668,0.978, v,2.44,1.77, u,2.44,1.77,cloth)
        k:hem(2.44, function() k:box(x,2.361,1.77, 0.326,0.159,0.055,cloth) end)
    end
    for s = -1, 1, 2 do
        k:rod(s*1.72,2.109,1.03, s*1.72,2.439,1.747, 0.026,gold)
    end
end

-- A low copper hip roof and an enamel fascia make the kiosk legible at distance.
return function(k, item)
    local brand = stores[item.title]
    local paint = brand and brand.paint or colors[item.seed%#colors+1]
    local edge = brand and brand.paint or edge
    local gold = brand and brand.accent or gold
    k:box(0,0.47,0, 3.61,1.1,2.01,paint)
    k:box(0,1.68,-0.944, 3.61,1.35,0.143,C.oak)
    for s = -1, 1, 2 do
        k:box(s*1.657,1.73,0, 0.298,1.467,2.01,paint)
        k:box(s*1.713,1.75,1.026, 0.114,1.39,0.121,gold)
    end
    k:box(0,1.052,0.78, 3.64,0.108,1.018,C.wood)
    k:box(0,2.566,0, 3.74,0.55,2.148,paint)
    k:box(0,2.907,0, 4.276,0.17,2.59,edge)
    k:box(0,3.239,0, 2.21,0.551,1.055,roof)
    k:box(0,2.839,1.246, 4.05,0.654,0.166,edge)
    for s = -1, 1, 2 do
        local x, z = 2.14*s, 1.304*s
        k:tri(-x,2.987,z, x,2.987,z, 1.11*s,3.51,0.53*s,roof)
        k:tri(-x,2.987,z, 1.11*s,3.51,0.53*s, -1.11*s,3.51,0.53*s,roof)
        k:tri(x,2.987,z, x,2.987,-z, 1.11*s,3.51,-0.53*s,roof)
        k:tri(x,2.987,z, 1.11*s,3.51,-0.53*s, 1.11*s,3.51,0.53*s,roof)
    end
    if k.detail > 1 then return end
    awning(k, paint)
    shelves(k, item)
    k:box(0,0.097,0, 3.69,0.297,2.173,C.stone)
    for s = -1, 1, 2 do
        k:box(0,2.84+s*0.275,1.33, 3.981,0.027,0.024,gold)
        k:box(0,0.622+s*0.291,1.016, 3.498,0.059,0.047,gold)
    end
    if k.detail ~= 0 then return end
    for i = -5, 5 do k:box(i*0.31,0.629,1.011, 0.034,0.543,0.025,edge) end
    Stains(k,0,0.912,1.045,3.25,8,item.kind == "fishbar" and 0x365353 or 0x795442)
    for i = 1, 4 do
        papers[i](k:at((i-2.5)*0.672,1.14+i%3*0.073,-1.016,180))
    end
    Posters.wochenkarte(k:at(1.808,1.224,0.441,90))
    Posters.abrisszettel(k:at(-1.808,1.367,0.236,-90))
end
