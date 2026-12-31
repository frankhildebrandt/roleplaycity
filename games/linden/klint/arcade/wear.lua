local Paint = require("games.linden.scenery.traces.paint")
local M = require("games.linden.scenery.materials")
local Wear = {bevel = 0.012}
local lift = 0.002

-- Taper both ends of a broken cup print, leaving the steel visible inside.
local function ring(k,r,step,color)
    local ox,oz,ix,iz = r,0,r,0
    for i,width in ipairs({0.005,0.009,0.006,0.003,0.007,0}) do
        local a = math.rad(i*step)
        local c,s = math.cos(a),math.sin(a)
        local x,z = r*c,r*s
        local u,v = (r-width)*c,(r-width)*s
        if i>1 then k:tri(ox,lift,oz,ix,lift,iz,u,lift,v,color) end
        if width>0 then k:tri(ox,lift,oz,u,lift,v,x,lift,z,color) end
        ox,oz,ix,iz = x,z,u,v
    end
end

-- Follow the steel across the bevel and down the lip where the cups change hands.
function Wear.coffee(k)
    ring(k:at(-0.053,0,-0.104,31),0.047,49,0x62422c)
    ring(k:at(0.172,0,-0.035,-96),0.054,42,0x846147)
    local rim,front,y = 0.15-Wear.bevel,0.15+lift,-Wear.bevel
    local polish = M.lacquer+0xaaa99e
    k:tri(-0.14,lift,rim, 0.49,lift,rim, 0.32,lift,rim-0.027,polish)
    k:tri(-0.14,lift,rim, 0.32,lift,rim-0.027, 0.07,lift,rim-0.018,polish)
    k:tri(-0.14,lift,rim, -0.11,y,front, 0.43,y,front,polish)
    k:tri(-0.14,lift,rim, 0.43,y,front, 0.49,lift,rim,polish)
    k:tri(-0.11,y,front, 0.16,y-0.019,front, 0.43,y,front,polish)
    k:tri(0.52,y,front, 0.54,y-0.009,front, 0.63,y,front,polish)
end

-- The two ends of each brass shaving lie on the steel, with a bright fold between them.
local filings = {
    {-0.155,0.064,33}, {-0.166,0.078,-52}, {-0.181,0.049,81},
    {-0.151,0.11,4}, {-0.133,0.121,39}, {-0.117,0.112,-19},
    {-0.132,0.148,68}, {-0.107,0.132,-73}, {-0.069,0.126,12},
}
function Wear.keys(_,_,tray)
    for i,p in ipairs(filings) do
        local brass = M.lacquer+(i%3==0 and 0xf3d68b or 0xd9a749)
        local k = tray:at(p[1],0,p[2],p[3])
        local r,h = 0.003+i%3*0.001,0.0012+i%4*0.0004
        k:tri(-r,0,-0.001, -r,0,0.001, 0,h,0.0015, brass)
        k:tri(-r,0,-0.001, 0,h,0.0015, 0,h,-0.0015, brass)
        k:tri(0,h,-0.0015, 0,h,0.0015, r,0,0.001, brass)
    end
end

-- Rubber streaks break up as the tyre slides towards the customer.
function Wear.tires(k)
    Paint.stroke(k,lift,0.027,0x424443,{0.091,-0.194, 0.155,-0.103, 0.244,-0.036, 0.41,0.027})
    Paint.stroke(k,lift,0.009,0x333735,{0.084,-0.14, 0.136,-0.069, 0.276,0.016})
    Paint.stroke(k,lift,0.013,0x555653,{0.286,-0.047, 0.369,-0.018, 0.49,0.005})
end

-- The folded spine and the printed column leave separate marks as papers slide forward.
function Wear.news(_,paper)
    Paint.spot(paper,-0.174,lift,0.196,0.012,0.061,0x5c5b58,{1,0.58,1.03,0.73,1.21,0.83})
    Paint.sheet(paper,0.086,lift,0.158,0.136,0.007,0x525555,-1)
    Paint.sheet(paper,0.068,lift,0.179,0.119,0.005,0x646560,2)
end

-- Crumbs collect just beyond the grease mark left by the wrapper.
function Wear.deli(_,bread)
    Paint.spot(bread,0.025,lift,0.139,0.064,0.028,0x86724f,{1,0.63,1.06,0.79,1.21,0.75,0.91})
    Paint.sheet(bread,0.104,lift,0.126,0.011,0.008,0xd7ac60,24)
    Paint.sheet(bread,0.093,lift,0.147,0.008,0.005,0xc5984c,-15)
    Paint.sheet(bread,0.124,lift,0.163,0.013,0.007,0xdfba73,49)
end

-- Short lengths of stripped insulation beside the cable drum.
function Wear.radio(_,_,drum)
    Paint.stroke(drum,lift,0.009,0x87372c,{-0.337,0.061, -0.307,0.043, -0.273,0.036})
    Paint.sheet(drum,-0.267,0.003,0.035,0.013,0.004,0xd68d55,11)
    Paint.stroke(drum,lift,0.007,0x353b3b,{-0.292,0.106, -0.261,0.084, -0.249,0.065})
end

-- The box scrapes forward next to a dent from the hammer head.
function Wear.tools(_,box,hammer)
    Paint.sheet(box,0.214,lift,0.235,0.166,0.006,0xbcbeb2,81)
    Paint.sheet(box,0.231,lift,0.201,0.108,0.004,0xa6a598,84)
    Paint.spot(hammer,-0.159,lift,-0.103,0.029,0.023,0x51534f,{1,0.78,1,0.87,1.19,0.97})
    Paint.sheet(hammer,-0.151,0.003,-0.089,0.025,0.005,0xc1bdad,19)
end

local pad = {
    {-0.17,0.135}, {0.17,0.135}, {0.182,0.123}, {0.182,-0.123},
    {0.17,-0.135}, {-0.17,-0.135}, {-0.182,-0.123}, {-0.182,0.123},
}

-- A compressed felt edge meets the worktop between the glasses and the parts tray.
function Wear.watches(k)
    local felt = k:at(0.132,0,-0.238,-5)
    local h,s,edge = 0.003,1.015,0x354238
    for i,p in ipairs(pad) do
        local x,z = p[1],p[2]
        local u,v = unpack(pad[i%#pad+1])
        felt:tri(s*x,0,s*z, s*u,0,s*v, u,h,v, edge)
        felt:tri(s*x,0,s*z, u,h,v, x,h,z, edge)
        if i>1 and i<#pad then
            felt:tri(pad[1][1],h,pad[1][2], x,h,z, u,h,v, M.plaster+0x486454)
        end
    end
    Paint.spot(felt,-0.034,0.004,0.021,0.063,0.078,0x587162,{1,0.92,1.12,0.79,1.07,0.87})
end

return Wear
