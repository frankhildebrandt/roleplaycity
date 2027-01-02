local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local spreader = require("games.linden.klint.freight.spreader")
local Stairs = require("games.linden.klint.freight.stairs")
local Crane = {hook=12}
local iron, black = M.iron+0x353c3e, 0x26282a
local oxide, ochre = M.iron+0x90412d, M.iron+0xd09139

-- Each bogie has its own footprint, leaving the full lane below the gantry open.
function Crane.populate(cell, x, z)
    for sx = -1, 1, 2 do
        for sz = -1, 1, 2 do
            cell.solids[#cell.solids+1] = {x=x+sx*10,z=z+sz*7,w=2,d=6.2,h=3}
        end
    end
    local ladder = Stairs.ladder
    cell.solids[#cell.solids+1] = {x=x+10+ladder.x,z=z+7+ladder.z,w=0.14,d=0.56,h=4}
end

local function bogie(k, x, z)
    k:box(x,1.43,z, 1.94,1.54,6.12,iron)
    k:box(x,2.18,z, 1.97,0.27,6.16,ochre)
    if k.detail > 1 then return end
    for axle = -2, 2 do
        local u = z+axle*1.14
        k:rod(x-0.8,0.62,u, x+0.8,0.62,u, 0.53,black,8)
    end
    if k.detail == 0 then
        for i = -4, 4 do Paint.face(k,x+i*0.19,1.5,z+3.066,0.099,0.83,0xc17b2b,24) end
    end
end

-- The cab hangs below the trolley, the spreader stays clear of the service road.
local function trolley(k,h,load)
    k:box(0,h-1,0, 5.2,1.5,8.4,iron)
    k:box(0,h-3,3.8, 3.2,2.9,2.62,ochre)
    k:box(0,h-2.84,3.8, 3.29,1.55,2.71,M.glass+0x40585c)
    if k.detail < 2 then
        for a = -1,1,2 do k:box(a*1.44,h-2.82,5.17, 0.11,1.78,0.1,iron) end
    end
    spreader(k,h-1,Crane.hook,load)
end

-- The power cable leaves its reel above the bogie and rests beside the rail.
local function reel(k)
    k:rod(10.5,4.3,9.1, 10.72,4.3,9.1, 1.25,ochre,k.detail == 0 and 20 or 8)
    k:rod(10.72,4.3,9.1, 10.98,4.3,9.1, 1.05,black,k.detail == 0 and 20 or 8)
    k:box(10.5,3.1,9.1, 0.9,1.4,0.5,iron)
    if k.detail > 1 then return end
    k:rod(10.98,4.3,9.1, 11.04,4.3,9.1, 1.25,ochre,k.detail == 0 and 20 or 8)
    k:cord(0.045,black,{10.85,4.3,10.15, 10.9,0.5,10.4, 11.3,0.09,11.4, 11.3,0.09,19.4})
end

local function seat(h)
    return h == 32 and -52 or -34
end

-- Lamps hang below the portal and on the spreader.
function Crane.lights(renderer,x,z,h,power)
    renderer:light(x,9.4,z,24,0xffdcae,power*1.6,true)
    renderer:light(x+seat(h),Crane.hook-3.4,z,19,0xffe2b8,power*1.5,true)
end

function Crane.draw(k,h,load)
    local top = h+20
    for side = -1, 1, 2 do
        local z = side*3.48
        for s = -1, 1, 2 do
            bogie(k,s*10,side*7)
            k:tube(s*10,1.76,side*7, s*7,h,z, 1.09,0.85,4,oxide)
            k:rod(s*7,h,z, -5,top,z, 0.61,oxide)
            k:rod(s*9,11,side*6, -s*7,h-2,z, 0.33,iron)
        end
        k:box(-19.5,h,z, 81,1.64,1.02,oxide)
        k:box(-19.5,h+2.94,z, 81,0.51,0.57,oxide)
        k:rod(-5,top,z, -59,h+3,z, 0.19,iron)
        k:rod(-5,top,z, -34,h+3,z, 0.17,iron)
        k:rod(-5,top,z, 21,h+3,z, 0.23,iron)
        k:box(0,11,side*6, 19.3,1.31,1.62,oxide)
        k:box(side*10,0.058,0, 0.24,0.092,39,iron)
        if k.detail < 3 then
            for i = 0, 23 do
                local x = -60+3.375*i
                k:rod(x,h+i%2*3,z, x+3.375,h+3-i%2*3,z, 0.154,oxide)
            end
        end
        if k.detail < 2 then
            k:box(-7,top+0.61,z, 0.36,0.57,0.36,0x18e7442d)
            for i = -9, 9 do k:box(side*10,0.047,i*2, 2.15,0.052,0.31,black) end
            k:box(side*8.6,10.22,side*6, 1.26,0.31,0.96,0x18ffdb9a)
        end
    end
    for x = -60, 21, 9 do k:box(x,h+0.45,0, 0.57,0.58,7.3,iron) end
    k:box(-5,top,0, 4.4,0.84,8.14,oxide)
    k:box(15,h+3.78,0, 11.46,6.29,7.17,iron)
    k:box(15,h+6.84,0, 11.91,0.49,7.73,oxide)
    k:box(15,h+3.61,0, 11.5,0.56,7.23,ochre)
    reel(k)
    Stairs.draw(k,10,7,7,3.48,h)
    trolley(k:at(seat(h),0,0),h,load)
end

return Crane
