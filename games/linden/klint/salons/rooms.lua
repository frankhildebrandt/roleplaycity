local C = require("games.linden.klint.salons.cellar")
local Stairs = require("games.linden.klint.salons.stairs")
local glaze = require("games.linden.scenery.glazing")
local M = require("games.linden.scenery.materials")
local ivory, tile = M.plaster+0xe1d7bc, M.concrete+0xb3b6af

-- Retail.lights supplies the street entrance and both rows of public ceiling lights.
local function lamp(b,x,y,z,color,retail)
    b:box(x,y-0.045,z,1.27,0.09,0.32,0x35312c)
    b:box(x,y-0.096,z,1.21,0.02,0.27,0x01000000+color)
    if not retail then b:light(x,y-0.27,z,5.25,color,0.96) end
end

-- The two doors open independently from the public aisle. Their leaves slide into the partitions.
local function room(b,s,y,h,side)
    local inner = side<0 and 2 or 2.7
    local x,z = side*(inner+1.34),-8.5-s.offset
    local center = side*(s.half+inner)/2
    local color = side<0 and ivory or tile
    local function panel(a,c)
        b:wall(side*(a+c)/2,y+h/2,z,c-a,h,0.2,color)
        b:box(side*(a+c)/2,y+0.1,z+0.113,c-a,0.2,0.026,s.paint)
    end
    b:wall(side*inner,y+h/2,z-1.75,0.16,h,3.5,color)
    b:box(side*(inner-0.093),y+0.1,z-1.75,0.026,0.2,3.5,s.paint)
    panel(inner,math.abs(x)-0.66)
    panel(math.abs(x)+0.66,s.half)
    b:wall(x,y+(h+2.1)/2,z,1.32,h-2.1,0.2,color)
    b:door(x,y,z,1.32,2.1,side<0 and "oak" or "privacy")
    for t=-1,1,2 do b:box(x+t*0.68,y+1.06,z,0.058,2.12,0.23,s.paint) end
    b:box(x,y+2.14,z,1.43,0.08,0.23,s.paint)
    lamp(b,center,y+h,z-1.7,0xfff3d9)
end

local function main(b,s,y,h)
    local w,d = s.half,s.offset
    local rear = -12-d
    local wall = s.id=="ironmark" and M.brick+0x9c5e46 or ivory
    local wood = M.planks+s.paint
    b:wall(0,y+h/2,rear-0.1,2*w+0.4,h,0.2,wall)
    for side=-1,1,2 do
        b:wall(side*(w+0.1),y+h/2,-6-d,0.2,h,12,wall)
        b:box(side*(w-0.016),y+0.43,-6-d,0.032,0.86,12,wood)
        b:box(side*(w-0.025),y+0.87,-6-d,0.05,0.036,12,s.ink)
        room(b,s,y,h,side)
        local x = side<0 and d>0 and -2.35 or side*3.45
        lamp(b,x,y+h,-2.6-d,s.light,d==0)
        lamp(b,x,y+h,-6.12-d,0xfff5e1,d==0)
    end
    lamp(b,0,y+h,-10-d,0xffedc9)
    if s.number then
        b:wall(0,y+h/2,rear+3.5,2.12,h,0.14,wall)
        b:box(0,y+0.1,rear+3.583,2.03,0.2,0.026,s.paint)
        for side=-1,1,2 do
            b:box(side*1.05,y+1.02,rear+3.5,0.074,2.04,0.17,s.paint)
        end
    end
end

-- Street storefronts and the upper print gallery share a fourteen-metre opening.
return function(b)
    local s = b.site
    local floor = s.id=="brasscomb" and M.planks+0x865638 or s.id=="slatecuts" and tile or M.concrete+0x88857f
    b:wall(0,3.87,-6,14.4,0.24,12.4,ivory)
    b:door(0,C.top,0,2.4,2.45,"entry")
    for side=-1,1,2 do
        b:wall(side*4.1,1.64,0.083,5.8,2.52,0.012,M.pane+0xf9fcfc)
        glaze(b,side*4.1,1.64,0.083,5.8,2.52)
    end
    if s.floor==0 then
        b:box(0,C.top-0.06,-6,14,0.12,12,floor)
        main(b,s,C.top,3.75-C.top)
        return
    end
    Stairs.build(b,M.planks+0x624236)
    b:wall(0,1.875,-12.1,14.4,3.75,0.2,M.brick+0x80483b)
    for side=-1,1,2 do
        b:wall(side*7.1,1.875,-6,0.2,3.75,12,ivory)
        lamp(b,side*3.45,3.75,-2.6,0xffe8c1,true)
        lamp(b,side*3.45,3.75,-8.7,0xffd5a5,true)
    end
    b:box(0,C.base-0.065,-10,12.3,0.13,12.3,floor)
    local h = C.top-0.18-C.base
    b:wall(0,C.base+h/2,-3.9,12.3,h,0.2,ivory)
    main(b,s,C.base,h)
end
