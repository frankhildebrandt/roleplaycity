local M = require("games.linden.scenery.materials")
local Rooms = require("games.linden.klint.window_rooms")
local iron, copper = M.iron+0x282e2e, M.iron+0x49625a
local brownstone = M.exterior(M.concrete)+0x714939

-- Paired corbels support a projecting sheet-metal cornice.
local function brownstoneFlats(k, f)
    local top, z, w = 4.12+f.rise, f.z, f.half*2
    k:box(0,top-0.18,z+0.21, w,0.42,0.79,f.paint)
    k:box(0,top+0.08,z+0.37, w+0.15,0.15,1.05,copper)
    k:box(0,4.19,z+0.07, w,0.24,0.61,brownstone)
    for s = -1, 1, 2 do
        local x = s*(f.half-0.34)
        k:box(x,4.09+f.rise/2,z+0.06, 0.63,f.rise,0.54,brownstone)
        if k.detail == 0 then
            for i = 0, 7 do
                k:box(x,4.43+i*0.49,z+0.09, 0.78,0.43,0.61,brownstone)
            end
        end
    end
    if k.detail > 0 then return end
    for i = 0, math.floor(w/f.gap+0.5) do
        local x = (i*f.gap-f.half)*0.94
        for s = -1, 1, 2 do
            k:box(x+s*0.167,top-0.45,z+0.26, 0.18,0.52,0.77,f.paint)
        end
    end
end

-- A stack of metal-clad oriels replaces the outer sash opposite the stair.
local function bayFlats(k, f)
    local x, z, w = f.x, f.z, f.gap*0.79
    local height = f.rise-0.46
    k:box(x,4.16+height/2,z+0.29, w,height,0.94,f.paint)
    k:box(x,4.17,z+0.36, w+0.21,0.28,1.07,f.trim)
    k:box(x,4.12+height,z+0.39, w+0.23,0.24,1.11,iron)
    for floor = 1, f.floors do
        local y = 4.12+(floor-0.5)*f.step
        k:panel(x,y,z+0.78, w-0.33,f.step*0.56,Rooms.tint(Rooms.plan(k.b),f.seed+floor))
        k:panel(x,y,z+0.81, 0.089,f.step*0.56,iron)
        if k.detail == 0 then
            k:panel(x,y+0.32,z+0.82, w-0.31,0.071,iron)
            k:box(x,y-f.step*0.28,z+0.72, w+0.09,0.127,0.37,f.trim)
        end
    end
    return 0.8
end

local function decoFlats(k, f)
    local top, z = 4.12+f.rise, f.z
    for i = -2, 2 do
        local h = 1.94-math.abs(i)*0.6
        k:box(i*1.12,top+h/2-0.36,z-0.18, 1.12,h,1.09,f.base)
        k:box(i*1.12,top+h-0.36,z-0.15, 1.21,0.14,1.21,copper)
    end
    for s = -1, 1, 2 do
        local x = s*(f.half-f.gap)
        k:box(x,4.16+f.rise/2,z+0.11, 0.65,f.rise,0.62,f.paint)
        k:box(x,4.39+f.rise/2,z+0.41, 0.18,f.rise+0.39,0.21,f.trim)
        if k.detail == 0 then
            for i = 1, math.min(8,f.floors)-1 do
                local y = 4.12+i*f.step
                for dir = -1, 1, 2 do
                    k:box(x+dir*0.25,y,z+0.449, 0.63,0.12,0.099,copper,dir*0.57)
                end
            end
        end
    end
end

local function railroadFlats(k, f)
    local z = f.z
    local side = f.x > 0 and 1 or -1
    local x = side*(f.half-0.34)
    k:box(x,4.55+f.rise/2,z+0.04, 0.65,f.rise+0.85,0.72,M.salt+0x58372d)
    k:box(x,4.95+f.rise,z+0.07, 0.8,0.24,0.88,f.trim)
    for i = 1, math.min(8,f.floors) do
        local y = 4.12+(i-0.18)*f.step
        local w = f.gap*0.73
        k:box(f.x,y,z+0.15, w,0.2,0.59,f.paint)
        if k.detail == 0 then
            for s = -1, 1, 2 do
                k:box(f.x+s*(w/2-0.16),y-0.17,z+0.08, 0.19,0.29,0.42,f.trim)
            end
            k:box(f.x,y+0.09,z+0.18, w+0.15,0.086,0.66,f.trim)
            k:box(f.x,y,z+0.41, 0.31,0.32,0.18,f.base)
        end
    end
end

return {
    {kind = "brownstone apartments", draw = brownstoneFlats},
    {kind = "bay window apartments", draw = bayFlats},
    {kind = "art deco apartments", draw = decoFlats},
    {kind = "railroad flats", draw = railroadFlats},
}
