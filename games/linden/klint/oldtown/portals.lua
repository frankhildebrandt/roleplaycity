local M = require("games.linden.scenery.materials")
local Lamps = require("games.linden.klint.oldtown.lamps")
local Paint = require("games.linden.scenery.traces.paint")
local Masonry = require("games.linden.klint.oldtown.masonry")
local Shops = require("games.linden.klint.oldtown.shops")
local Ground = require("games.linden.klint.oldtown.ground")
local slats = require("games.linden.klint.slats")
local iron,stone = M.iron+0x282e2e,M.concrete+0x877e6c
local glass,rust = M.glass+0x32484e,M.iron+0x714635
local canvas = {0x4d302c,0x33433f,0x313d44,0x6a4832}

local function awning(k,z,w,color)
    local x = w/2
    k:tri(-x,3.54,z,x,2.88,z+1.12,x,3.54,z,color)
    k:tri(-x,3.54,z,-x,2.88,z+1.12,x,2.88,z+1.12,color)
    for s=-1,1,2 do
        local u = s*x
        k:tri(u,3.54,z,u,2.88,z+0.56+s*0.56,u,2.88,z+0.56-s*0.56,color)
    end
    k:hem(2.88, function()
        k:box(0,2.79,z+1.12,w,0.19,0.087,color)
        Paint.face(k,0,2.72,z+1.17,w,0.033,0xb6a57f)
    end)
end

local function shutter(k,z,w,seed)
    local roller = seed%3==2 or seed%2==0
    k:box(0,1.66,z+0.064,w+0.34,3.32,0.17,iron)
    if roller and k.detail==0 then slats(k,0,z+0.16,0,3.12,w,M.iron+0x676863)
    else Paint.face(k,0,1.56,z+0.16,w,3.12,roller and M.iron+0x676863 or rust) end
    Paint.face(k,0,2.43,z+0.179,w-0.18,0.57,glass)
    for i=-2,2 do Paint.face(k,i*w/5,2.43,z+0.192,0.061,0.58,iron) end
    if not roller then
        Paint.face(k,0,1.56,z+0.197,0.123,3.13,iron)
        for s=-1,1,2 do
            Paint.face(k,s*w/4,1.11,z+0.186,0.119,2.36,iron,44*s)
            Paint.face(k,s*(w/2+0.09),0.59,z+0.164,0.17,1.19,0xb38638)
        end
    elseif k.detail>0 then
        for i=1,5 do Paint.face(k,0,i*0.406,z+0.174,w,0.042,iron) end
    end
    k:box(0,3.31,z+0.34,w+0.72,0.21,0.94,iron)
    Paint.face(k,0,3.23,z+0.818,1.82,0.071,0x18ffd697)
end

-- Twin sectional doors under a suspended canopy on the longer workshop elevations.
local function workshop(k,w,z,p)
    local span = w*0.29
    local gap = span/2+0.4
    for s=-1,1,2 do
        local x = gap*s
        Paint.face(k,x,1.58,z+0.04,span+0.29,3.16,iron)
        Paint.face(k,x,1.52,z+0.055,span,2.95,s>0 and M.iron+0x666961 or rust)
        for i=1,6 do Paint.face(k,x,i*0.438,z+0.068,span,0.053,iron) end
        for i=-1,1 do Paint.face(k,x+i*span*0.309,2.17,z+0.084,span*0.26,0.41,glass) end
        local post = s*(span+0.68)
        Masonry.pier(k,post,1.6,z,0.28,3.2,0.27,iron)
        Paint.face(k,post,0.64,z+0.284,0.27,1.28,0xad7226)
        for i=1,3 do Paint.face(k,post,i*0.35,z+0.297,0.29,0.135,iron,25) end
        k:rod(post,3.31,z+1.12,post,3.95,z+0.14,0.041,iron)
        Paint.face(k,x,3.27,z+1.248,1.58,0.083,0x18ffd895)
        local endBay = (w/2+span+0.75)/2
        Paint.face(k,s*endBay,2.04,z+0.062,1.02,1.49,iron)
        for i=-2,2 do Paint.face(k,s*endBay,2.04+0.24*i,z+0.081,0.95,0.116,p.trim) end
    end
    k:box(0,3.29,z+0.55,span*2+2,0.26,1.36,iron)
end

-- A street door under its stone hood. Flats have a panelled pair in the paint of the house, workshops one of steel and
-- glass.
local function entrance(k,z,p)
    local homely = p.ground~="strip"
    local door = homely and p.paint or iron
    k:box(0,1.66,z+0.033,2.27,3.32,0.28,p.trim)
    Paint.face(k,0,1.49,z+0.193,1.77,2.98,door)
    Paint.face(k,0,2.67,z+0.205,1.58,0.43,M.lit+0x554d41)
    if homely then
        for s=-1,1,2 do Paint.face(k,s*0.41,1.68,z+0.213,0.5,1.16,glass) end
    else
        Paint.face(k,0,1.62,z+0.213,1.46,1.41,glass)
    end
    Paint.face(k,0,1.2,z+0.224,homely and 0.04 or 0.091,2.36,p.frame)
    k:box(0,3.33,z+0.34,2.91,0.23,1.01,p.trim)
    if homely then
        for s=-1,1,2 do Masonry.pier(k,s*1.2,2.9,z+0.17,0.2,0.62,0.44,p.trim) end
        if p.lintel=="pediment" or p.lintel=="arch" then
            k:tri(-1.4,3.445,z+0.8,1.4,3.445,z+0.8,0,3.86,z+0.8,p.trim)
        end
    end
    for s=-1,1,2 do k:box(s*1.04,2.54,z+0.26,0.16,0.47,0.23,0x18f8c587) end
    if k.detail>0 then return end
    for s=-1,1,2 do
        k:box(s*0.14,1.14,z+0.263,0.051,0.41,0.11,0xab8b59)
        Paint.face(k,s*0.41,0.51,z+0.21,homely and 0.56 or 0.62,0.55,homely and door-0x0c0c0c or M.iron+0x444340)
    end
end

-- The front follows the trade of the house. Where people live, the other walls have single windows as well.
local function landing(k,z,w,seed,p,offset,front)
    local face = k:at(offset or 0,0,0)
    face.panel,face.b = k.panel,k.b
    Ground[front and p.ground or p.ground=="strip" and "strip" or "yard"](face,z,w,seed,p)
end

-- Keep equipment tight to the pier and above the raised pavement.
local function service(k,x,z,h,seed)
    local metal = seed%2==0 and M.iron+0x57625e or M.iron+0x714635
    k:post(x,0.22,z+0.29,0.077,h-0.31,metal)
    if k.detail>0 then return end
    for i=1.1,h-0.5,3.1 do k:post(x,i,z+0.29,0.093,0.083,iron) end
    if seed%3==0 then return end
    local u = x+(x>0 and -0.55 or 0.55)
    k:box(u,1.42,z+0.2,0.56,0.7,0.18,metal)
    Paint.face(k,u,1.54,z+0.31,0.31,0.21,iron)
    Paint.face(k,u,1.56,z+0.32,0.22,0.071,0x948979)
    for i=-1,1 do
        Paint.face(k,u,1.25+i*0.058,z+0.31,0.38,0.024,iron)
        k:post(u+i*0.14,0.16,z+0.18,0.028,0.91,iron)
    end
end

local function street(k,b,p,w,z,seed)
    local side = seed%2==0 and 1 or -1
    if p.entrance=="workshop" then
        workshop(k,w,z,p)
    elseif p.entrance=="side" then
        entrance(k:at(Lamps.door(b,p),0,0),z,p)
        landing(k,z,w-4.48,seed,p,-side*1.52,true)
    else
        local freight = p.entrance=="freight"
        local width = freight and math.min(seed%3==2 and 3.32 or 4.31,w*0.43) or 2.37
        if freight then shutter(k,z,width,seed) else entrance(k,z,p) end
        for s=-1,1,2 do
            landing(k,z,(w-width)/2-0.89,seed+s,p,s*(w+width)/4,true)
        end
    end
    if p.awning or (p.awning==nil and p.entrance=="lobby" and seed%3==2) then
        awning(k,z+0.18,w-0.7,canvas[seed%4+1])
    end
    if seed%4~=1 then service(k,-side*(w/2-0.23),z,b.h,seed) end
end

-- Keep the named shop fronts untouched. The other bays face the street, alleys and back yards.
return function(k,b,p,w,z,turn)
    local front,back = turn==0,turn==2
    if front and b.shop then return Shops.draw(k,b) end
    if back and b.berth then return end
    local freight = p.entrance=="freight" or p.entrance=="workshop"
    local seed = front and b.seed or b.seed+turn+1
    if front then
        street(k,b,p,w,z,seed)
    elseif freight and not back and w>=14 and seed%3==0 then
        workshop(k,w,z,p)
    else
        local x = w/2-1.83
        if back or seed%2==0 then
            Paint.face(k,x,1.42,z+0.11,1.93,2.84,iron)
            Paint.face(k,x,1.32,z+0.13,1.64,2.64,M.iron+0x545851)
            Paint.face(k,x,1.98,z+0.14,1.26,0.66,glass)
            Masonry.ledge(k,x,2.96,z,2.32,0.18,0.53,stone)
            if k.detail==0 then Paint.face(k,x-0.57,1.18,z+0.15,0.23,0.063,0xaf996b) end
            landing(k,z,w-4.19,seed,p,-1.39)
        else
            landing(k,z,w-1.41,seed,p)
        end
    end
    local x,width = Masonry.corner(w,0.42,0.19)
    for s=-1,1,2 do Masonry.pier(k,s*x,1.96,z,width,3.92,0.19,p.pier) end
end
