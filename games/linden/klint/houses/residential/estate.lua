local M = require("games.linden.scenery.materials")
local Rooms = require("games.linden.klint.window_rooms")
local concrete = M.exterior(M.concrete)+0x757367
local wood = M.exterior(M.planks)+0x71533d
local steel = M.iron+0x353c3e

-- Half-landings show through a continuous strip of stairwell glass.
local function stairTower(k, f)
    local z = f.z
    local w = math.min(5.2,f.half*0.56)
    k:box(0,4.52+f.rise/2,z+0.32, w,f.rise+0.81,1.08,f.base)
    k:box(0,4.98+f.rise,z+0.38, w+0.26,0.19,1.34,steel)
    for s = -1, 1, 2 do
        k:box(s*(w/2-0.09),4.5+f.rise/2,z+0.81, 0.21,f.rise+0.8,0.43,f.paint)
    end
    for i = 1, f.floors do
        local y = 4.12+(i-0.5)*f.step
        k:panel(0,y,z+0.89, w-0.46,f.step-0.23,Rooms.tint(Rooms.stairs,f.seed+i))
        k:panel(0,y,z+0.92, 0.13,f.step,steel)
        if k.detail == 0 then
            k:box(0,y,z+0.93, w-0.26,0.14,0.13,concrete)
        end
    end
end

local function gardenBlock(k, f)
    local z = f.z
    local w = f.half*0.51
    for s = -1, 1, 2 do
        local x = s*f.half*0.6
        k:box(x,f.rise+3.99,z+0.56, w+0.32,0.22,1.73,wood)
        for t = -1, 1, 2 do
            k:box(x+t*w/2,4.12+f.rise/2,z+1.16, 0.16,f.rise,0.18,wood)
        end
        for i = 1, f.floors do
            local y = 4.12+(i-1)*f.step
            k:panel(x,y+0.5,z+1.192, w-0.17,0.75,f.paint)
            if k.detail == 0 and x ~= f.x and (i+f.seed+s)%3 == 0 then
                local u = x+s*(w/2-0.66)
                k:box(u,y+1,z+1.19, 1.09,0.29,0.39,wood)
                k:box(u,y+1.2,z+1.22, 1.02,0.27,0.42,M.leaves+0x434e2c)
                k:box(u+s*0.28,y+0.89,z+1.42, 0.32,0.71,0.19,M.leaves+0x30452b)
            end
        end
    end
end

-- Double-height frames group alternating pairs of balconies.
local function duplexes(k, f)
    local z = f.z
    local w = f.half*0.51
    for s = -1, 1, 2 do
        local x = s*f.half*0.6
        for i = 0, f.floors-1, 2 do
            local y = 4.12+i*f.step
            local height = math.min(2,f.floors-i)*f.step
            local dir = i%4 == 0 and s or -s
            local edge = x+dir*(w/2+0.09)
            k:box(edge,y+height/2,z+0.58, 0.27,height-0.08,1.45,f.paint)
            if k.detail == 0 then
                k:box(x,y,z+0.61, w+0.52,0.28,1.63,concrete)
                k:panel(x,y+0.52,z+1.19, w-0.21,0.72,wood)
                if y < 15 then
                    k:box(x-dir*(w/2-0.08),y+height/2,z+1.23, 0.096,height,0.15,steel)
                end
            else
                k:panel(x,y,z+1.21, w+0.52,0.28,concrete)
            end
        end
    end
end

local function slab(k, f)
    local z = f.z
    local span = f.half*1.78
    local stride = 2+math.floor(f.seed/67)%2
    for s = -1, 1, 2 do
        k:box(s*span/2,4.12+f.rise/2,z+0.55, 0.29,f.rise,1.34,concrete)
    end
    k:box(0,3.98+f.rise,z+0.58, span+0.46,0.31,1.61,f.paint)
    for i = 0, f.floors-1, stride do
        local y = 4.12+i*f.step
        k:box(0,y,z+0.56, span+0.48,0.29,1.52,concrete)
        if k.detail == 0 then
            k:box(0,y-0.04,z+1.34, span+0.53,0.12,0.076,f.paint)
        end
    end
end

return {
    {kind = "stair tower apartments", draw = stairTower},
    {kind = "garden co-op", draw = gardenBlock},
    {kind = "duplex apartments", draw = duplexes},
    {kind = "slab block", draw = slab},
}
