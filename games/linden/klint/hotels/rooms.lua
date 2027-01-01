local M = require("games.linden.scenery.materials")
local furnish = require("games.linden.klint.hotels.furnish")
local Plan = require("games.linden.klint.hotels.plan")
local cabin = require("games.linden.klint.hotels.cabin")
local Trim = require("games.linden.klint.hotels.trim")
local Details = require("games.linden.klint.hotels.details")
local Ceiling = require("games.linden.klint.fitout.ceiling")
local Safety = require("games.linden.klint.fitout.safety")
local tile = 0xc3cdca

local function room(b,x,side,w,d,number)
    local s,h = b.site,b.h
    local plaster = s.decor.wall
    local bath = x+side*(w/2-1.36)
    local door = x-side*0.95
    b:opening(door,side*2,w-1.9,1.04,"crown",plaster)
    b:wall(x+side*(w/2-0.95),h/2,side*2,1.9,h,0.2,plaster)
    b:wall(bath-side*1.23,h/2,side*3.69,0.16,h,3.26,tile)
    b:opening(bath,side*5.32,2.48,1,"privacy",tile)
    b:box(bath,0.013,side*3.66,2.42,0.016,3.27,tile)
    b:box(door+side*0.81,1.56,side*1.875,0.49,0.29,0.055,s.tint)
    b:box(door,2.43,side*1.87,1.33,0.1,0.084,s.trim)
    b:box(door,0.024,side*2,1.04,0.016,0.28,s.trim)
    b.numbers[number] = {x=door+side*0.81,z=side*1.84,yaw=side==1 and math.pi or 0}
    b:box(x,2.96,side*(d+1.63),w-0.2,0.035,0.035,s.trim)
    for t=-1,1,2 do
        b:part(Trim.curtain,x+t*(w/2-0.36),0,side*(d+1.63),side>0 and 180 or 0,{h=2.92,color=s.tint,trim=s.trim})
    end
    Trim.wall(b,false,side*1.9,x-w/2,door-0.6,-side,true)
    Trim.wall(b,false,side*1.9,door+0.6,x+w/2,-side,true)
    local near,far = side>0 and 2.1 or -d-1.9,side>0 and d+1.9 or -2.1
    for t=-1,1,2 do
        Trim.wall(b,true,x+t*(w/2-0.09),near,far,-t)
        Trim.crown(b,true,x+t*(w/2-0.09),near,far,-t)
    end
    if number%5==1 then b:part(Details.hanger,door+side*0.3,0,side*1.84,side>0 and 180 or 0,0xb8453a) end
    if number%7==4 then b:part(Details.tray,door-side*0.9,0.02,side*1.64,0) end
    b:part(Ceiling.detector,x,h,side*(2+d*0.35),0)
    furnish(b,x,side,w,d,number)
end

-- The housekeeper's cart, the way out and the extinguisher at the far end of the corridor.
local function service(b)
    local s = b.site
    local w = s.width
    b:part(Details.cart,w/2-1.5,0.02,1.55,180,s.tint)
    b:solid(w/2-1.43,0.58,1.55,1.5,1.16,0.48)
    b:part(Safety.cabinet,w/2-0.2,0,-1.3,-90)
    b:part(Safety.callPoint,w/2-0.2,0,1.05,-90)
    for side=-1,1,2 do Trim.wall(b,true,side*(w/2-0.2),-1.9,1.9,-side,true) end
end

return function(s)
    local b = Plan.new(s,3.04)
    local w,d,h = s.width,s.depth,b.h
    local plaster = s.decor.wall
    b.numbers = {}
    b:wall(0,-0.064,0,w,0.15,d,M.planks+s.wood)
    b:wall(0,h+0.065,0,w,0.13,d,s.decor.ceiling)
    b:box(0,0.02,0,w-0.28,0.015,3.69,s.tint)
    cabin(b)
    local count = s.rooms/2
    local span = (w-4.62)/count
    for side=-1,1,2 do
        b:wall(side*(w/2-0.1),h/2,0,0.2,h,d,plaster)
        b:solid(0,h/2,side*(d/2-0.09),w,h,0.18)
        Trim.crown(b,false,side*1.9,0.2-w/2,w/2-0.2,-side)
        b:box(0,0.03,side*1.53,w-0.24,0.008,0.051,s.trim)
        for i=1,math.floor(w/1.5)-1 do b:box(i*1.5-w/2,0.029,side*0.62,0.5,0.006,0.5,s.decor.raised,45) end
        b:wall(s.lift+0.062,h/2,side*(d/4+0.91),4.24,h,d/2-1.82,s.tint)
        for i=1,count do
            local x = 4.4-w/2+(i-0.5)*span
            if i>1 then b:wall(x-span/2,h/2,side*(d/4+1),0.18,h,d/2-2,plaster) end
            if s.index>1 then
                local u = x+side*(span/2-0.53)
                b:box(u,1.52,side*1.877,0.42,3.04,0.054,M.planks+s.wood)
                b:box(u,1.85,side*1.83,0.14,0.76,0.052,s.trim)
                b:box(u,1.85,side*1.79,0.09,0.64,0.043,0x01ffdda1)
            end
            room(b,x,side,span,d/2-2,2*i-(side<0 and 1 or 0))
            if side==1 then
                b:box(x,h-0.04,0,1.18,0.08,0.53,s.tint)
                b:box(x,h-0.09,0,1.03,0.03,0.39,0x01ffebcc)
                b:light(x,2.71,0,5.4,0.89)
                b:part(Ceiling.sprinkler,x+1.6,h,0,0)
            end
        end
    end
    b:prop("klint_bild_horizont",w/2-0.24,0,-90,1.28)
    service(b)
    return b
end
