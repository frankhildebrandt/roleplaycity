local M = require("games.linden.scenery.materials")
local Rooms = require("games.linden.klint.window_rooms")
local levels = require("games.linden.klint.houses.levels")
local Masonry = require("games.linden.klint.houses.masonry")
local shades = {0x344656, 0x3e4e53, 0x42545b, 0x26373e, 0x495658, 0x373f42}

-- Keep a separate key per floor, bay and elevation so offices light up in small groups.
return function(face, b, low, top, side)
    local k, width = face.kit, face.half*2
    local factory = b.style == "loft" or b.style == "mill"
    local tower = b.style == "finance"
    local modern = tower and b.h < 150 and b.seed%7%2 == 0
    local floors = math.max(1, math.floor((top-low)/(factory and 4 or 3.2)+0.5))
    local step = (top-low)/floors
    local scheme = Masonry.scheme(b)
    local pitch = factory and 4 or scheme.ribbon and 3.75 or 2.85
    if k.detail >= 2 then pitch = tower and 4.2 or 5.2 end
    local count = math.max(2, math.floor(width/pitch))
    local gap = width/count
    local w = gap*(modern and 0.91 or factory and 0.79 or scheme.ribbon and 0.82 or 0.54)
    local h = step*(modern and 0.81 or 0.58)
    if not tower and k.detail<2 then Masonry.relief(face,top,count,gap,scheme,side) end
    local skin = face.color
    local plan = k.detail < 2 and Rooms.plan(b)
    local seed = b.seed+math.floor(face.offset*19)+math.floor(low)
    for floor = 1, floors do
        local y = low+(floor-0.5)*step
        if scheme.ribbon then
            face.color = scheme.frame
        elseif not tower and floors>=5 and floor==floors then
            face.color = scheme.base
        end
        face:row(y, h, count, gap, w, function(_, col)
            local key = math.floor(col*11 + seed + floor*7)
            if plan then return Rooms.tint(plan, key + (side and 43 or 0)) end
            local lit = (key*3+floor*floor)%13 < 3
            return (lit and M.lit or M.glass) + shades[key%#shades+1]
        end)
        if scheme.ribbon then face:fill(low+floor*step,skin) end
        if k.detail < 2 and not tower then
            levels(face,b,floor,floors,y,step,count,gap,w,h,side,scheme)
        elseif k.detail==2 and not tower and y<29 then
            local s = face.offset>0 and 1 or -1
            k:panel(0,y-h/2,face.offset+s*0.095,width,0.17,scheme.trim)
            if scheme.ribbon then
                for i=1,count do
                    k:panel((i-(count+1)/2)*gap,y,face.offset+s*0.09,0.14,h,scheme.frame)
                end
            end
        end
    end
    if not scheme.ribbon then face:fill(top) end
end
