local M = require("games.linden.scenery.materials")
local finishes = require("games.linden.klint.airport.terminal.finishes")
local folds = require("games.linden.klint.airport.terminal.folds")
local works = require("games.linden.klint.rooftops.works")
local concrete,iron = M.exterior(M.concrete)+0xa29d90, M.iron+0x3e4544
local buff,slate = M.concrete+0xb7b29f, M.concrete+0x53595a
local ochre,navy = 0xc98b38, 0x182b35
local jamb,recess = finishes.jamb,finishes.recess
local bandY,bandHeight = 5.51,1.79

local function wall(k,w,h,d,c)
    k:box(0,h/2,0,w,h,d,c)
    if k.detail > 1 then return end
    finishes.dado(k,w,d)
end

local function lintel(k,w,h,c,checkpoint,exterior)
    local base = h+0.14
    local top = exterior and bandY-bandHeight/2 or 6.4
    k:box(0,(top+base)/2,0,w+2*recess,top-base,0.28,c)
    if checkpoint and k.detail<=1 then return end
    k:box(0,h+0.07,0,w+2*jamb+0.05,0.14,0.42,iron)
    for s = -1,1,2 do k:box(s*(w+jamb)/2,h/2,0,jamb,h,0.4,iron) end
end

-- The collider includes the jamb. End the masonry inside it, clear of the exposed reveal.
local function masonry(site,x,z,w,vertical,c,lo,hi)
    site.solid(x,z,vertical and 0.28 or w,vertical and w or 0.28,6.4)
    lo,hi = lo or 0,hi or 0
    local offset = (lo-hi)/2
    if vertical then z=z+offset else x=x+offset end
    site.part(wall,x,z,vertical and 90 or 0,w-lo-hi,6.4,0.28,c)
end

-- Side rooms open into the same arrivals hall. Their partitions end at the security wall.
local function rooms(site,x,openings,dir,prev,finish)
    local inset=0
    for _, o in ipairs(openings) do
        local n,z,w,style = unpack(o)
        local a = z-w/2
        masonry(site,x,(prev+a)/2,a-prev,true,buff,inset,recess)
        local door = site.door(n,x,z,90,w,style,dir)
        door.custody = style=="steel"
        site.part(lintel,x,z,90,w,door.y+door.h,buff)
        prev,inset = z+w/2,recess
    end
    masonry(site,x,(prev+finish)/2,finish-prev,true,buff,inset)
end

-- Carry the upper band left across the entrance while the glazing stops at the jamb.
local function face(k,w,clear,z,overDoor)
    k:box(-overDoor/2,bandY,0,w+overDoor,bandHeight,0.43,concrete)
    k:box(0,0.51,0,w,1.03,0.38,concrete)
    if not clear then k:box(0,2.8,0,w,3.62,0.14,M.glass+0x43575c) end
    if k.detail == 3 then return end
    if k.detail<2 then
        if z~=48 then finishes.sill(k,w,1) end
        if z~=0 then finishes.sill(k,w,-1) end
    end
    k:box(0,2.55,0,w,0.105,0.25,iron)
    k:box(0,4.57,0,w,0.19,0.34,iron)
    local count = math.ceil(w/2.5)
    for i=0,count do
        local x=(i/count-0.5)*w
        k:box(x,2.84,0,0.105,3.81,0.29,iron)
        if clear and i<count and k.detail<2 then
            local tint = M.glass+0x92acaf
            k:box(x+0.081,2.8,0,0.061,3.61,0.038,tint)
            k:rod(x+0.26,3.56,0,x+0.79,4.32,0,0.016,0xb6cbcc)
            k:rod(x+0.49,3.7,0,x+0.76,4.08,0,0.009,0xb6cbcc)
            for j=1,7 do k:box(x+j*w/count/8,1.34,0,0.095,0.047,0.023,0xd1d7cd) end
        end
    end
end

-- Cut real openings along the same wall that blocks movement between the halls.
local function section(site,z,openings)
    local exterior = z==0 or z==48
    local left,inset,overDoor=48,0,0
    local function span(right,ending)
        local x,w=(left+right)/2,right-left
        site.solid(x,z,w,0.38,6.4)
        site.part(face,x+(inset-ending)/2,z,0,w-inset-ending,z==0 and x<112.8,z,overDoor)
    end
    for _,slot in ipairs(openings) do
        local number,x,width,access=unpack(slot)
        span(x-width/2,recess)
        local door=site.door(number,x,z,0,width,z==17 and "steel" or "blue",0)
        door.automatic,door.teamOnly,door.access=true,false,access
        door.checkpoint=access=="security"
        if door.checkpoint then door.panel,door.alarmId="ironhook_security_leaf",site.alarm end
        if access=="apron" then
            door.style,door.panel="steel","ironhook_gate_leaf"
        end
        if access=="escort" then
            door.automatic,door.teamOnly,door.custody,door.access=false,true,true,nil
        end
        site.part(lintel,x,z,0,width,door.y+door.h,buff,door.checkpoint,exterior)
        left,inset=x+width/2,recess
        overDoor=exterior and width+2*recess or 0
    end
    if z==0 then
        span(112.8,0)
        left,inset,overDoor=112.8,0,0
    end
    span(120,0)
end

local function canopy(k)
    k:bevel(0,4.17,2.545,23.2,0.51,5.36,concrete,0.081)
    k:bevel(0,4.12,5.23,23.26,0.62,0.14,navy,0.046)
    k:bevel(0,4.44,5.23,23.27,0.075,0.14,ochre,0.046,0.012)
    for s = -1,1,2 do
        k:bevel(s*9.38,2,4.17,0.51,4,0.51,slate,0.052)
        k:bevel(s*9.38,0.36,4.17,0.64,0.71,0.64,concrete,0.067)
    end
end

local function roof(k,w,d)
    k:box(0,6.66,0,w,0.58,d,M.roof+0x505555)
    k:box(0,6.31,0,w,0.12,d,buff)
    k:box(0,-0.064,0,w,0.18,d,M.concrete+0x807e71)
    if k.detail > 1 then return end
    for i = -3,3 do
        k:box(0,6.12,i*3,w,0.28,0.19,iron)
        k:joint(0,0.029,i*3,w,0.023,0.5)
    end
    for i = 1,w/3 do k:joint(i*3-w/2,0.029,0,0.024,d,0.5) end
end

local function plant(k)
    k:bevel(0,7.88,0,6.3,1.91,3.6,slate,0.042)
    k:bevel(0,8.85,0,6.44,0.16,3.74,iron,0.035)
    if k.detail > 1 then return end
    for s = -1,1,2 do
        k:post(s*1.52,8.92,0,1.17,0.18,iron,nil,12)
        for i = -3,3 do k:box(0,7.93+0.17*i,s*1.81,5.4,0.089,0.11,iron) end
    end
end

return function(site)
    finishes.install(site)
    local lane=require("games.linden.klint.airport.clearance").lane
    section(site,0,{{1,84,3.2,"street"}})
    section(site,48,{{2,84,3.2,"apron"}})
    site.part(require("games.linden.klint.airport.terminal.checkpoint"),lane,17,0)
    section(site,17,{{3,lane,2.6,"security"},{22,97,2.2,"staff"},{23,103,2.2,"staff"},{32,107.82,1.8,"escort"}})
    for _, x in ipairs({48,120}) do masonry(site,x,24,48,true,M.plaster+0xa19a87,-0.005) end
    masonry(site,72,37.5,21,true,buff)
    rooms(site,57,{{4,site.interview1,1.41,"oak"},{5,30.5,1.41,"oak"}},-1,17,35)
    rooms(site,100,{{7,22,1.64,"steel"}},1,17,48)
    masonry(site,52.5,26,9,false,buff)
    masonry(site,53.9,35,11.8,false,buff,0,recess)
    masonry(site,65.8,35,7.2,false,buff,recess,recess)
    masonry(site,71.6,35,0.8,false,buff,recess)
    masonry(site,67.7,41.5,13,true,buff)
    local wash = site.washroomDoor(17,70.3,35,0,1.8)
    site.part(lintel,70.3,35,0,wash.w,wash.y+wash.h,buff)
    local group = site.door(6,61,35,0,2.4,"oak",0)
    site.part(lintel,61,35,0,group.w,group.y+group.h,buff)
    for i = 0,4 do
        local z = 20+i*6
        site.door(8+i,111,z,90,1.32,"steel",1).custody=true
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
            site.part(works,x,z,0,23.6,23.6,6.95,x+z,x~=84 and {{x=(x-84)/6,z=0,w=7.4,d=4.8}})
        end
    end
    for _,x in ipairs({60,84,108}) do
        site.part(folds,x,0,180,x)
        site.part(folds,x,48,0,x+5)
    end
    for _, x in ipairs({56,112}) do
        for _, z in ipairs({12,36}) do site.part(plant,x,z,0) end
    end
end
