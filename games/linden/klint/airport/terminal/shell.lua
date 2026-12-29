local M = require("games.linden.scenery.materials")
local concrete,iron = M.exterior(M.concrete)+0xa29d90, M.iron+0x3e4544
local buff,slate = M.concrete+0xb7b29f, M.concrete+0x53595a
local ochre,navy = 0xc98b38, 0x182b35

local function wall(k,w,h,d,c)
    k:box(0,h/2,0,w,h,d,c)
    if k.detail > 1 then return end
    k:box(0,0.21,0,w,0.38,d+0.035,slate)
    k:box(0,2.18,0,w,0.14,d+0.024,ochre)
end

local function lintel(k,w,h,c)
    k:box(0,(6.4+h)/2,0,w,6.4-h,0.28,c)
    k:box(0,h+0.07,0,w+0.23,0.14,0.39,iron)
    for s = -1,1,2 do k:box(s*(w/2+0.045),h/2,0,0.09,h,0.36,iron) end
end

local function masonry(site,x,z,w,vertical,c)
    site.part(wall,x,z,vertical and 90 or 0,w,6.4,0.28,c)
    site.solid(x,z,vertical and 0.28 or w,vertical and w or 0.28,6.4)
end

-- Side rooms open into the same arrivals hall. Their partitions end at the security wall.
local function rooms(site,x,openings,dir)
    local prev = 17
    for _, o in ipairs(openings) do
        local n,z,w,style = unpack(o)
        local a = z-w/2
        masonry(site,x,(prev+a)/2,a-prev,true,buff)
        local door = site.door(n,x,z,90,w,style,dir)
        site.part(lintel,x,z,90,w,door.y+door.h,buff)
        prev = z+w/2
    end
    masonry(site,x,(prev+48)/2,48-prev,true,buff)
end

local function face(k,w,glass)
    k:box(0,5.51,0,w,1.79,0.43,concrete)
    k:box(0,0.51,0,w,1.03,0.38,concrete)
    k:box(0,2.8,0,w,3.62,0.14,glass and M.glass+0x43575c or slate)
    if k.detail == 3 then return end
    k:box(0,2.55,0,w,0.105,0.25,iron)
    k:box(0,4.57,0,w,0.19,0.34,iron)
    local count = math.ceil(w/2.5)
    for i = 0,count do k:box((i/count-0.5)*w,2.84,0,0.105,3.81,0.29,iron) end
end

local function section(site,z,n,width,exterior)
    local door = site.door(n,84,z,0,width,exterior and "blue" or "steel",0)
    site.part(lintel,84,z,0,width,door.y+door.h,buff)
    for s = -1,1,2 do
        local w = 36-width/2
        local x = 84+s*(36-w/2)
        site.solid(x,z,w,0.38,6.4)
        site.part(face,x,z,0,w,true)
    end
end

local function canopy(k)
    k:box(0,4.17,2.54,23.2,0.51,5.37,concrete)
    k:box(0,4.12,5.23,23.26,0.62,0.14,navy)
    k:box(0,4.44,5.23,23.27,0.075,0.14,ochre)
    for s = -1,1,2 do
        k:box(s*9.38,2,4.17,0.51,4,0.51,slate)
        k:box(s*9.38,0.36,4.17,0.64,0.71,0.64,concrete)
        k:box(s*4.4,3.89,3.6,2.4,0.045,0.28,0x01ffdda1)
    end
end

local function roof(k,w,d)
    k:box(0,6.65,0,w,0.6,d,M.roof+0x505555)
    k:box(0,6.31,0,w,0.12,d,buff)
    k:box(0,-0.064,0,w,0.18,d,M.concrete+0x807e71)
    if k.detail > 1 then return end
    for i = -3,3 do
        k:box(0,6.12,i*3,w,0.28,0.19,iron)
        k:box(0,0.028,i*3,w,0.003,0.023,slate)
    end
    for i = 1,w/3 do k:box(i*3-w/2,0.028,0,0.024,0.003,d,slate) end
end

local function plant(k)
    k:box(0,7.88,0,6.3,1.91,3.6,slate)
    k:box(0,8.85,0,6.44,0.16,3.74,iron)
    if k.detail > 2 then return end
    for s = -1,1,2 do
        k:post(s*1.52,8.92,0,1.17,0.18,iron,nil,12)
        for i = -3,3 do k:box(0,7.93+0.17*i,s*1.81,5.4,0.089,0.11,iron) end
    end
end

return function(site)
    section(site,0,1,3.2,true)
    section(site,48,2,3.2,true)
    section(site,17,3,2.6,false)
    for _, x in ipairs({48,120}) do masonry(site,x,24,48,true,concrete) end
    rooms(site,68,{{4,21.5,1.41,"oak"},{5,30.5,1.41,"oak"},{6,41.5,1.62,"oak"}},-1)
    rooms(site,100,{{7,22,1.64,"steel"}},1)
    for _, z in ipairs({26,35}) do masonry(site,58,z,20,false,buff) end
    for i = 0,4 do
        local z = 20+i*6
        site.door(8+i,111,z,90,1.32,"steel",1)
        site.part(lintel,111,z,90,1.32,2.494,buff)
        if i > 0 then masonry(site,115.5,z-3,9,false,buff) end
    end
    for _, z in ipairs({0,48}) do
        local dir = z==0 and -1 or 1
        site.part(canopy,84,z,z==0 and 180 or 0)
        for s = -1,1,2 do site.solid(84+s*9.38,z+dir*4.17,0.64,0.64,4) end
        site.sign(z==0 and "IRONHOOK FIELD" or "ARRIVALS",84,4.11,z+dir*5.33,z==0 and 180 or 0,0.47)
    end
    for _, z in ipairs({12,36}) do
        for _, x in ipairs({60,84,108}) do
            site.part(roof,x,z,0,24,24)
            site.solid(x,z,24,24,0.7,6.25)
        end
    end
    for _, x in ipairs({56,112}) do
        for _, z in ipairs({12,36}) do site.part(plant,x,z,0) end
    end
end
