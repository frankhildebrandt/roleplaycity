local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local iron, oxide = M.iron+0x373837, M.iron+0x723728
local ochre, zinc = M.iron+0xb8792c, M.iron+0xa49e8c
local running, grease = M.iron+0xa09888, M.iron+0x282a27

-- Heights and half widths of the foot, web and rolled head, starting on the concrete.
local section = {
    {0.022,0.105}, {0.036,0.105,oxide}, {0.052,0.021,oxide}, {0.094,0.021,iron},
    {0.103,0.063,iron}, {0.131,0.063,iron}, {0.145,0.047,zinc},
}

-- Close each level at both ends. The polished strip is the top face of the steel itself.
local function rail(k,x)
    local y,w = unpack(section[1])
    for i=2,#section do
        local v,d,color = unpack(section[i])
        for s=-1,1,2 do
            local a,b,z = x+s*w,x+s*d,s*38.5
            k:tri(a,y,-z, b,v,-z, b,v,z, color)
            k:tri(a,y,-z, b,v,z, a,y,z, color)
            k:tri(x-s*w,y,z, a,y,z, b,v,z, iron)
            k:tri(x-s*w,y,z, b,v,z, x-s*d,v,z, iron)
        end
        y,w = v,d
    end
    Paint.sheet(k,x,y,0,w*2,77,running)
end

-- The tread bears on the crown. The deeper flange runs just inside the head.
local function wheel(k,x,z,s)
    local y = 0.145+0.43
    k:rod(x-0.09,y,z,x+0.09,y,z,0.43,M.iron+0x585852,16)
    k:rod(x-0.085*s,y,z,x-0.123*s,y,z,0.472,iron,16)
    k:rod(x-0.67,y,z,x+0.67,y,z,0.12,grease,8)
    k:tube(x+0.54*s,y,z,x+0.785*s,y,z,0.212,0.161,12,M.iron+0x755039)
end

-- The lower edge of the casing clears the hubs. Scrapes cut through the diagonal paint.
return function(k,s)
    local x = 10.47*s
    rail(k,x)
    k:bevel(x,1.35,8,1.6,1.24,13,iron,0.092,0.064,true)
    local face = k:at(x+s*0.8,0,8,90*s)
    for t=-1,1,2 do
        local z = 8+t*4.45
        Paint.spot(k,x+s*0.21,0.029,z,0.41,1.56,M.soil+0x774832,{1,0.5,1.18,0.73,0.88,1.21,0.63})
        for i=-1,1 do
            wheel(k,x,z+i,s)
            Paint.face(face,t*5.36+i*0.31,1.33,0.006,0.17,0.99,ochre,24*t)
        end
        Paint.face(face,t*5.29,1.04,0.011,1.38,0.086,M.iron+0x6a4836,3*s)
        Paint.face(face,t*5.17,1.05,0.016,0.87,0.041,zinc,3*s)
    end
end
