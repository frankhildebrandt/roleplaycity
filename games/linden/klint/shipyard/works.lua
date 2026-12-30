local M = require("games.linden.scenery.materials")
local iron, oxide = M.iron+0x323837, M.iron+0x753d30
local brick, zinc = M.exterior(M.brick)+0x754334, M.iron+0x7d8079
local pane = M.glass+0x36464c

local function chimney(k,x,z,y,h)
    local sides = k.detail == 0 and 32 or k.detail == 1 and 16 or 9
    k:post(x,y,z,1.96,h,brick,1.24,sides)
    k:post(x,y+h-5,z,1.54,2.4,0x9b9480,1.49,sides)
    k:post(x,y+h-0.8,z,1.45,0.96,iron,1.52,sides)
    k:post(x,y+h+0.12,z,1.24,0.06,0x1e1e1e,1.24,sides)
    k:box(x,y+h+0.37,z,0.31,0.46,0.31,0x18ff4923)
    if k.detail > 1 then return end
    for i = 1,4 do
        local r = 2.06-i*0.14
        k:post(x,y+h*i/5,z,r,0.23,iron,r,sides)
    end
    k:post(x+2.01,y,z,0.131,h-1,zinc)
end

local function wall(k,w,d,h)
    local bays = math.max(2,math.floor(w/5.4))
    local span = w/bays
    local z = d/2
    for i = 1,bays do
        local x = -w/2+span*(i-0.5)
        k:box(x,h-3.54,z,span-0.42,3.8,0.19,pane)
        if k.detail < 2 then
            k:box(x-span/2,h/2,z,0.41,h-0.04,0.57,oxide)
            k:box(x,h-3.41,z+0.12,span,0.098,0.08,iron)
            for s = -1,1 do k:box(x+s*span/4,h-3.54,z+0.12,0.087,3.8,0.08,iron) end
            if h > 16 then k:box(x,h-9.85,z,span-0.53,3.31,0.17,pane) end
        end
    end
    k:box(0,3.02,z,7.23,6,0.24,iron)
    k:box(0,6.26,z+0.63,8.48,0.29,1.68,oxide)
    if k.detail == 0 then
        for i = 1,16 do k:box(0,i*0.36,z+0.14,7.03,0.032,0.12,zinc) end
        for s = -1,1,2 do k:box(s*3.71,2.77,z+0.21,0.27,5.51,0.42,0x9e672c) end
        k:box(0,6.1,z+0.92,2.11,0.12,0.24,0x18ffce8b)
    end
end

-- A bank of rooftop monitors lights the fitting shops below the chimney stacks.
return function(k,p)
    local w,d,h = p.w-5,p.d-5,p.h
    k:box(0,h/2,0,w,h,d,brick)
    k:box(0,h,0,w+0.58,0.59,d+0.58,iron)
    for i = 1,math.floor(d/7) do
        local z = i*7-d/2-3.5
        k:box(0,h+1.27,z,w-4,2.32,3.91,pane)
        k:box(0,h+2.57,z,w-3.39,0.36,4.27,zinc)
    end
    if h >= 22 then
        chimney(k,w/2-3,-d/2+4,h,31)
        chimney(k,w/2-3,-d/2+10,h,26)
    end
    if k.detail == 3 then return end
    for turn = 0,3 do
        local side = turn%2 == 1
        wall(k:at(0,0,0,90*turn),side and d or w,side and w or d,h)
    end
end
