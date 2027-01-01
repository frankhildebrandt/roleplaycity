local M = require("games.linden.scenery.materials")
local Rooms = require("games.linden.klint.window_rooms")
local levels = require("games.linden.klint.houses.levels")
local Masonry = require("games.linden.klint.houses.masonry")
local Bays = require("games.linden.klint.houses.bays")
local Facade = require("games.linden.klint.towers.facade")
local shades = {0x344656, 0x3e4e53, 0x42545b, 0x26373e, 0x495658, 0x373f42}

-- Keep a separate key per floor, bay and elevation so offices light up in small groups. Walkable homes name their own pictures.
return function(face, b, low, top, side)
    local k, width = face.kit, face.half*2
    local tower = b.style == "finance"
    if tower and not b.residents then return Facade.wall(face,low,top,side) end
    local scheme = Masonry.scheme(b)
    local bays = Bays(b, width, top-low, k.detail >= 2 and not b.fine)
    local floors, step, count, gap, w, h = bays.floors, bays.step, bays.count, bays.gap, bays.width, bays.height
    local cuts = k.detail < 2 and b.cuts and b.cuts[side and "side" or face.offset > 0 and "front" or "rear"]
    if not tower and (k.detail<2 or b.fine) then Masonry.relief(face,top,count,gap,scheme,side) end
    local skin = face.color
    local plan = (k.detail < 2 or b.fine) and Rooms.plan(b)
    local seed = b.seed+math.floor(face.offset*19)+math.floor(low)
    for floor = 1, floors do
        local y = low+(floor-0.5)*step
        if scheme.ribbon then
            face.color = scheme.frame
        elseif not tower and floors>=5 and floor==floors then
            face.color = scheme.base
        end
        local open = cuts and cuts[floor]
        if open then
            local sill = y-h/2
            face:row((face.bottom+sill)/2, sill-face.bottom, count, gap, w, function(_, col)
                return not open[math.floor(col+(count+1)/2+0.5)] and face.color
            end)
        end
        local rooms = {}
        face:row(y, h, count, gap, w, function(_, col)
            if open and open[math.floor(col+(count+1)/2+0.5)] then return false end
            local key = math.floor(col*11 + seed + floor*7)
            if plan and b.pictures then return b.pictures(face.offset, side, floor, col*gap) end
            if plan then return Rooms.tint(plan, key + (side and 43 or 0), rooms) end
            local lit = (key*3+floor*floor)%13 < 3
            return (lit and M.lit or M.glass) + shades[key%#shades+1]
        end)
        if scheme.ribbon then face:fill(low+floor*step,skin) end
        if k.detail < 2 and not tower then
            levels(face,b,floor,floors,y,step,count,gap,w,h,side,scheme,open)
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
