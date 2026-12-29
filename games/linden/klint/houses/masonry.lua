local M = require("games.linden.scenery.materials")
local Masonry = {}
local iron, bronze = M.iron+0x353c3e, M.iron+0x806444
local stone, render, brick = M.exterior(M.concrete), M.exterior(M.plaster), M.exterior(M.brick)
local limestone, ash, buff = stone+0xb5a991, stone+0x595850, render+0xc1ac89

-- The street wall, upper storeys and exposed structure age differently.
local schemes = {
    estate = {
        {base=M.salt+0x704238, trim=stone+0xada08b, frame=iron, ribbon=true},
        {base=stone+0x615849, trim=render+0xc2b59b, frame=brick+0x683729, piers=2},
        {base=M.salt+0x573832, trim=stone+0x948975, frame=M.iron+0x3e5554, ribbon=true},
        {base=brick+0x48322e, trim=limestone, frame=brick+0x713b2c, piers=1},
    },
    tenement = {
        {base=M.salt+0x523e36, trim=limestone, frame=brick+0x5a3226, piers=2},
        {base=brick+0x492c25, trim=stone+0xb39772, frame=iron},
        {base=render+0x706151, trim=ash, frame=brick+0x663829, piers=3},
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
        {base=stone+0x837362, trim=limestone, frame=bronze, piers=3},
        {base=stone+0xb6a789, trim=stone+0xd3c5a9, frame=stone+0x998e7c, piers=2},
        {base=stone+0x58534a, trim=buff, frame=bronze},
    },
    quay = {
        {base=ash, trim=stone+0x988b72, frame=brick+0x572e21, piers=2},
        {base=M.salt+0x673c2e, trim=stone+0xb3a081, frame=iron, piers=1},
    },
    finance = {
        {base=stone+0x474a48, trim=bronze, frame=iron},
        {base=stone+0x978c77, trim=limestone, frame=bronze},
    },
}

function Masonry.scheme(b)
    local list = schemes[b.style]
    return list[math.floor(b.seed/23)%#list+1]
end

-- Pronounced shadow lines and piers wrap all four elevations, including the alley.
function Masonry.relief(face, top, count, gap, scheme)
    local k, z = face.kit, face.offset
    local s, w = z>0 and 1 or -1, 2*face.half
    local rise = top-4.12
    if scheme.piers then
        for i=0,count do
            local endBay = i==0 or i==count
            if endBay or i%scheme.piers==0 then
                local x = endBay and (i==0 and -1 or 1)*(face.half-0.25) or (i-count/2)*gap
                k:box(x,4.12+rise/2,z+s*0.06,endBay and 0.49 or 0.39,rise,0.37,scheme.frame)
                k:box(x,top-0.51,z+s*0.14,0.62,0.46,0.42,scheme.trim)
            end
        end
    end
    k:box(0,top-0.19,z+s*0.11,w+0.57,0.33,0.51,scheme.trim)
    k:box(0,top-0.42,z+s*0.08,w+0.42,0.13,0.43,scheme.frame)
    k:box(0,3.8,z+s*0.065,w+0.32,0.17,0.39,scheme.frame)
    if k.detail>0 then return end
    local pipe = face.half-0.69
    k:box(pipe,top/2,z+s*0.16,0.113,top-0.5,0.135,iron)
    for y=0.76,math.min(19,top-0.5),3 do
        k:box(pipe,y,z+s*0.16,0.176,0.077,0.19,bronze)
    end
end

return Masonry
