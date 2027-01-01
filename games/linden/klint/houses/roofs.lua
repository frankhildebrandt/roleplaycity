local Eaves = require("games.linden.klint.houses.eaves")
local M = require("games.linden.scenery.materials")
local iron, zinc = M.iron+0x343b3c, M.iron+0x6a6e69
local brick, timber = M.exterior(M.brick)+0x69382e, M.exterior(M.planks)+0x634637

local function cistern(k, b, y)
    local x, z = -b.w*0.24, b.d*0.18
    local sides = k.detail == 0 and 28 or k.detail == 1 and 16 or 8
    k:tube(x,y+2,z, x,y+5.9,z, 1.77,1.77,sides,timber)
    k:tube(x,y+5.9,z, x,y+7.13,z, 1.93,0,sides,zinc)
    if k.detail > 1 then
        k:box(x,y+1,z, 1.9,2,1.9, iron)
        return
    end
    for s = -1, 1, 2 do
        for t = -1, 1, 2 do
            k:box(x+s,y+1,z+t, 0.14,2,0.14, iron)
            k:tube(x+s,y,z+t, x-s,y+2,z+t, 0.056,0.056,4,iron)
        end
        k:box(x,y+1.93,z+s, 3.2,0.22,0.21, iron)
    end
    for i = 0, 3 do
        local h = y+2.18+i*1.14
        k:tube(x,h,z, x,h+0.107,z, 1.81,1.81,sides,iron)
    end
    k:tube(x,y,z, x,y+2,z, 0.18,0.18,6,zinc)
end

local function chimney(k, b)
    local x, z = -b.w/4, -b.d/4
    local y = b.h+14+b.seed%17
    local sides = k.detail == 0 and 24 or 10
    k:tube(x,b.h,z, x,y,z, 1.9,1.15,sides,brick)
    k:tube(x,y,z, x,y+1.1,z, 1.24,1.24,sides,iron)
    if k.detail > 1 then return end
    for i = 1, 3 do
        local h = b.h+(y-b.h)*i/4
        local r = 1.97-i*0.1875
        k:tube(x,h,z, x,h+0.24,z, r,r,sides,iron)
    end
    k:box(x,y+1.21,z, 0.19,0.24,0.19, 0x01e34330)
end

return function(k, b, color)
    local w, d, y = b.w, b.d, Eaves.draw(k, b, color)
    if b.style == "mill" then
        if b.seed%3 ~= 0 then chimney(k, b) end
        for i = -1, 1 do
            k:gable(0, i*d*0.29, w*0.84, d*0.26, y, y+1.88, color, M.roof+0x455356, true)
        end
        return
    end
    if b.style ~= "estate" and b.seed%4 == 1 then cistern(k, b, y) end
    local x, z = w*0.16, -d*0.19
    k:box(x,y+1.25,z, 4.2,2.5,5, color)
    if k.detail > 1 then return end
    k:box(x,y+2.58,z, 4.5,0.16,5.3, iron)
    k:box(x,y+1.09,z+2.565, 1.23,2.18,0.13, zinc)
    local vent = b.w < 18 and 2.8 or 3
    for i = 0, b.seed%3 do
        local u = x+i*2.7-2.7
        k:box(u,y+0.68,vent, 2.24,1.36,2.45, zinc)
        k:tube(u,y+1.36,vent, u,y+1.47,vent, 0.83,0.83,k.detail==0 and 20 or 8,iron)
        k:panel(u,y+0.76,vent+1.24, 1.87,0.78, iron)
    end
    if b.seed%3 == 0 then
        k:box(x,y+5,z, 0.065,5.1,0.065, zinc)
        for i = 0, 3 do k:box(x,y+7-i*0.42,z, 1.8-i*0.28,0.055,0.055, iron) end
    end
end
