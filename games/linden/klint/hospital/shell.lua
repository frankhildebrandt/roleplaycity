local M = require("games.linden.scenery.materials")
local Site = require("games.linden.klint.hospital.site")
local Stairs = require("games.linden.klint.hospital.stairs")
local Weather = require("games.linden.klint.civic.weather")
local panel,sash = M.plaster+0xe9e8e1,M.iron+0x2f4440
local lime,brick = M.exterior(M.concrete)+0xcdc4b0,M.exterior(M.brick)+0x7a4a3a
local grime = M.exterior(M.concrete)+0x6b6456
local soot,drip,rust = M.exterior(M.brick)+0x43302a,M.plaster+0xa3a49b,M.plaster+0xa97a58
local trim,pane,bronze = 0x125359,M.pane+0xc6e4e6,M.iron+0x9f7657
local h = Site.pitch
-- The seam between the old block and the new wing.
local wing = 24
local ceiling = h-0.24

-- Traces of rain on one stretch of wall between two storeys. The data names its width, materials and seed.
local function traces(k,p)
    Weather.runs(k,0,0,0,p.w,math.floor(p.w/2),p.h,p.seed,p.stain,p.wall)
end

-- The brick block of 1911 covers the western half. Brick piers part its windows, limestone lintels and sills carry them.
-- Smooth white panels and thin mullions belong to the wing of the seventies. The last number of a strip moves it outwards,
-- so the masonry stays out of the rooms.
local function bays(b,strip,a,c,sill,pitch,old,third)
    local len,centre = c-a,(a+c)/2
    local attic = b.floor==Site.top
    local skin = old and (attic and lime or brick) or panel
    strip(centre,sill/2,len,sill,0.32,skin)
    strip(centre,(3.65+ceiling)/2,len,ceiling-3.65,0.36,skin)
    strip(centre,3.555,len,0.19,old and 0.28 or 0.47,old and lime or trim,old and 0.145)
    strip(centre,sill,len-0.01,0.098,old and 0.3 or 0.44,old and lime or bronze,old and 0.15)
    for i=0,math.floor(len/pitch+0.5) do
        local major = (i+third)%3==0
        if not old or i*pitch<len-0.1 then
            if not old and not major then b.detail = 2 end
            strip(a+i*pitch,(sill+3.46)/2,old and (major and 0.72 or 0.5) or major and 0.34 or 0.086,3.46-sill,
                old and (major and 0.32 or 0.26) or major and 0.55 or 0.14,old and skin or major and panel or trim,
                old and (major and 0.19 or 0.16))
            b.detail = 3
        end
    end
    if not old then return end
    b.detail = 1
    strip(centre,3.555,len,0.19,0.22,trim,-0.12)
    strip(centre,sill,len,0.098,0.21,bronze,-0.115)
    strip(centre,2.62,len,0.08,0.13,sash)
    for i=1,math.floor(len/pitch+0.5) do strip(a+(i-0.5)*pitch,(sill+3.46)/2,0.08,3.46-sill,0.13,sash) end
    b.detail = 3
end

-- Each run has one collision volume, including the continuous glass between the piers.
local function facade(b,side,line,a,c)
    local len,centre,out = c-a,(a+c)/2,line==0 and -1 or 1
    local function strip(u,y,w,height,d,color,proud)
        local plane = line+out*(proud or 0)
        if side then b:box(plane,y,u,d,height,w,color)
        else b:box(u,y,plane,w,height,d,color) end
    end
    if side then b:solid(line,h/2,centre,0.3,h,len)
    else b:solid(centre,h/2,line,len,h,0.3) end
    local sill = b.floor==0 and 0.39 or 0.98
    strip(centre,(sill+3.46)/2,len,3.46-sill,0.055,pane)
    b.glass[#b.glass+1] = {x=Site.x+(side and line or centre),y=b.y+(sill+3.46)/2,z=Site.z+(side and centre or line),
        yaw=math.rad(side and 90*out or 90-90*out),w=len,h=3.46-sill}
    local count = math.ceil(len/3)
    local pitch = len/count
    local seam = side and (line==0 and c or a) or math.min(c,a+pitch*math.max(0,math.floor((wing-a)/pitch+0.5)))
    if seam>a then bays(b,strip,a,seam,sill,pitch,true,0) end
    if seam<c then bays(b,strip,seam,c,sill,pitch,false,math.floor((seam-a)/pitch+0.5)%3) end
    b.detail = 1
    for _,r in ipairs({{a,seam,true},{seam,c}}) do
        local w = r[2]-r[1]
        if w>1 and b.floor>0 then
            local old = r[3] and b.floor<Site.top
            local u,face = (r[1]+r[2])/2,line+out*0.166
            local wall = old and brick or r[3] and lime or panel
            local stain = old and soot or r[3] and grime or b.floor%2==0 and rust or drip
            b:part(traces,side and face or u,sill-0.05,side and u or face,side and 90*out or 90-90*out,
                {w=w,h=old and 1 or 0.9,seed=b.floor*5+math.floor(u),stain=stain,wall=wall})
        end
    end
    b.detail = 3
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
    b:box(34,0.81,45.55,15.77,0.18,1.08,panel)
    if b.floor==Site.top then
        b:box(42.1,2.47,45.98,3.54,3.54,0.23,trim)
        b:box(42.1,2.47,46.13,0.71,2.53,0.12,0x01fff7e6)
        b:box(42.1,2.47,46.13,2.53,0.71,0.12,0x01fff7e6)
        b:box(42.1,0.69,46.05,3.54,0.13,0.24,0xd95643)
    end
end

-- The chimney of the old boiler house and a row of steam vents. Only the chimney stays in the distance.
local function chimney(k)
    k:post(0,0,0,1.25,13,brick,0.95,k.detail>1 and 6 or 12)
    if k.detail>1 then return end
    k:box(0,0.5,0,3,1,3,lime)
    for i=1,4 do k:post(0,i*2.6,0,1.29-i*0.06,0.14,0x3a3f40,nil,12) end
    k:post(0,12.4,0,1.1,0.7,lime,1.16,12)
    k:rod(1.1,0,0,0.98,12.4,0,0.05,0x3a3f40)
    for i=0,3 do k:post(3.4,0,i*1.9-3,0.21,1.3+i%2*0.7,M.iron+0x9ea19b,nil,8) end
end

-- A screened plant room and paired heat exchangers break up the roofline.
local function roof(b)
    b:wall(24,h+0.02,22.5,48.76,0.52,45.76,M.roof+0x626f70)
    b:box(11.7,h+0.01,22.5,24.9,0.44,47.3,lime)
    for s=-1,1,2 do
        b:box(11.7,h+0.6,22.5+s*22.6,24.4,0.9,0.36,brick)
        b:box(36.2,h+0.52,22.5+s*22.5,24,0.65,0.31,panel)
        b:box(24+s*24,h+0.56,22.5,0.36,0.8,45,s<0 and brick or panel)
        b:box(24+s*10,h+1.03,20,5,1.55,9,trim)
        for i=-1,1 do
            local x,z = 24+s*10,20+i*2.8
            b.detail = 2
            b:rod(x,h+1.8,z,x,h+2,z,1.15,0x253e40,10)
            b.detail = 1
            for j=0,4 do b:box(x,h+2.01,z+(j-2)*0.37,1.88,0.05,0.09,bronze) end
            b.detail = 3
        end
    end
    b:box(24,h+1.67,19,12,2.8,13,panel)
    b:box(24,h+3.13,19,12.4,0.16,13.4,trim)
    b:part(chimney,6,h+0.28,35,0)
    b.detail = 1
    for i=1,8 do b:box(24,h+0.57+i*0.25,25.55,10,0.135,0.18,bronze) end
    b.detail = 3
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
