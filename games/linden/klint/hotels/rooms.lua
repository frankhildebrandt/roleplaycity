local M = require("games.linden.scenery.materials")
local furnish = require("games.linden.klint.hotels.furnish")
local Plan = require("games.linden.klint.hotels.plan")
local cabin = require("games.linden.klint.hotels.cabin")
local plaster,tile = M.plaster+0xe2d8c6,M.concrete+0xb8c3c0

local function room(b,x,side,w,d,number)
    local s,h = b.site,b.h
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
    for t=-1,1,2 do
        b:box(x+t*(w/2-0.34),1.53,side*(d+1.63),0.38,2.94,0.19,s.tint)
    end
    furnish(b,x,side,w,d,number)
end

return function(s)
    local b = Plan.new(s,3.04)
    local w,d,h = s.width,s.depth,b.h
    b.numbers = {}
    b:wall(0,-0.064,0,w,0.15,d,M.planks+s.wood)
    b:wall(0,h+0.065,0,w,0.13,d,plaster)
    b:box(0,0.02,0,w-0.28,0.015,3.69,s.tint)
    cabin(b)
    local count = s.rooms/2
    local span = (w-4.62)/count
    for side=-1,1,2 do
        b:wall(side*(w/2-0.1),h/2,0,0.2,h,d,plaster)
        b:solid(0,h/2,side*(d/2-0.09),w,h,0.18)
        b:box(0,0.03,side*1.53,w-0.24,0.008,0.051,s.trim)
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
            end
        end
    end
    b:prop("moewenhof_druck",w/2-0.21,0,-90,1.04)
    return b
end
