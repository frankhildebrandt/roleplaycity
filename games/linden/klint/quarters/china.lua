local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Patina = require("games.linden.klint.quarters.patina")
local Upper = require("games.linden.klint.quarters.upper")
local pepper = require("games.linden.klint.quarters.pepper")
local wood, bronze = M.planks+0x663425, M.iron+0x42322b
local jade, cinnabar, indigo = M.wear+0x23665c, M.wear+0xa93c29, M.wear+0x29465a
local brass, bamboo, cream = 0xe6b762, M.planks+0xd9a45b, 0xffe7b5

-- Hang the silk shades clear of both the shop canopy and the fire escape.
local function lantern(k,x,silk)
    k:box(x,3.69,0.86,0.09,0.11,1.76,bronze)
    k:rod(x,3.98,0.22,x,3.69,1.33,0.042,bronze)
    local lamp = k:at(x,3.11,1.65)
    if k.detail>0 then
        lamp:box(0,0.39,0,0.055,0.33,0.055,bronze)
        lamp:post(0,-0.31,0,0.285,0.62,silk,0.285,6)
        return
    end
    lamp:post(0,0.36,0,0.023,0.19,bronze)
    lamp:post(0,-0.19,0,0.305,0.38,silk)
    lamp:post(0,-0.34,0,0.17,0.15,silk,0.305)
    lamp:post(0,0.19,0,0.305,0.15,silk,0.17)
    for s=-1,1,2 do lamp:post(0,s*0.34-0.034,0,0.18,0.068,bronze) end
    for i=-1,1 do lamp:post(0,i*0.17,0,0.313,0.017,brass) end
    lamp:post(0,-0.44,0,0.046,0.075,brass)
    lamp:post(0,-0.63,0,0.064,0.2,cinnabar,0.031)
end

-- Fit the transom lattice inside the existing glass, leaving the view below open.
local function lattice(k,w)
    local n = math.floor(w/0.78)
    local step = w/n
    for s=-1,1,2 do
        k:box(0,2.61+s*0.32,0.17,w,0.072,0.09,wood)
        k:box(s*w/2,1.85,0.17,0.075,2.26,0.09,wood)
    end
    for i=1,n do
        local x = (i-(n+1)/2)*step
        for s=-1,1,2 do
            Paint.face(k,x+s*0.145,2.61,0.19,0.042,0.34,brass)
            local reach = k.detail==0 and step/2 or 0.145
            Paint.face(k,x+s*(reach-0.145)/2,2.61+s*0.15,0.19,reach+0.145,0.04,brass)
            if k.detail==0 then
                Paint.face(k,x+s*step/2,2.61+s*0.23,0.19,0.042,0.18,brass)
            end
        end
    end
end

local function canopy(k,w,color)
    local x = w/2
    k:box(0,3.59,0.059,w,0.096,0.142,bronze)
    for s=-1,1,2 do
        local u = s*x
        k:tri(-u,3.59,0.08,-u,3.06,1.17,u,3.06,1.17,color)
        k:tri(-u,3.59,0.08,u,3.06,1.17,u,3.59,0.08,color)
    end
    k:hem(3.06, function()
        k:box(0,2.95,1.17,w,0.23,0.068,color)
        Paint.face(k,0,2.88,1.211,w,0.035,brass)
        if k.detail==0 then
            for s=-1,1,2 do k:box(s*(x-0.12),2.95,1.209,0.044,0.23,0.012,cream) end
        end
    end)
    for s=-1,1,2 do
        local u = s*(x-0.12)
        k:rod(u,2.78,0.1,u,3.04,1.16,0.034,bronze)
        if k.detail==0 then
            k:rod(u,3.6,0.08,u,3.07,1.17,0.022,cream)
        end
    end
end

local function steamers(k)
    for i=-1,1 do
        local x,h = i*0.51,0.14*(4-i)
        k:post(x,0,0,0.217,h,bamboo)
        k:post(x,h,0,0.227,0.06,0xf2c67e,0.2)
        for y=0.11,h,0.14 do k:post(x,y,0,0.223,0.022,wood) end
        k:box(x,h+0.078,0,0.14,0.045,0.038,wood)
    end
end

local function tarts(k)
    for row=0,1 do
        local y = row*0.34
        k:box(0,y+0.03,0,2.15,0.06,0.41,bronze)
        for i=-3,3 do
            k:post(i*0.29,y+0.06,0,0.095,0.092,0xda8532,0.133)
            k:post(i*0.29,y+0.152,0,0.11,0.016,0xffd758)
        end
    end
    for s=-1,1,2 do k:post(s*1.058,0,0,0.031,0.4,bronze) end
end

local function teaware(k)
    for i=-1,1 do
        local x = i*0.56
        local glaze = i==0 and 0x9ed6c4 or cream
        k:ball(x,0.155,0,0.18,glaze,0.15)
        k:post(x,0.267,0,0.134,0.054,glaze,0.086)
        k:ball(x,0.337,0,0.034,bronze)
        k:tube(x+0.11,0.13,0,x+0.25,0.27,0,0.064,0.029,6,glaze)
        k:loop(x-0.172,0.18,0,0.092,0.092,0.022,glaze,true)
    end
end

local function noodles(k)
    for s=-1,1,2 do k:post(s*1.22,0,0,0.038,1.29,wood) end
    k:rod(-1.32,1.25,0,1.32,1.25,0,0.045,bamboo)
    for i=-3,3 do
        local x,h = i*0.324,0.78+i%3*0.119
        k:box(x,1.29-h/2,0,0.191,h,0.112,cream)
        for j=-2,2 do
            k:box(x+j*0.04,1.28-h/2,0.059,0.019,h+0.04*(j%3),0.015,0xe5bc77)
        end
        if i==-2 or i==1 then
            k:bevel(x,1.48-h,0,0.211,0.063,0.15,cinnabar,0.016,0.006)
            Patina.chip(k,x,1.505-h,0.081,0.105,0.034,cream)
        end
    end
end

local function fish(k)
    for i=-1,1 do
        local x,h = i*0.81,0.79+0.28*i
        k:rod(x,1.45,-0.18,x,1.45,0,0.022,bronze)
        k:post(x,h,0,0.012,1.45-h,brass)
        local glaze = i==0 and 0xd57343 or 0x86c7b9
        k:tube(x-0.21,h,0,x+0.074,h,0,0.026,0.146,6,glaze)
        k:tube(x+0.074,h,0,x+0.29,h,0,0.146,0.02,6,glaze)
        k:tube(x-0.36,h,0,x-0.21,h,0,0.113,0.026,4,glaze)
        k:ball(x+0.155,h+0.035,0.086,0.028,bronze)
    end
end

local function peppers(k)
    for i=-1,1 do
        local x = i*0.45
        k:rod(x,1.45,-0.2,x,1.45,0,0.021,wood)
        k:post(x,0.58,0,0.018,0.87,bamboo)
        for j=0,5 do
            local y,s = 1.4-j*0.134,(-1)^j
            k:tube(x,y,0,x+0.128*s,y-0.23,0.046,0.085,0.014,5,j%3==0 and 0xef642b or 0xc52c18)
        end
    end
end

-- Fold the ends up to the ridge of a waxed carton with a little fish print.
local function carton(k,ink)
    k:box(0,0.1,0,0.24,0.2,0.2,M.wear+0xe2c699)
    for s=-1,1,2 do
        local x,z = s*0.12,s*0.1
        k:tri(-x,0.2,z, x,0.2,z, x,0.26,0,cream)
        k:tri(-x,0.2,z, x,0.26,0, -x,0.26,0,cream)
        k:tri(x,0.2,z, x,0.2,-z, x,0.26,0,0xbb965d)
    end
    k:tri(-0.05,0.1,0.106, 0.02,0.054,0.106, 0.087,0.1,0.106,ink)
    k:tri(-0.05,0.1,0.106, 0.087,0.1,0.106, 0.015,0.146,0.106,ink)
    k:tri(-0.089,0.061,0.106, -0.05,0.1,0.106, -0.089,0.139,0.106,ink)
end

-- Shallow displays sit on the masonry sill. Side doors on these lots are always on the right.
local function bay(k,w,color,display)
    lattice(k,w)
    if color then canopy(k,w+0.18,color) end
    if display and k.detail==0 then
        k:box(0,0.79,0.314,2.84,0.101,0.51,wood)
        display(k:at(0,0.841,0.34))
        local side = color==cinnabar and -1 or 1
        Patina.chip(k,side*(w%1+0.12),0.84,0.575,0.39,0.058,0xc18951)
        if display==steamers or display==tarts then
            carton(k:at(side*1.25,0.8405,0.35,side*9),color)
        elseif display==peppers then
            pepper(k:at(side*0.76,0.8405,0.362,side*31))
        elseif display==teaware or display==fish then
            local x = display==teaware and -1.12 or 0.47
            Patina.ring(k,x,0.846,0.367,0.114,M.wear+0x381f19)
            Patina.runs(k,x+0.04,0.84,0.575,0.094,0x391c16)
        end
    end
end

local function walkup(k,b,color,display)
    for s=-1,1,2 do
        local x = s*(b.w+2.37)/4
        bay(k:at(x,0,0),(b.w-2.37)/2-0.89,color,s<0 and display)
    end
end

local function sideDoor(k,b,color,display)
    bay(k:at(-1.52,0,0),b.w-4.48,color,display)
end

-- Kumquats and herbs stand on the sills of the first floor, washing dries under a bay that no fire escape crosses.
local function living(k,x,metal)
    Upper.balcony(k,x,4.28,2.9,metal)
    Upper.pot(k,x-0.7,4.33,0.42,1.1,0xf0962c,0x2f5a78+M.lacquer)
    if k.detail==0 then Upper.pot(k,x+0.75,4.33,0.42,0.7) end
    Upper.washing(k,-x,9.3,2.6,{M.wear+0xd9d2c2,M.wear+0x4b6b86,M.wear+0xb24a3a,M.wear+0xd9d2c2})
end

return {
    ["33 Pier Road"]=function(k,b)
        walkup(k,b,jade,steamers)
        for s=-1,1,2 do lantern(k,1.54*s,0x18ff6837) end
    end,
    ["35 Pier Road"]=function(k,b)
        sideDoor(k,b,cinnabar,tarts)
        living(k,-3.9,M.iron+0x2f3a38)
    end,
    ["37 Pier Road"]=function(k,b)
        walkup(k,b,nil,peppers)
        for i=-1,1 do lantern(k,3.43+i*0.91,0x18ff5831) end
    end,
    ["38 Pier Road"]=function(k,b)
        sideDoor(k,b,indigo,noodles)
        living(k,-4.3,bronze)
        for s=-1,1,2 do lantern(k,-1.52+s*3.71,0x18ffce82) end
    end,
    ["40 Pier Road"]=function(k,b)
        sideDoor(k,b,jade,fish)
    end,
    ["45 Pier Road"]=function(k,b)
        walkup(k,b,nil,teaware)
        for s=-1,1,2 do lantern(k,3.42*s,0x18ffe3a2) end
    end,
    ["49 Pier Road"]=function(k,b)
        sideDoor(k,b,cinnabar,peppers)
        lantern(k,b.w/2-2.04,0x18ff923d)
    end,
}
