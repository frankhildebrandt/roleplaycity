local M = require("games.linden.scenery.materials")
local Site = require("games.linden.klint.hospital.site")
local Stairs = require("games.linden.klint.hospital.stairs")
local stone = M.exterior(M.concrete)+0xdcd7c8
local trim,pane,bronze = 0x125359,M.pane+0xc6e4e6,M.iron+0x9f7657
local h = Site.pitch
local ceiling = h-0.24

-- Each run has one collision volume, including the continuous glass between the piers.
local function facade(b,side,line,a,c)
    local len,centre,out = c-a,(a+c)/2,line==0 and -1 or 1
    local function strip(u,y,w,height,d,color)
        if side then b:box(line,y,u,d,height,w,color)
        else b:box(u,y,line,w,height,d,color) end
    end
    if side then b:solid(line,h/2,centre,0.3,h,len)
    else b:solid(centre,h/2,line,len,h,0.3) end
    local sill = b.floor==0 and 0.39 or 0.98
    strip(centre,sill/2,len,sill,0.32,stone)
    strip(centre,(sill+3.46)/2,len,3.46-sill,0.055,pane)
    b.glass[#b.glass+1] = {x=Site.x+(side and line or centre),y=b.y+(sill+3.46)/2,z=Site.z+(side and centre or line),
        yaw=math.rad(side and 90*out or 90-90*out),w=len,h=3.46-sill}
    strip(centre,(3.65+ceiling)/2,len,ceiling-3.65,0.36,stone)
    strip(centre,3.555,len,0.19,0.47,trim)
    strip(centre,sill,len,0.098,0.44,bronze)
    local count = math.ceil(len/3)
    for i=0,count do
        local pier = i%3==0 or i==count
        strip(a+len*i/count,(sill+3.46)/2,pier and 0.34 or 0.086,3.46-sill,
            pier and 0.55 or 0.14,pier and stone or trim)
    end
end

local function threshold(b,x,z)
    facade(b,false,z,0,x-1.6)
    facade(b,false,z,x+1.6,48)
    b:door(x,z,3.2,z==0 and 180 or 0,"clinic")
    b:solid(x,3.33,z,3.2,1.74,0.34)
    b:box(x,(2.46+ceiling)/2,z,3.2,ceiling-2.46,0.34,trim)
    for s=-1,1,2 do b:box(x+s*1.63,1.25,z,0.15,2.5,0.38,trim) end
end

-- The vertical ceramic fins mark the entrance axis from the bridge and shade the south windows.
local function sunscreen(b)
    for _,x in ipairs({25.9,42.1}) do
        b:box(x,h/2,45.46,0.65,h,0.85,trim)
        b:box(x,h/2,45.91,0.13,h,0.07,bronze)
    end
    for j=-4,4 do
        b:box(34+j*1.67,2.18,45.49,0.12,2.67,0.73,bronze,-18)
    end
    b:box(34,0.81,45.55,15.77,0.18,1.08,stone)
    if b.floor==Site.top then
        b:box(42.1,2.47,45.98,3.54,3.54,0.23,trim)
        b:box(42.1,2.47,46.13,0.71,2.53,0.12,0x01fff7e6)
        b:box(42.1,2.47,46.13,2.53,0.71,0.12,0x01fff7e6)
        b:box(42.1,0.69,46.05,3.54,0.13,0.24,0xd95643)
    end
end

-- A screened plant room and paired heat exchangers break up the roofline.
local function roof(b)
    b:wall(24,h+0.02,22.5,48.76,0.52,45.76,M.roof+0x626f70)
    for s=-1,1,2 do
        b:box(24,h+0.52,22.5+s*22.5,48.4,0.65,0.31,stone)
        b:box(24+s*24,h+0.52,22.5,0.31,0.65,45,stone)
        b:box(24+s*10,h+1.03,20,5,1.55,9,trim)
        for i=-1,1 do
            local x,z = 24+s*10,20+i*2.8
            b:rod(x,h+1.8,z,x,h+2,z,1.15,0x253e40,16)
            for j=0,4 do b:box(x,h+2.01,z+(j-2)*0.37,1.88,0.05,0.09,bronze) end
        end
    end
    b:box(24,h+1.67,19,12,2.8,13,stone)
    b:box(24,h+3.13,19,12.4,0.16,13.4,trim)
    for i=1,8 do b:box(24,h+0.57+i*0.25,25.55,10,0.135,0.18,bronze) end
end

return function(b)
    b.detail = 3
    Stairs.slab(b)
    for _,x in ipairs({0,48}) do facade(b,true,x,0,45) end
    if b.floor==0 then
        threshold(b,23,0)
        threshold(b,34,45)
    else
        for _,z in ipairs({0,45}) do facade(b,false,z,0,48) end
        sunscreen(b)
    end
    if b.floor==Site.top then roof(b) end
    b.detail = 1
    Stairs.build(b)
end
