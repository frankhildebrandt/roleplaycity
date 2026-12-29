local M = require("games.linden.scenery.materials")
local levels = require("games.linden.klint.houses.levels")
local shades = {0x344656, 0x3e4e53, 0x42545b, 0x26373e, 0x495658, 0x373f42}

-- Keep a separate key per floor, bay and elevation so offices light up in small groups.
return function(face, b, low, top, side)
    local k, width = face.kit, face.half*2
    local factory = b.style == "loft" or b.style == "mill"
    local tower = b.style == "finance"
    local modern = tower and b.h < 150 and b.seed%7%2 == 0
    local floors = math.max(1, math.floor((top-low)/(factory and 4 or 3.2)+0.5))
    local step = (top-low)/floors
    local pitch = factory and 4 or 2.85
    if k.detail >= 2 then pitch = tower and 4.2 or 5.2 end
    local count = math.max(2, math.floor(width/pitch))
    local gap = width/count
    local w = gap*(modern and 0.91 or factory and 0.79 or 0.54)
    local h = step*(modern and 0.81 or 0.58)
    local seed = b.seed+math.floor(face.offset*19)+math.floor(low)
    for floor = 1, floors do
        local y = low+(floor-0.5)*step
        face:row(y, h, count, gap, w, function(_, col)
            local key = math.floor(col*11 + seed + floor*7)
            local lit = (key*3+floor*floor)%13 < 3
            return (lit and M.lit or M.glass) + shades[key%#shades+1]
        end)
        if k.detail < 2 and not tower then
            levels(face,b,floor,floors,y,step,count,gap,w,h,side)
        end
    end
    face:fill(top)
end
