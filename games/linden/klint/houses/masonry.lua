local M = require("games.linden.scenery.materials")
local Drain = require("games.linden.klint.houses.drain")
local Looks = require("games.linden.klint.quarters.looks")
local schemes = require("games.linden.klint.houses.schemes")
local Masonry = {}
local iron, bronze = M.iron+0x353c3e, M.iron+0x806444

-- Bricks of another batch close the windows that nobody needs any more.
Masonry.infill = M.exterior(M.brick)+0x6a5347

function Masonry.scheme(b)
    if Looks[b.address] then return Looks[b.address] end
    local list = b.residents and schemes.residents[b.style] or schemes[b.style]
    return list[math.floor(b.seed/23)%#list+1]
end

-- Picks one of several wall colours. The houses of one frontage share theirs.
function Masonry.finish(b, palette)
    local finish = b.frontage and b.frontage.seed or b.seed+math.floor(b.seed/31)
    return palette[finish%#palette+1]
end

-- The same material, lighter or darker.
function Masonry.shade(color, share)
    local function part(unit) return math.min(255,math.floor(math.floor(color/unit)%256*share+0.5))*unit end
    return color-color%0x1000000+part(65536)+part(256)+part(1)
end

-- Tells which share of the windows or stones a seed picks, from 0 to 999.
function Masonry.roll(key)
    return (key*key*47+key*101)%65521%1000
end

-- A stone on the wall. From the third level of detail on it only keeps what shows from the street: its face and either
-- the two flanks of a pier or the underside of a course.
local function course(k, x, y, z, w, h, d, color, pier)
    if k.detail~=2 then return k:box(x,y,z,w,h,d,color) end
    k:panel(x,y,z+(z>0 and 1 or -1)*d/2,w,h,color)
    local left,right,low,high,back,front = x-w/2,x+w/2,y-h/2,y+h/2,z-d/2,z+d/2
    if pier then
        for s=-1,1,2 do
            local u,near,far = x+s*w/2,z+s*d/2,z-s*d/2
            k:tri(u,low,near,u,low,far,u,high,far,color)
            k:tri(u,low,near,u,high,far,u,high,near,color)
        end
    else
        k:tri(left,low,back,right,low,back,right,low,front,color)
        k:tri(left,low,back,right,low,front,left,low,front,color)
    end
end

-- The front and rear cover both corners. Butt the shorter returns against
-- their inside edges. Paired plots have just 34 cm between wall planes.
function Masonry.band(face, side, y, height, inset, projection, slim, color)
    local k, z = face.kit, face.offset
    local flank = k.b.w < 18 and slim or projection
    local width = 2*(face.half+(side and -inset or flank))
    local out = side and flank or projection
    course(k,0,y,z+(z>0 and 1 or -1)*(out-inset)/2,width,height,out+inset,color)
end

local function stands(i, count, scheme)
    if scheme.axes then return math.min(i,count-i)%scheme.axes==0 end
    return i%scheme.piers==0
end
Masonry.stands = stands

-- Pronounced shadow lines and piers wrap all elevations. A blind wall towards the neighbour only keeps the lines.
function Masonry.relief(face, top, bays, scheme, side, blind)
    local k, z = face.kit, face.offset
    local s = z>0 and 1 or -1
    local shallow = side and k.b.w < 18
    local rise, count, gap = top-4.12, bays.count, bays.gap
    local width, pier = 0.39, scheme.frame
    if scheme.field or scheme.ribbon and scheme.axes then width, pier = (gap-bays.width)*0.78, face.color end
    if scheme.piers and not blind then
        local corner = face.half-(side and 0.38 or 0.25)
        for i=0,count do
            local endBay = i==0 or i==count
            if endBay or stands(i,count,scheme) then
                local x = endBay and (i==0 and -1 or 1)*corner or (i-count/2)*gap
                course(k,x,4.12+rise/2,z+s*0.06,endBay and 0.49 or width,rise,shallow and 0.14 or 0.36,pier,true)
                course(k,x,top-0.51,z+s*(shallow and 0.06 or 0.14),math.max(0.62,width+0.02),0.46,shallow and 0.18 or 0.42,scheme.trim)
            end
        end
    end
    for floor=scheme.belt or bays.floors,bays.floors-1,scheme.belt or 1 do
        Masonry.band(face,side,4.12+floor*bays.step,0.34,0.11,0.26,0.14,scheme.trim)
    end
    Masonry.band(face,side,top-0.19,0.33,0.145,0.365,0.16,scheme.trim)
    Masonry.band(face,side,top-0.42,0.13,0.12,0.295,0.135,scheme.frame)
    Masonry.band(face,side,3.8,0.17,0.12,0.25,0.14,scheme.frame)
    if k.detail>0 or blind then return end
    if not side and z>0 then return Drain.draw(k,z,top,scheme) end
    local pipe = face.half-0.69
    local drain = z+s*(shallow and 0.07 or 0.16)
    k:box(pipe,top/2,drain,0.113,top-0.5,0.135,scheme.drain or iron)
    for y=0.76,math.min(19,top-0.5),3 do
        k:box(pipe,y,drain,0.176,0.077,0.19,scheme.drain or bronze)
    end
end

return Masonry
