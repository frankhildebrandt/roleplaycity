local M = require("games.linden.scenery.materials")
local Drain = require("games.linden.klint.houses.drain")
local Looks = require("games.linden.klint.quarters.looks")
local Masonry = {}
local iron, bronze = M.iron+0x353c3e, M.iron+0x806444
local stone, render, brick = M.exterior(M.concrete), M.exterior(M.plaster), M.exterior(M.brick)
local limestone, ash, buff = stone+0xb5a991, stone+0x595850, render+0xc1ac89

-- Bricks of another batch close the windows that nobody needs any more.
Masonry.infill = brick+0x6a5347

-- The street wall, upper storeys and exposed structure age differently. A field is the panel between the windows of two
-- storeys, which joins them to tall slots between piers in the colour of the wall. A belt is the number of storeys from one course to the next.
local schemes = {
    estate = {
        {base=M.salt+0x704238, trim=stone+0xada08b, frame=iron, ribbon=true},
        {base=stone+0x615849, trim=render+0xc2b59b, frame=stone+0x6f6658, piers=1, field=brick+0x5d372b},
        {base=M.salt+0x573832, trim=stone+0x948975, frame=M.iron+0x3e5554, ribbon=true},
        {base=brick+0x48322e, trim=limestone, frame=brick+0x713b2c, piers=1, field=stone+0x8a8172},
    },
    tenement = {
        {base=M.salt+0x523e36, trim=limestone, frame=brick+0x5a3226, piers=2},
        {base=brick+0x492c25, trim=stone+0xb39772, frame=iron, belt=2},
        {base=render+0x706151, trim=ash, frame=brick+0x663829, piers=1, field=render+0x8b7a66},
    },
    mill = {
        {base=ash, trim=M.iron+0x854531, frame=iron, piers=1},
        {base=M.salt+0x4a3531, trim=stone+0x938872, frame=stone+0x827766, ribbon=true},
    },
    loft = {
        {base=M.iron+0x30403e, trim=buff, frame=brick+0x63372a, piers=1},
        {base=ash, trim=stone+0xa39477, frame=iron, piers=2},
        {base=M.salt+0x583533, trim=limestone, frame=render+0xaa9b80, piers=1},
    },
    luxury = {
        {base=stone+0x837362, trim=limestone, frame=stone+0xb8ab93, piers=1, field=0x4f4a42},
        {base=stone+0xb6a789, trim=stone+0xd3c5a9, frame=stone+0xa59a86, piers=1, field=0x5d4a3e},
        {base=stone+0x58534a, trim=buff, frame=bronze, belt=3},
    },
    quay = {
        {base=ash, trim=stone+0x988b72, frame=brick+0x572e21, piers=1, field=stone+0x6d6658},
        {base=M.salt+0x673c2e, trim=stone+0xb3a081, frame=iron, piers=1},
    },
    finance = {
        {base=stone+0x474a48, trim=bronze, frame=iron},
        {base=stone+0x978c77, trim=limestone, frame=bronze},
    },
}

function Masonry.scheme(b)
    if Looks[b.address] then return Looks[b.address] end
    local list = schemes[b.style]
    return list[math.floor(b.seed/23)%#list+1]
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

-- Pronounced shadow lines and piers wrap all four elevations, including the alley.
function Masonry.relief(face, top, bays, scheme, side)
    local k, z = face.kit, face.offset
    local s = z>0 and 1 or -1
    local shallow = side and k.b.w < 18
    local rise, count, gap = top-4.12, bays.count, bays.gap
    local width, pier = 0.39, scheme.frame
    if scheme.field then width, pier = (gap-bays.width)*0.78, face.color end
    if scheme.piers then
        local corner = face.half-(side and 0.38 or 0.25)
        for i=0,count do
            local endBay = i==0 or i==count
            if endBay or i%scheme.piers==0 then
                local x = endBay and (i==0 and -1 or 1)*corner or (i-count/2)*gap
                course(k,x,4.12+rise/2,z+s*0.06,endBay and 0.49 or width,rise,shallow and 0.14 or 0.37,pier,true)
                course(k,x,top-0.51,z+s*(shallow and 0.06 or 0.14),math.max(0.62,width),0.46,shallow and 0.18 or 0.42,scheme.trim)
            end
        end
    end
    for floor=scheme.belt or bays.floors,bays.floors-1,scheme.belt or 1 do
        Masonry.band(face,side,4.12+floor*bays.step,0.34,0.11,0.26,0.14,scheme.trim)
    end
    Masonry.band(face,side,top-0.19,0.33,0.145,0.365,0.16,scheme.trim)
    Masonry.band(face,side,top-0.42,0.13,0.12,0.295,0.135,scheme.frame)
    Masonry.band(face,side,3.8,0.17,0.12,0.25,0.14,scheme.frame)
    if k.detail>0 then return end
    if not side and z>0 then return Drain.draw(k,z,top,scheme) end
    local pipe = face.half-0.69
    local drain = z+s*(shallow and 0.07 or 0.16)
    k:box(pipe,top/2,drain,0.113,top-0.5,0.135,iron)
    for y=0.76,math.min(19,top-0.5),3 do
        k:box(pipe,y,drain,0.176,0.077,0.19,bronze)
    end
end

return Masonry
