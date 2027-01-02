local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local oak,coal,bone,brass = M.planks+0x5a3d2b,0x1b1c1e,0xeadfc8,0xc79a52
local Keepsakes = {}
local skies = {{0xe9b27a,0x6b5647},{0x8fb0bd,0x56604f},{0xd6d0c2,0x6f6a60},{0x5d6f8c,0x2f3540}}

local function head(k,x,y,r) k:rod(x,y,0.024,x,y,0.0268,r,0xc99a78,9) end

-- One rider leans over the tank.
local function ride(k,x,y,s)
    for t=-1,1,2 do
        k:rod(x+t*0.3*s,y,0.024,x+t*0.3*s,y,0.0266,0.17*s,0x0f1011,12)
        k:rod(x+t*0.3*s,y,0.024,x+t*0.3*s,y,0.0268,0.1*s,0x9aa1a4,10)
    end
    Paint.face(k,x,y+0.16*s,0.027,0.58*s,0.14*s,0xa23a2a,4)
    Paint.face(k,x-0.08*s,y+0.36*s,0.0272,0.19*s,0.36*s,coal,-24)
    Paint.face(k,x+0.12*s,y+0.37*s,0.0274,0.3*s,0.07*s,coal,-14)
    head(k,x+0.03*s,y+0.6*s,0.09*s)
end

local function group(k,x,y,w,h,count)
    for n=0,count-1 do
        local u = x+(n-(count-1)/2)*w/count
        local tall = h*(0.5-n%2*0.05)
        Paint.face(k,u,y+tall*0.24,0.026,w*0.085,tall*0.5,0x39485a)
        Paint.face(k,u,y+tall*0.68,0.0262,w*0.14,tall*0.45,coal)
        head(k,u,y+tall*1.02,w*0.045)
    end
end

-- Riders and their machines stand in front of the road they came by.
function Keepsakes.photo(k,x,y,w,h,i)
    local sky,ground = unpack(skies[i%#skies+1])
    k:box(x,y,0.012,w,h,0.024,i%3==0 and coal or oak)
    Paint.face(k,x,y,0.0245,w-0.03,h-0.03,bone)
    Paint.face(k,x,y+h*0.1,0.025,w-0.08,h*0.8-0.08,sky)
    Paint.face(k,x,y-h*0.25,0.0255,w-0.08,h*0.5-0.08,ground)
    if i%5<2 then group(k,x,y-h*0.34,w-0.1,h,3+i%2)
    else ride(k,x,y-h*0.2,math.min(w*0.8,h*0.75)) end
end

-- Columns of uneven frames fill a wall from the left.
function Keepsakes.gallery(k,columns,seed)
    local x = 0
    for i=0,columns-1 do
        local w = 0.34+(i*2+seed)%3*0.09
        local split = 0.44+(i+seed)%3*0.1
        Keepsakes.photo(k,x+w/2,split/2+0.03,w,split-0.04,i*2+seed)
        Keepsakes.photo(k,x+w/2,-(1-split)/2-0.01,w,1-split-0.04,i*2+seed+1)
        x = x+w+0.05
    end
end

local outline = {{0,0.01},{0.08,0.06},{0.21,0},{0.18,-0.17},{0.25,-0.25},{0.26,-0.61},{0,-0.63}}

-- The vest hangs with its back to the room, so the badge faces the members.
local function vest(k,club)
    k:box(0,0.1,0.05,0.03,0.1,0.1,brass)
    k:box(0,-0.3,0.04,0.38,0.5,0.05,coal)
    for s=-1,1,2 do
        for i=1,#outline-1 do
            local a,b = outline[i],outline[i+1]
            if s>0 then a,b = b,a end
            k:tri(0,-0.3,0.09,s*a[1],a[2],0.07,s*b[1],b[2],0.07,M.wear+0x4b382c)
        end
    end
    club.badge(k:at(0,-0.31,0.088),0.14)
    for s=-1,1,2 do Paint.face(k,0,-0.31+s*0.2,0.092,0.27,0.045,s>0 and club.ink or bone) end
end

function Keepsakes.vests(k,club,count)
    k:box(0,0.12,0.015,count*0.62,0.11,0.03,oak)
    for i=0,count-1 do vest(k:at((i-(count-1)/2)*0.6,0,0),club) end
end

-- Cups of three sizes stand on a shelf, the best one in the middle.
function Keepsakes.trophies(k)
    k:box(0,-0.02,0.13,1.9,0.04,0.26,oak)
    for s=-1,1,2 do k:box(s*0.75,-0.12,0.09,0.04,0.17,0.18,oak) end
    for i=-2,2 do
        local x,r = i*0.37,0.2-math.abs(i)*0.03
        k:box(x,0.03,0.13,r*0.75,0.06,r*0.75,coal)
        k:post(x,0.06,0.13,0.02,r*0.7,brass,0.014,8)
        k:post(x,0.06+r*0.7,0.13,0.025,r*1.1,brass,r*0.5,12)
        for s=-1,1,2 do k:loop(x+s*r*0.5,0.06+r*1.35,0.13,r*0.2,r*0.28,0.008,brass,true,8) end
    end
end

return Keepsakes
