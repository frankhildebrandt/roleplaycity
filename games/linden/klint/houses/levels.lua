local M = require("games.linden.scenery.materials")
local Masonry = require("games.linden.klint.houses.masonry")
local Frame = require("games.linden.scenery.buildings.coastline.frame")
local iron, zinc = M.iron+0x2d3132, M.iron+0x666456
local stone = M.exterior(M.concrete)+0xa49a86
local limestone = M.concrete+0xc6b79f
local wood = M.exterior(M.planks)+0x73593b
local deckWidth, unitWidth = 4.4, 0.96

-- Reserve the same strip for the flights and rails on both window meshes.
local function escapeAxis(face, b, floor, side, scheme)
    if side or b.residents and (face.offset<0 or b.style~="tenement") then return end
    if face.offset<0 then
        if b.style=="estate" and not scheme.ribbon and floor<=8 then return 0 end
    elseif b.style=="tenement" or b.style=="loft" and b.seed%3==0 then
        return (b.seed%3-1)*face.half*0.45
    end
end

-- The two stair flights change direction on alternate landings.
local function escape(k, x, y, z, step, floor, floors, sill)
    local dir = floor%2 == 0 and 1 or -1
    local b = k.b
    local signs = b.shop or z>0 and (b.store or b.rebuilt or b.style=="tenement")
    local loading = z>0 and b.style=="loft"
    if z<0 then k,z,floors = Frame.turn(Frame.turn(k)),-z,math.min(8,floors) end
    k:box(x,y,z+0.69, deckWidth,0.12,1.52, iron)
    k:box(x,y+1,z+1.41, deckWidth,0.07,0.07, iron)
    for i = -3, 3 do k:box(x+i*0.71,y+0.5,z+1.41, 0.051,1,0.051, iron) end
    for s = -1, 1, 2 do
        k:box(x+s*2.15,y+1,z+0.7, 0.067,0.067,1.4, iron)
        k:box(x+s*2.15,y+0.49,z+0.02, 0.06,1,0.06, iron)
        -- Hang above signs and the central shutter, leaving the outer studio display free.
        local at = x+s*2
        local hang = floor==1 and (signs or loading and math.abs(at)<3.25)
        k:tube(at,y+(hang and sill-0.16 or -0.8),z, at,y,z+1.29, 0.055,0.055,4,iron)
    end
    if floor == floors then return end
    for s = -1, 1, 2 do
        local d = z+0.71+s*0.42
        k:tube(x-1.6*dir,y,d, x+1.6*dir,y+step,d, 0.092,0.092,4,iron)
        k:tube(x-1.6*dir,y+1,d, x+1.6*dir,y+step+1,d, 0.044,0.044,4,iron)
    end
    if k.detail > 0 then
        k:box(x,y+step/2,z+0.71, math.sqrt(3.2^2+step^2),0.11,0.81,zinc,dir*math.atan(step/3.2))
        return
    end
    for i = 1, 12 do
        k:box(x+(i/13-0.5)*3.2*dir,y+step*i/13,z+0.71, 0.26,0.05,0.83, zinc)
    end
end

local function balcony(k, x, y, z, w, grand)
    k:box(x,y,z+0.58, w,0.21,1.42, grand and limestone or stone)
    k:box(x,y+1.04,z+1.21, w,0.064,0.11, iron)
    if grand then
        for i = -5, 5 do k:box(x+i*w/10.25,y+0.56,z+1.21, 0.047,0.96,0.047, iron) end
    else
        k:box(x,y+0.505,z+1.21, w,0.8,0.13, zinc)
    end
    for s = -1, 1, 2 do
        k:box(x+s*w/2,y+0.52,z+0.56, 0.105,1.02,1.31, grand and limestone or zinc)
    end
end

local function sash(k, x, y, z, w, h, key, rough, loft, trim, stairs)
    local s = z > 0 and 1 or -1
    k:panel(x, y+h*0.17, z+s*0.042, w, 0.079, iron)
    k:panel(x, y, z+s*0.053, 0.084, h, iron)
    if key%6==0 or key%11==0 then
        local drop = h*(key%6==0 and 0.25 or 0.52)
        k:panel(x,y+(h-drop)/2,z+s*0.026,w-0.052,drop,M.wear+(key%3==0 and 0x948368 or 0x5e635d))
    end
    local unit = rough and key%7==0 and y<=22 and (not stairs or math.abs(x-stairs)>(deckWidth+unitWidth)/2)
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
    local stairs = escapeAxis(face,b,floor,side,scheme)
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
    local half = face.half
    local landing = y-step/2
    if stairs then
        escape(k,stairs,landing,z,step,floor,floors,(step-h)/2)
    elseif not side and z>0 and not b.residents and (b.style=="estate" or b.style=="luxury") then
        local grand = b.style == "luxury"
        if grand and (floor+b.seed)%3 ~= 0 then return end
        for s = -1, 1, 2 do balcony(k,s*half*0.6,landing,z,half*0.51,grand) end
    end
end
