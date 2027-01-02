local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.klint.expressway.retaining.paint")
local tag = require("games.linden.klint.expressway.retaining.tags")
local tint,quad,pick = Paint.tint,Paint.quad,Paint.pick
local lift = 1.87
local inks = M.palette(M.concrete,{0x232427,0x2c4470,0x84312d,0xb6b9b8,0x232427})
local papers = M.palette(M.concrete,{0xb3a88f,0x8f9a98,0xb58a5e})
-- Layers above the wall in metres. Water runs over old paint, and a groove shows through everything.
local cast,buff,second,ink,water = 0.004,0.0072,0.0104,0.0136,0.0265

-- Water from the deck leaves lime, and rust where it passes the steel. Every run fades into the pour below.
local function streaks(k,top,width,tone,roll,street)
    local n = math.floor(roll(1)*(street and 4.4 or 2.2))
    for i=1,n do
        local x = -width*(0.1+0.8*(i-0.7+0.4*roll(1+i))/n)
        local w,fall = 0.14+0.26*roll(10+i),0.3+0.6*roll(20+i)
        local color = roll(30+i)<0.4 and Paint.rust or Paint.chalk
        local y,drift = math.max(0.5,top(x)*(1-fall)),w*(roll(35+i)-0.5)
        local function edge(u) return top(u)-0.02 end
        Paint.run(k,x,w,drift,edge,y,water,tone,color)
    end
end

-- A city crew rolls a grey from the nearest bucket over each tag. None of them matches the wall. Tells how many it took.
local function covers(roll) return roll(40)<0.34 and 1 or roll(40)<0.55 and 2 or 0 end

local function cover(k,low,width,roll)
    local count = covers(roll)
    local x = -width*(0.34+0.32*roll(41))
    for i=1,count do
        local w,h,y = 0.85+0.8*roll(42+i),0.9+0.9*roll(45+i),0.45+0.45*roll(48+i)
        if y+h<low-0.2 then
            quad(k,math.max(-width+0.5,x-w),y,math.min(-0.5,x+w),y+h,i==1 and buff or second,pick(Paint.buffs,roll(51+i)))
        end
        x = x+0.9*w*(roll(55)<0.5 and -1 or 1)
    end
end

local function bills(k,width,roll)
    local x,y = -width*(0.25+0.5*roll(60)),1.05+0.3*roll(61)
    for i=0,1+math.floor(2*roll(62)) do
        local l,r,t = x+i*0.66,x+i*0.66+0.58,y+0.82-0.2*roll(63+i)
        local color = pick(papers,roll(66+i))
        k:tri(l,y+0.3*roll(69+i),ink, r,y,ink, r,t,ink,color)
        k:tri(l,y+0.3*roll(69+i),ink, r,t,ink, l,y+0.82,ink,color)
    end
end

-- Dress one pour between two joints. X runs from -width to zero, left and right are the heights of its top edge.
-- The lift lines stop short of a joint that leaks. New tags and bills keep to bare concrete, a fresh coat would cut them off.
return function(k,left,right,width,tone,x,z,street,leakLeft,leakRight)
    local function roll(key) return Paint.chance(x,z,key) end
    local function top(u) return right+(right-left)*u/width end
    local low = math.min(left,right)
    if k.detail<3 then cover(k,low,width,roll) end
    if k.detail>1 then return end
    for i=1,3 do
        local y = i*lift
        if y+0.3<low then
            local l,r = -width+(leakLeft and 0.45 or 0),leakRight and -0.45 or 0
            k:tri(l,y-0.014,cast, r,y-0.014,cast, r,y+0.018,cast,tint(k,Paint.grit,Paint.grit,Paint.grit,tone))
            k:tri(l,y-0.014,cast, r,y+0.018,cast, l,y+0.018,cast,tint(k,Paint.grit,Paint.grit,tone,Paint.grit))
            if k.detail==0 and street then
                for j=0,2 do
                    local u,v = -width*(0.17+0.33*j),y-0.62
                    k:tri(u-0.035,v,cast, u,v-0.035,cast, u+0.035,v,cast,Paint.seam)
                    k:tri(u-0.035,v,cast, u+0.035,v,cast, u,v+0.035,cast,Paint.seam)
                end
            end
        end
    end
    streaks(k,top,width,tone,roll,street)
    if low<2.4 then return end
    if covers(roll)>0 then return end
    if roll(70)<(street and 0.3 or 0.16) then
        tag(k,-width*0.78+roll(71)*width*0.2,0.95+0.45*roll(72),0.45+0.55*roll(73)*roll(76),pick(inks,roll(74)),roll(75),ink)
    elseif street and roll(70)>0.86 then
        bills(k,width,roll)
    end
end
