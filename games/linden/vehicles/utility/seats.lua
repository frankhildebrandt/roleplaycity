local Panels = require("games.linden.vehicles.utility.panels")
local Inserts = require("games.linden.vehicles.utility.inserts")
local Seats = {}
local carbon, steel = 0x233039, 0x9ca5a3

-- Round the shoulders and headrests without adding a separate mesh per seat.
local function pad(g, level, x,y,z, w,h,d, color, angle, cut)
    if level ~= 0 then return g:box(x,y,z, w,h,d, color, 0,angle) end
    Inserts.pad(g, x,y,z, w,h,d, color, angle, cut, 2)
end

local function headrest(g, x, y, z, cloth, level)
    pad(g, level, x,y+1.204,z+0.217, 0.313,0.203,0.135, cloth,0.08,0.037)
    if level ~= 0 then return end
    for s = -1, 1, 2 do
        g:box(x+s*0.094,y+1.102,z+0.202, 0.018,0.085,0.018, steel)
    end
end

-- Keep the same hip and shoulder offsets as the seated player rig.
function Seats.pair(g, car, level, z, cloth, inset)
    local y = car.seatY
    for s = -1, 1, 2 do
        local x = s*car.seatX
        pad(g, level, x,y+0.773,z+0.177, 0.539,0.641,0.154, cloth,0.12,0.059)
        headrest(g, x,y,z, cloth, level)
        if level == 0 then
            g:box(x,y+0.31,z-0.047, 0.423,0.219,0.39, carbon)
            g:box(x,y+0.405,z-0.089, 0.543,0.129,0.521, cloth, 0,0.047)
            g:box(x,y+0.786,z+0.1, 0.376,0.548,0.03, inset, 0,0.12)
            g:box(x,y+1.204,z+0.151, 0.247,0.144,0.022, inset, 0,0.08)
            for sign = -1, 1, 2 do
                g:box(x+sign*0.204,y+0.77,z+0.086, 0.031,0.528,0.053, cloth, 0,0.12)
            end
        end
    end
end

function Seats.bench(g, car, level, z, cloth, inset)
    local y = car.seatY
    pad(g, level, 0,y+0.788,z+0.173, 1.37,0.626,0.162, cloth,0.136,0.058)
    if level == 0 then
        g:box(0,y+0.419,z-0.072, 1.362,0.135,0.503, cloth)
        for i = -1, 1 do
            g:box(i*0.455,y+0.799,z+0.089, 0.386,0.484,0.026, inset, 0,0.136)
        end
    end
    for s = -1, 1, 2 do headrest(g, s*0.466,y,z, cloth, level) end
end

-- Fold the side lining over the wheel housings and down to the centre footwell.
function Seats.lining(g, car, level, front, rear, x, y, color)
    local floor, step = car.seatY+0.2, 2*car.radius+0.074
    local clear = car.axle-car.radius-0.064
    local a, b = math.max(front,-clear), math.min(rear,clear)
    for s = -1, 1, 2 do
        Panels.side(g, s, {x,step,rear}, {x,y,rear}, {x,y,front}, {x,step,front}, carbon)
        Panels.side(g, s, {x,floor,b}, {x,step,b}, {x,step,a}, {x,floor,a}, carbon)
        Panels.side(g, s, {x,step,front}, {0.42,step,front}, {0.42,step,a}, {x,step,a}, carbon)
        Panels.side(g, s, {x,step,a}, {0.42,step,a}, {0.42,floor,a}, {x,floor,a}, carbon)
        if rear > b then
            Panels.side(g, s, {x,step,b}, {0.42,step,b}, {0.42,step,rear}, {x,step,rear}, carbon)
            Panels.side(g, s, {x,floor,b}, {0.42,floor,b}, {0.42,step,b}, {x,step,b}, carbon)
        end
        if level == 0 then
            g:box(s*(x-0.003),y-0.125,car.seatZ-0.14, 0.023,0.08,0.749, color)
            g:box(s*(x-0.04),y-0.294,car.seatZ-0.111, 0.086,0.047,0.483, carbon)
        end
    end
end

return Seats
