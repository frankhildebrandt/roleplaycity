local M = require("games.linden.scenery.materials")
local Site = require("games.linden.klint.kcpd.site")
local Weather = require("games.linden.klint.civic.weather")
local stone,shade = M.exterior(M.concrete)+0xa39b8c, M.concrete+0x6f695f
local brick = M.exterior(M.brick)+0x5d473b
local bronze,ink = M.lacquer+0x8a6f48, M.lacquer+0x182634
local soot,rust,salt = M.exterior(M.concrete)+0x57524a, M.exterior(M.concrete)+0x7d4c31, M.exterior(M.brick)+0x94826f
local iron,light = M.iron+0x2b3032,0x18ffdda3
local Facade = {}

-- Steel bars in front of the glass on the street storey.
function Facade.grille(k,x,low,high,w)
    for i=-2,2 do k:box(x+i*w/5,(low+high)/2,0.3,0.045,high-low,0.045,iron) end
    for s=-1,1,2 do k:box(x,(low+high)/2+s*(high-low)*0.32,0.3,w,0.06,0.03,iron) end
end

-- Whip antennas, a dish and a cooling unit stand on top of the stair house, clear of the deck below.
-- From afar a plain block stands for the house itself.
local function radio(k)
    k:post(-0.9,0,0,0.13,13.5,iron,0.05,6)
    k:post(1.1,0,-2.4,0.07,6.2,iron,0.03,6)
    if k.detail>1 then return k:box(0,-1.71,0,3.8,3.42,7.5,M.glass+0x30414a) end
    for i=1,4 do k:rod(-0.9-0.75+i*0.09,5.2+i*0.95,0,-0.9+0.75-i*0.09,5.2+i*0.95,0,0.028,iron) end
    for s=-1,1,2 do k:rod(-0.9,5.4,0,-0.9+s*1.0,0,s*1.6,0.018,iron,3) end
    k:box(0.4,0.55,2,1.9,1.1,1.5,M.iron+0x9c9f97)
    k:post(0.4,1.1,2,0.5,0.1,iron,nil,12)
    k:rod(1.1,3.2,-2.4,1.1,3.35,-2.05,0.5,M.iron+0xb4b5ad,12)
end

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
    Weather.wash(k,x,8.27,0.43,w-0.5,2.6,soot,stone)
    Weather.streak(k,x+0.05,1.3,0.431,0.34,0.3,rust,stone)
    for s=-1,1,2 do
        k:box(x+s*(w/2-0.108),4.63,0.465,0.123,7.25,0.132,shade)
        k:box(x+s*(w/2-0.108),4.63,0.54,0.041,7.25,0.021,bronze)
    end
    for i=1,7 do k:box(x,i+0.18,0.424,w-0.32,0.018,0.015,shade) end
    k:box(x,2.25,0.57,0.29,1.86,0.31,ink)
    k:box(x,2.25,0.735,0.185,1.63,0.072,light)
    for i=-2,2 do k:box(x,2.25+i*0.36,0.79,0.25,0.026,0.047,bronze) end
end

-- A deep grid of dark brick blades and raw concrete visors shades every window. The crown of concrete carries the water
-- marks of fifty winters.
local function tower(k,width,count,front,floors)
    local height = floors*4.5
    for i=0,floors-1 do
        local y = 4.5*i
        -- Both ends of the second floor have an opening onto the terrace.
        local gap = i==0 and width==28 and 2.8 or 0
        for s=-1,1,2 do
            local x,w = s*(width+gap)/4,(width-gap)/2
            k:box(x,y+0.26,0.23,w,0.61,0.22,brick)
            if k.detail<2 then k:box(x,y+0.6,0.32,w,0.09,0.34,stone) end
        end
        k:box(0,y+3.99,0.23,width,0.52,0.22,brick)
        if i<floors-1 then k:box(0,y+3.84,0.58,width+0.3,0.2,0.92,stone) end
    end
    local shaft = height-0.44
    for i=0,count do
        local x = width*(i/count-0.5)
        local wide = i==0 or i==count
        local w = wide and 0.86 or 0.52
        k:box(x,shaft/2,0.345,w,shaft,0.93,brick)
        if k.detail<2 and (i*5+count+floors)%4~=0 then
            Weather.wash(k,x,height-0.78,0.816,w,1.1+(i*7+floors)%5*0.5,salt,brick)
        end
    end
    k:box(0,height-0.33,0.45,width+1,0.9,1.34,stone)
    if k.detail<2 then
        k:box(0,height-0.3,1.13,width+1,0.05,0.03,shade)
        Weather.runs(k,0,height+0.12,1.127,width+0.6,count*2,0.95,count+floors,soot,stone)
    end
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
        base:box(s*11.88,4.62,0.36,11.45,0.128,0.61,stone)
        if k.detail<2 then Weather.runs(base,s*11.88,4.68,0.668,11.2,9,0.12,s+5,soot,stone) end
        base:box(s*5.25,6.41,0.22,0.38,3.8,0.65,stone)
    end
    base:box(0,8.73,0.28,36.98,0.39,1.04,stone)
    base:box(0,8.96,0.28,37.32,0.103,1.18,ink)
    if k.detail<2 then Weather.runs(base,0,8.92,0.804,36,26,0.5,4,soot,stone) end
    radio(k:at(0,Site.heights[3]+3.42,35.6))
    for s=-1,1,2 do
        tower(k:at(0,Site.heights[2],25+s*21,s<0 and 180 or 0),28,7,s<0,s<0 and 3 or 2)
        tower(k:at(s*14,Site.heights[2],25,s*90),42,10,false,2)
        tower(k:at(s*14,Site.heights[6],25-Site.setback/2,s*90),42-Site.setback,9,false,1)
    end
end

return Facade
