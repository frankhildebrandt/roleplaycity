local M = require("games.linden.scenery.materials")
local Masonry = require("games.linden.klint.houses.masonry")
local Landings = require("games.linden.klint.houses.landings")
local Heads = require("games.linden.klint.houses.heads")
local Units = require("games.linden.klint.houses.units")
local iron, zinc = M.iron+0x2d3132, M.iron+0x666456
local limestone = M.concrete+0xc6b79f

-- From here on up a window only keeps its upright bar, the nearest level of detail alone, and its unit.
local high = 32

local function bars(k, x, y, z, w, h, key)
    local s = z > 0 and 1 or -1
    k:panel(x, y, z+s*0.053, 0.084, h, iron)
    if y > high then return end
    k:panel(x, y+h*0.17, z+s*0.042, w, 0.079, iron)
    if key%6==0 or key%11==0 then
        local drop = h*(key%6==0 and 0.25 or 0.52)
        k:panel(x,y+(h-drop)/2,z+s*0.026,w-0.052,drop,M.wear+(key%3==0 and 0x948368 or 0x5e635d))
    end
end

-- Sill and lintel. Where stone courses run around the house, they take the place of both.
local function trim(k, x, y, z, w, h, key, loft, scheme)
    local s = z > 0 and 1 or -1
    local close = k.detail == 0 and y <= 22
    if not scheme.courses then
        if close then k:box(x,y-h/2,z+s*0.06, w+0.24,0.132,0.34, scheme.trim)
        else k:panel(x,y-h/2,z+s*0.08,w+0.26,0.16,scheme.trim) end
    end
    if scheme.heads then Heads.draw(k,scheme.heads,x,y+h/2,z,w,scheme.trim,key)
    elseif close then k:panel(x,y+h/2,z+s*0.058, w+0.29,0.19, scheme.trim) end
    if close and loft then
        for t = -1, 1, 2 do k:panel(x+t*w/4,y,z+s*0.053, 0.06,h, iron) end
    end
end

-- Whatever hangs in the lower sash keeps clear of the stairs. Towards the top the units thin out.
local function fixture(k, x, y, z, w, h, kind, key, stairs, wall)
    if y > high and key%2 == 0 then return end
    if kind == "unit" and stairs and math.abs(x-stairs) <= (Landings.width+Units.width)/2 then return end
    if kind == "unit" then Units.draw(k,x,y-h/2,z,key,y > high)
    elseif kind and k.detail == 0 then Units.boards(k,x,y,z,w) end
    if k.detail == 0 and (kind == "unit" or key%8 == 3) then Units.streak(k,x,y-h/2-0.07,z,w,key,wall) end
end

-- A skipped window is a real door, closed for good or hidden by the next house.
return function(face, b, floor, floors, y, step, count, gap, w, h, side, scheme, skip)
    local k, z = face.kit, face.offset
    local loft = b.style == "loft" or b.style == "mill"
    local stairs = Landings.axis(face,b,floor,side,scheme)
    local barred = (b.residents or not scheme.painted) and (y < high or k.detail == 0)
    if y < high or scheme.walls then
        for i = 1, count do
            local x = (i-(count+1)/2)*gap
            if not (skip and skip(floor,i)) then
                if barred then bars(k,x,y,z,w,h,b.seed+floor*83+i*3+math.floor(z)) end
                if y < high then trim(k,x,y,z,w,h,b.seed+floor+i,loft,scheme) end
                local kind,key = Units.at(b,floor,i,z)
                if key then fixture(k,x,y,z,w,h,kind,key,stairs,scheme.field or face.color) end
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
