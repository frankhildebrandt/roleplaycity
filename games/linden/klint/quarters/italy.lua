local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Patina = require("games.linden.klint.quarters.patina")
local Upper = require("games.linden.klint.quarters.upper")
local Cloth = require("games.linden.klint.quarters.cloth")
local iron, brass = M.iron+0x293535, M.iron+0xc99455
local linen, porcelain, light = M.wear+0xefdfbd, M.lacquer+0xffefd7, 0x01ffcf83
local stone, wood = M.concrete+0xe2cca9, M.planks+0x925533

-- A bowed canvas roof is visible from both the pavement and the upper floors.
local function canvas(k,left,right,y,z,low,front,tint)
    k:tri(left,y,z, left,low,front, right,low,front,tint)
    k:tri(left,y,z, right,low,front, right,y,z,tint)
    k:tri(left,y,z, right,y,z, right,low,front,tint)
    k:tri(left,y,z, right,low,front, left,low,front,tint)
end

-- The free edge below the front rail, scalloped on a striped awning.
local function valance(k,a,b,edge,depth,tint,scalloped)
    local x = (a+b)/2
    k:box(x,edge-0.085,depth,b-a,0.17,0.032,tint)
    if scalloped then
        k:tri(a,2.91,depth, x,2.79,depth, b,2.91,depth,tint)
        k:tri(b,2.91,depth, x,2.79,depth, a,2.91,depth,tint)
    end
end

local function awning(k,color,depth,striped)
    local edge = 3.08
    local count = striped and 11 or 1
    local width = 5.06/count
    for i=1,count do
        local x = (i-(count+1)/2)*width
        local tint = i%2==0 and linen or color
        local a,b = x-width/2,x+width/2
        canvas(k,a,b,3.8,-0.13,3.63,depth*0.66,tint)
        canvas(k,a,b,3.63,depth*0.66,edge,depth,tint)
        k:hem(edge, function() valance(k,a,b,edge,depth,tint,striped and k.detail==0) end)
    end
    if not striped then
        k:hem(edge, function()
            k:box(0,2.94,depth+0.017,5.06,0.048,0.012,linen)
            k:box(0,3.015,depth+0.017,5.06,0.021,0.012,linen)
        end)
    end
    k:box(0,edge-0.04,depth-0.059,5.13,0.07,0.075,iron)
    for side=-1,1,2 do
        local u = side*2.46
        k:rod(u,2.48,-0.13,u,edge-0.04,depth-0.06,0.034,iron)
        k:rod(u,3.8,-0.13,u,edge-0.04,depth-0.06,0.029,iron)
    end
end

-- Glazed diamonds on the lintel alternate with the hanging lights along the street.
local function tiles(k,color)
    k:box(0,3.735,0.062,5.76,0.29,0.39,porcelain)
    k:box(0,3.87,0.078,5.86,0.045,0.43,brass)
    for i=-8,8 do
        local x = i*0.334
        local glaze = i%2==0 and color or 0x296481
        k:tri(x-0.159,3.735,0.265,x,3.61,0.265,x+0.159,3.735,0.265,glaze)
        k:tri(x-0.159,3.735,0.265,x+0.159,3.735,0.265,x,3.86,0.265,glaze)
        if k.detail==0 then Paint.face(k,x,3.735,0.281,0.062,0.062,0xeab345) end
    end
end

-- The end brackets carry the cable out past the fire escape above the loading door.
local function festoon(k)
    for s=-1,1,2 do
        k:rod(s*3.1,3.74,-0.13,s*3.1,3.74,1.66,0.04,iron)
        k:rod(s*3.1,3.03,-0.13,s*3.1,3.74,1.49,0.028,iron)
    end
    local x,y = -3.1,3.74
    for i=-4,5 do
        local u,v = i*0.62,3.04+i*i*0.028
        k:rod(x,y,1.66,u,v,1.66,0.019,iron)
        if i<5 then
            if k.detail==0 then k:post(u,v-0.08,1.66,0.044,0.096,brass) end
            k:ball(u,v-(k.detail==0 and 0.13 or 0.1),1.66,0.081,light,0.106)
        end
        x,y = u,v
    end
end

local function herbs(k)
    k:post(-0.74,0,0,0.095,0.21,0xaa5438,0.128)
    k:post(-0.74,0.174,0,0.145,0.051,0xd47852)
    for i=-1,1 do
        k:ball(-0.74+i*0.088,0.31-i*i*0.051,0,0.106,M.leaves+(i==0 and 0x738836 or 0x436437),0.127)
    end
end

local function pasta(k)
    for s=-1,1,2 do k:post(s*0.68,0,0,0.028,1.06,wood) end
    k:rod(-0.76,1,0,0.76,1,0,0.031,wood)
    for i=-3,3 do
        local x,h = i*0.18,0.55+(i+3)%3*0.094
        k:box(x,1-h/2,0,0.119,h,0.086,0xf2bc59)
        for j=-1,1 do
            k:box(x+j*0.04,1-h/2,0.049,0.024,h+0.066+j*0.021,0.015,0xffdb81)
        end
    end
end

local function espresso(k)
    herbs(k)
    for _,x in ipairs({-0.37,0.49}) do
        k:post(x,0,0,0.116,0.022,porcelain)
        k:post(x,0.022,0,0.044,0.096,porcelain,0.075)
        k:post(x,0.118,0,0.062,0.006,0x542619)
        k:loop(x+0.078,0.075,0,0.032,0.028,0.009,porcelain,true)
    end
    k:box(0.06,0.032,0,0.43,0.064,0.23,linen,-6)
    k:box(0.06,0.066,-0.052,0.36,0.006,0.029,iron,-6)
end

local function bakery(k)
    for i=-2,2 do
        local x = i*0.28
        k:oval(x,0.125,0,0.125,0.12,0.104,8,0xc37632)
        k:rod(x,0.16,0,x+0.12,0.51+i%3*0.09,0,0.092,0xe29d4d,8)
    end
    for i=0,2 do k:box(0,0.036+i*0.089,0.12,1.54,0.068,0.034,wood) end
    for s=-1,1,2 do k:box(s*0.74,0.13,0,0.058,0.26,0.23,wood) end
end

local function bottle(k,x,tint,top)
    k:post(x,0,0,0.071,0.293,tint)
    k:post(x,0.293,0,0.071,0.063,tint,0.029)
    k:post(x,0.356,0,0.029,0.105,top)
    k:post(x,0.072,0,0.074,0.128,linen)
end

local function deli(k)
    for i=0,2 do bottle(k,0.18+i*0.22,0x5c6129,brass) end
    for i=0,2 do
        k:post(-0.53+i*0.048,0.103*i,0,0.153,0.102,i==1 and 0xab4835 or 0xe9b35d)
    end
end

local function trattoria(k)
    herbs(k)
    bottle(k,0.64,0x273c2b,0x782d2c)
    for i=-1,1 do
        local x = i*0.36
        k:rod(x,0.165,0,x,0.165,0.042,0.164,porcelain,12)
        k:rod(x,0.165,0.042,x,0.165,0.053,0.132,0x26597b,12)
        k:rod(x,0.165,0.053,x,0.165,0.062,0.109,porcelain,12)
    end
    -- A small painted sailboat on the middle plate, a chip on its neighbour.
    local glaze = M.lacquer+0x26597b
    k:tri(-0.074,0.145,0.068, 0.031,0.11,0.068, 0.06,0.145,0.068,glaze)
    k:tri(-0.012,0.157,0.068, 0.048,0.157,0.068, -0.012,0.251,0.068,glaze)
    k:tri(-0.063,0.157,0.068, -0.023,0.157,0.068, -0.023,0.221,0.068,0xc45c37)
    Patina.chip(k,-0.36,0.313,0.048,0.082,0.033,M.wear+0x9c8064)
end

local function gelato(k)
    k:box(0,0.12,0,1.62,0.24,0.24,brass)
    for i,tint in ipairs({0x9ca953,0xffedc4,0x7d4637,0xea887b,0xeac254}) do
        local x = (i-3)*0.32
        k:post(x,0.24,0,0.027,0.26,0xcb853e,0.107)
        k:ball(x,0.526,0,0.117,tint)
        if i==4 then
            Paint.spot(k,x,0.245,0.059,0.081,0.066,tint,{1,0.86,0.94,1,1.2,0.77,1,0.64})
            Patina.runs(k,x-0.02,0.24,0.126,0.181,tint)
        end
    end
end

local function enoteca(k)
    for i=-3,3 do
        bottle(k,i*0.216,i%2==0 and 0x453031 or 0x304132,i%3==0 and brass or 0x932e38)
    end
end

-- Iron balconies before some of the large windows, full of geraniums and washing.
local function balconies(k,b,side)
    for floor=1,2 do
        local x,y,w,h = Upper.window(b,floor,floor==1 and 2.5-side*1.5 or 2.5+side*0.5)
        Upper.balcony(k,x,y-h/2-0.06,w*0.94,iron)
        Upper.pot(k,x-w*0.16,y-h/2,0.4,w*0.5,0xc8402f)
        if floor==2 then
            Upper.washing(k,x-side*4.42,y+h/2-0.1,2.7,{linen,M.wear+0x7f9ab0,linen,M.wear+0xb5513f,M.wear+0xd9c27a})
        end
    end
end

-- The two 2.69 m bays flank each shutter. Use the inner sill opposite any print case.
local function frontage(side,cloth,depth,display,lights)
    return function(k,b)
        local pitch = (b.w/2-3.57)/2
        awning(k:at(side*(3.25+pitch),0,0),M.wear+cloth,depth,not lights)
        if lights then festoon(k) else tiles(k:at(0,0.04,0),M.lacquer+cloth) end
        if b.h then balconies(k,b,side) end
        local sill = k:at(side*(3.25+pitch/2),0,0)
        sill:box(0,0.977,0.132,2.09,0.139,0.45,stone)
        sill:box(0,0.986,0.366,2.09,0.065,0.026,brass)
        sill:box(0,2.93,0.071,1.93,0.091,0.39,iron)
        sill:box(0,2.87,0.158,1.82,0.045,0.158,light)
        if k.detail==0 then
            display(sill:at(0,1.047,0.222))
            Patina.chip(sill,side*(depth-1),1.018,0.385,0.47,0.055,M.iron+0x596052)
            if display==pasta or display==deli or display==bakery then
                Cloth.towel(sill:at(-side*0.904,1.0465,0.357),linen,M.wear+cloth,side)
            elseif display==espresso or display==enoteca then
                local stain = display==espresso and M.wear+0x855438 or M.wear+0x894637
                local x = display==espresso and 0.83 or -0.83
                Patina.ring(sill,x,1.052,0.222,display==espresso and 0.106 or 0.081,stain)
                Patina.runs(sill,x+0.04,1.018,0.385,0.064,stain)
            end
        end
    end
end

return {
    ["12 East Cut Avenue"] = frontage( 1,0xa15432,1.26,bakery),
    ["14 East Cut Avenue"] = frontage(-1,0x596830,1.61,deli,true),
    ["16 East Cut Avenue"] = frontage( 1,0xcd6962,1.45,gelato),
    ["23 East Cut Avenue"] = frontage(-1,0xb87a26,1.56,pasta,true),
    ["25 East Cut Avenue"] = frontage( 1,0x23575b,1.32,espresso),
    ["29 East Cut Avenue"] = frontage( 1,0x963c39,1.78,trattoria,true),
    ["18 East Cut Avenue"] = frontage( 1,0x57374c,1.28,enoteca),
}
