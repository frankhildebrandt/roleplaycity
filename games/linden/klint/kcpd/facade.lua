local M = require("games.linden.scenery.materials")
local Site = require("games.linden.klint.kcpd.site")
local stone,shade = M.concrete+0xd6ceba, M.concrete+0xa19782
local bronze,ink = M.lacquer+0xad8952, M.lacquer+0x182634
local black,light = M.glass+0x0f1f29,0x01ffdda3
local Facade = {}

-- Share the shaft and projecting plinth dimensions with the street collision.
local function piers(frame,box,trim)
    for s=-1,1,2 do
        for i,x in ipairs({6.35,12.01,17.74}) do
            local w = i==2 and 0.96 or 1.37
            box(frame,x*s,4.16,0,w,9.52,0.84,stone)
            box(frame,x*s,0.12,0,w+0.22,1.52,1.09,ink)
            if trim then trim(frame,x*s,w) end
        end
    end
end

function Facade.build(b)
    piers(b,b.solid)
end

-- Split limestone piers frame the civic base. A narrow reveal keeps the flutes in shade.
local function trimPier(k,x,w)
    k:box(x,0.94,0,w+0.14,0.12,1.06,bronze)
    k:box(x,8.52,0,w+0.24,0.49,1.13,stone)
    if k.detail>1 then return end
    for s=-1,1,2 do
        k:box(x+s*(w/2-0.108),4.63,0.465,0.123,7.25,0.132,shade)
        k:box(x+s*(w/2-0.108),4.63,0.54,0.041,7.25,0.021,bronze)
    end
    for i=1,7 do k:box(x,i+0.18,0.424,w-0.32,0.018,0.015,shade) end
    k:box(x,2.25,0.57,0.29,1.86,0.31,ink)
    k:box(x,2.25,0.735,0.185,1.63,0.072,light)
    for i=-2,2 do k:box(x,2.25+i*0.36,0.79,0.25,0.026,0.047,bronze) end
end

-- Continuous black spandrels sit behind stone blades, with a deeper crown at the top.
local function tower(k,width,count,front,floors)
    local height = floors*4.5
    for i=0,floors-1 do
        local y = 4.5*i
        -- Both ends of the second floor have an opening onto the terrace.
        local gap = i==0 and width==28 and 2.8 or 0
        for s=-1,1,2 do
            local x,w = s*(width+gap)/4,(width-gap)/2
            k:box(x,y+0.26,0.23,w,0.61,0.22,black)
            k:box(x,y+0.6,0.358,w,0.043,0.152,bronze)
        end
        k:box(0,y+3.99,0.23,width,0.52,0.22,black)
        k:box(0,y+3.77,0.405,width+0.22,0.12,0.51,ink)
    end
    local shaft = height-0.44
    for i=0,count do
        local x = width*(i/count-0.5)
        local wide = i==0 or i==count
        local w = wide and 0.79 or 0.4
        k:box(x,shaft/2,0.29,w,shaft,0.82,stone)
        k:box(x,shaft/2,0.73,w*0.57,shaft,0.09,shade)
        if k.detail<=1 then
            k:box(x,height/2,0.79,0.059,height-0.47,0.04,bronze)
            for s=-1,1,2 do k:box(x+s*(w/2+0.07),shaft/2,0.32,0.12,shaft,0.22,ink) end
        end
    end
    k:box(0,height-0.21,0.34,width+1,0.46,1.14,stone)
    k:box(0,height+0.07,0.39,width+1.36,0.1,1.24,ink)
    k:box(0,height-0.39,0.948,width+0.86,0.062,0.083,bronze)
    if not front then return end
    k:box(0,12.9,0.97,7.69,1.66,0.38,ink)
    for s=-1,1,2 do
        k:box(0,12.9+s*0.768,1.169,7.69,0.049,0.043,bronze)
        for i=1,3 do k:box(s*(2.18+i*0.32),12.9,1.176,0.11,1.04-i*0.17,0.05,bronze) end
    end
end

function Facade.draw(k)
    local base = k:at(0,Site.heights[0],0,180)
    piers(base,base.box,trimPier)
    for s=-1,1,2 do
        base:box(s*11.88,4.28,0.31,11.43,0.57,0.48,ink)
        base:box(s*11.88,4.62,0.36,11.43,0.128,0.61,stone)
        base:box(s*11.88,4,0.6,11.43,0.066,0.14,bronze)
        base:box(s*5.25,6.41,0.22,0.38,3.8,0.65,stone)
    end
    base:box(0,8.73,0.28,36.98,0.39,1.04,stone)
    base:box(0,8.96,0.28,37.32,0.103,1.18,ink)
    base:box(0,8.57,0.84,36.79,0.074,0.055,bronze)
    for s=-1,1,2 do
        tower(k:at(0,Site.heights[2],25+s*21,s<0 and 180 or 0),28,7,s<0,s<0 and 3 or 2)
        tower(k:at(s*14,Site.heights[2],25,s*90),42,10,false,2)
        tower(k:at(s*14,Site.heights[6],25-Site.setback/2,s*90),42-Site.setback,9,false,1)
    end
end

return Facade
