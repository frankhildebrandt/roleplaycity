-- Fire escapes and balconies in front of the upper storeys.
local M = require("games.linden.scenery.materials")
local Frame = require("games.linden.scenery.buildings.coastline.frame")
local Landings = {width=4.4}
local iron, zinc = M.iron+0x2d3132, M.iron+0x666456
local stone = M.exterior(M.concrete)+0xa49a86
local limestone = M.concrete+0xc6b79f

-- Reserve the same strip for the flights and rails on every window mesh.
function Landings.axis(face, b, floor, side, scheme)
    if side or b.residents and (face.offset<0 or b.style~="tenement") then return end
    if face.offset<0 then
        if b.style=="estate" and not scheme.ribbon and floor<=8 then return 0 end
    elseif b.style=="tenement" or b.style=="loft" and b.seed%3==0 then
        return (b.seed%3-1)*face.half*0.45
    end
end

local function posts(k, x, y, z, hang)
    for i = -3, 3 do k:box(x+i*0.71,y+0.5,z+1.41, 0.051,1,0.051, iron) end
    for s = -1, 1, 2 do
        k:box(x+s*2.15,y+1,z+0.7, 0.067,0.067,1.4, iron)
        k:box(x+s*2.15,y+0.49,z+0.02, 0.06,1,0.06, iron)
        k:tube(x+s*2,y+hang(x+s*2),z, x+s*2,y,z+1.29, 0.055,0.055,4,iron)
    end
end

local function stringers(k, x, y, z, step, dir)
    for s = -1, 1, 2 do
        local d = z+0.71+s*0.42
        k:tube(x-1.6*dir,y,d, x+1.6*dir,y+step,d, 0.092,0.092,4,iron)
        k:tube(x-1.6*dir,y+1,d, x+1.6*dir,y+step+1,d, 0.044,0.044,4,iron)
    end
end

-- The two stair flights change direction on alternate landings. From the third level of detail on the landings, their
-- handrails and the flights remain.
local function escape(k, x, y, z, step, floor, floors, sill)
    local dir = floor%2 == 0 and 1 or -1
    local b = k.b
    local signs = b.shop or z>0 and (b.store or b.rebuilt or b.style=="tenement")
    local loading = z>0 and b.style=="loft"
    if z<0 then k,z,floors = Frame.turn(Frame.turn(k)),-z,math.min(8,floors) end
    k:box(x,y,z+0.69, Landings.width,0.12,1.52, iron)
    k:box(x,y+1,z+1.41, Landings.width,0.07,0.07, iron)
    if k.detail < 2 then
        -- Hang above signs and the central shutter, leaving the outer studio display free.
        posts(k,x,y,z,function(at)
            return floor==1 and (signs or loading and math.abs(at)<3.25) and sill-0.16 or -0.8
        end)
    end
    if floor == floors then return end
    if k.detail < 2 then stringers(k,x,y,z,step,dir) end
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
    if not grand then
        k:box(x,y+0.505,z+1.21, w,0.8,0.13, zinc)
    elseif k.detail < 2 then
        for i = -5, 5 do k:box(x+i*w/10.25,y+0.56,z+1.21, 0.047,0.96,0.047, iron) end
    end
    for s = -1, 1, 2 do
        k:box(x+s*w/2,y+0.52,z+0.56, 0.105,1.02,1.31, grand and limestone or zinc)
    end
end

-- One storey of one elevation, with the middle of its windows at height y.
function Landings.draw(face, b, floor, bays, y, side, scheme)
    local k, z, landing = face.kit, face.offset, y-bays.step/2
    local stairs = Landings.axis(face,b,floor,side,scheme)
    if stairs then
        escape(k,stairs,landing,z,bays.step,floor,bays.floors,(bays.step-bays.height)/2)
    elseif not side and z>0 and not b.residents and (b.style=="estate" or b.style=="luxury") then
        local grand = b.style == "luxury"
        if grand and (floor+b.seed)%3 ~= 0 then return end
        for s = -1, 1, 2 do balcony(k,s*face.half*0.6,landing,z,face.half*0.51,grand) end
    end
end

return Landings
