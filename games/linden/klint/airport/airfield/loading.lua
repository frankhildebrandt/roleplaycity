local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local iron,zinc = M.iron+0x353c3e,M.iron+0x818582
local glass,stone = M.glass+0x2d434c,M.concrete+0x635f56
local roof,yellow = M.roof+0x3c4141,M.chalk+0xc3943a

-- The fire appliances leave at grade. At the freight sheds the platforms meet a truck bed.
local function door(k,lift,accent)
    local w = lift == 0 and 5.94 or 4.17
    k:box(0,2.74,0.11,w+0.47,5.48,0.25,iron)
    k:box(0,2.65+lift/2,0.25,w,5.24-lift,0.06,zinc)
    k:box(0,3.56,0.29,w,0.76,0.08,glass)
    if k.detail > 1 then return end
    for i=-2,2 do k:box(i*w/5,3.56,0.34,0.076,0.77,0.053,iron) end
    for i=1,13 do
        local y = i*0.38
        if y>lift and (y<3.12 or y>4) then k:box(0,y,0.29,w,0.041,0.04,iron) end
    end
    k:box(0,5.59,0.57,1.84,0.11,0.38,0x18ffdea3)
    for s=-1,1,2 do
        local x = s*(w/2+0.33)
        k:box(x,2.86,0.11,0.19,5.72,0.44,accent)
        k:rod(x,5.99,2.83,x,7.19,0.14,0.065,iron)
        Paint.sheet(k,s*2.15,0.038,10.5,0.13,15,yellow)
        if lift>0 then k:box(s*1.59,0.77,2.96,0.31,0.61,0.29,0x252829) end
        if k.detail==0 then
            k:box(x,1.72+lift,0.36,0.18,0.37,0.12,iron)
            k:box(x,1.78+lift,0.43,0.067,0.073,0.032,0xb7372c)
            Paint.sheet(k,s*1.14,0.033,7,0.34,7.4,M.asphalt+0x434444,s*0.8)
        end
    end
end

-- The fence-facing service wall carries the extract ducts and their access hatches.
local function service(k,n,h,accent)
    for i=1,n do
        local x = 8*i-4-4*n
        if i%3==1 then
            k:box(x,1.42,0.07,1.61,2.84,0.2,iron)
            k:box(x,3.1,0.53,2.34,0.16,1.26,accent)
            k:box(x,2.95,0.42,1.15,0.14,0.27,0x18ffdda4)
            k:box(x,1.96,0.17,1.23,0.61,0.08,glass)
        else
            k:box(x,3.07,0.21,3.29,1.86,0.52,iron)
            k:box(x,h/2+1.86,0.31,1.07,h-3.71,0.51,zinc)
            for j=-3,3 do k:box(x,3.07+j*0.23,0.49,3.13,0.084,0.18,zinc) end
            if k.detail==0 then
                for j=5,h,2 do k:box(x,j,0.32,1.16,0.081,0.62,iron) end
            end
        end
        k:post(x-3.42,0,0.21,0.097,h,zinc)
        k:post(x-3.42,0,0.21,0.14,1.31,iron)
    end
end

local function shed(k,n,d,h,wall,accent,lift)
    local w,z = n*8,d/2
    k:box(0,h/2,0,w,h,d,wall)
    k:box(0,h,0,w+0.74,0.48,d+0.68,roof)
    k:box(0,5.94,z+1.53,w,0.34,3.31,iron)
    k:box(0,5.91,z+3.18,w,0.41,0.15,accent)
    if lift>0 then k:box(0,lift/2,z+1.38,w,lift,3.03,stone) end
    for s=-1,1,2 do
        k:box(0,h-1.54,s*z,w-2,1.63,0.17,glass)
        k:box(s*w/2,h-1.54,0,0.19,1.63,d-2,glass)
        if h>10 then
            k:box(0,h+0.94,s*6,w-5,1.45,4.42,glass)
            k:box(0,h+1.77,s*6,w-4,0.31,4.76,zinc)
        end
    end
    if k.detail == 3 then return end
    if k.detail < 2 then service(k:at(0,0,-z,180),n,h,accent) end
    for i=1,n do
        local x = 8*i-4-w/2
        door(k:at(x,0,z),lift,accent)
        if k.detail < 2 then
            for s=-1,1,2 do
                k:box(x,h-1.56,s*(z+0.12),0.11,1.67,0.091,iron)
                k:box(x-3.86,h/2,s*(z+0.09),0.19,h,0.24,iron)
                if h>10 then k:box(x,h+1,s*8.23,0.14,1.51,0.13,iron) end
            end
        end
    end
    for s=-1,1,2 do
        local x = s*(w/2-3.51)
        k:box(x,h+0.94,0,4.61,1.55,5.34,zinc)
        k:post(x,h+1.68,0,1.76,0.26,iron)
        if k.detail < 2 then
            k:post(x,h+1.94,0,0.44,0.29,zinc)
            for i=1,4 do k:box(x,h+1.97,0,3.34,0.05,0.22,zinc,45*i) end
            for i=-2,2 do k:box(s*(w/2+0.1),h/2,i*d/5,0.22,h,0.17,iron) end
        end
    end
end

return function(site,x,z,n,d,h,wall,accent,lift)
    local front = z+d/2
    site.part(shed,x,z,0,n,d,h,wall,accent,lift)
    site.solid(x,z-0.1,n*8,d+0.68,h+0.24)
    site.solid(x,front+1.53,n*8,3.31,0.34,5.77)
    if lift>0 then site.solid(x,front+1.44,n*8,2.9,lift) end
    for i=1,n,2 do site.light(x+8*i-4-4*n,5.41,front+2.21,12,0xffd294,1.32) end
end
