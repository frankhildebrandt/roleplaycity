local M = require("games.linden.scenery.materials")
local Masonry = require("games.linden.klint.houses.masonry")
local Landings = require("games.linden.klint.houses.landings")
local iron, zinc = M.iron+0x2d3132, M.iron+0x666456
local stone = M.exterior(M.concrete)+0xa49a86
local limestone = M.concrete+0xc6b79f
local wood = M.exterior(M.planks)+0x73593b
local unitWidth = 0.96

local function sash(k, x, y, z, w, h, key, rough, loft, trim, stairs)
    local s = z > 0 and 1 or -1
    k:panel(x, y+h*0.17, z+s*0.042, w, 0.079, iron)
    k:panel(x, y, z+s*0.053, 0.084, h, iron)
    if key%6==0 or key%11==0 then
        local drop = h*(key%6==0 and 0.25 or 0.52)
        k:panel(x,y+(h-drop)/2,z+s*0.026,w-0.052,drop,M.wear+(key%3==0 and 0x948368 or 0x5e635d))
    end
    local unit = rough and key%7==0 and y<=22 and (not stairs or math.abs(x-stairs)>(Landings.width+unitWidth)/2)
    if k.detail > 0 or y > 22 then
        k:panel(x,y-h/2,z+s*0.08,w+0.26,0.16,trim)
        if not unit then return end
        k:box(x,y-h/2+0.22,z+s*0.24,0.91,0.48,0.56,stone)
        k:panel(x,y-h/2+0.22,z+s*0.53,0.66,0.31,iron)
        return
    end
    k:box(x,y-h/2,z+s*0.06, w+0.24,0.132,0.34, trim)
    k:panel(x,y+h/2,z+s*0.058, w+0.29,0.19, trim)
    if loft then
        for t = -1, 1, 2 do k:panel(x+t*w/4,y,z+s*0.053, 0.06,h, iron) end
    elseif rough and key%9 == 0 then
        for i = 1, 3 do
            k:box(x,y-0.91+0.46*i,z+s*0.11, w+0.41,0.21,0.064, wood, (i-2)*0.18)
        end
    elseif unit then
        k:box(x,y-h/2+0.29,z+s*0.28, unitWidth,0.52,0.54, stone)
        for i = 1, 4 do k:panel(x,y-h/2+0.07+0.087*i,z+s*0.56, 0.82,0.04, iron) end
    end
end

return function(face, b, floor, floors, y, step, count, gap, w, h, side, scheme, open)
    local k, z = face.kit, face.offset
    local rough = b.style == "estate" or b.style == "tenement"
    local loft = b.style == "loft" or b.style == "mill"
    local stairs = Landings.axis(face,b,floor,side,scheme)
    if y < 32 then
        for i = 1, count do
            local x = (i-(count+1)/2)*gap
            if not (open and open[i]) then
                sash(k,x,y,z,w,h,b.seed+floor*83+i*3+math.floor(z),rough,loft,scheme.trim,stairs)
            end
        end
    end
    if b.style == "luxury" and (floor == 1 or floor == floors) then
        local at = y + (floor == 1 and -0.39 or 0.39)*step
        Masonry.band(face,side,at,0.21,0.102,0.238,0.14,limestone)
        Masonry.band(face,side,at+0.145,0.08,0.083,0.277,0.16,zinc)
    end
    if scheme.ribbon then
        Masonry.band(face,side,y-h/2-0.12,0.18,0.125,0.245,0.14,scheme.trim)
    end
end
