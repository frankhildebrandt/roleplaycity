local Site = require("games.linden.klint.saltlight.site")
local Plan = require("games.linden.klint.saltlight.plan")
local Brand = require("games.linden.klint.saltlight.brand")
local F = require("games.linden.klint.saltlight.finish")
local Pavement = require("games.linden.klint.lanes.height")
local Markings = require("games.linden.klint.parking.markings")
local Planting = require("games.linden.klint.planting")
local Court = {island={u1=-18.2,u2=-13.2,v=8.3}}
local c,low = Site.court,Site.court.low
local island = Court.island

-- A sheet between two lines across the forecourt, each with its own height and its own reach to both sides.
local function sheet(k,u,y,a,b,w,h,p,q,color)
    k:tri(u,y,a,w,h,q,w,h,p,color)
    k:tri(u,y,a,u,y,b,w,h,q,color)
end

-- Where the pavement begins in front of a drive.
local function edge(v)
    local u = c.u1
    while u>Site.reach and Pavement.lift(Site.point(u,v))<=0 do u = u-0.05 end
    return u-0.1
end

local function drive(k,d)
    local a,b = edge(d.v1),edge(d.v2)
    k:tri(a,low,d.v1,c.u1,low,d.v2,c.u1,low,d.v1,F.court)
    k:tri(a,low,d.v1,b,low,d.v2,c.u1,low,d.v2,F.court)
end

-- Bands of dark stone divide the paving every three metres, in step with the bays. It meets the deck inside the house wall.
local function paving(k)
    local top,last = Site.levels.deck,c.u2+0.01
    sheet(k,c.u1,low,-c.v,c.v,c.flat,top,-c.v,c.v,F.court)
    k:box((c.flat+last)/2,top-0.1,0,last-c.flat,0.2,2*c.v,F.court)
    for s=-1,1,2 do k:box((c.u1+c.u2)/2,low-0.25,s*(c.v+0.12),c.u2-c.u1,0.5,0.24,F.coping) end
    if k.detail>1 then return end
    for v=-15,15,3 do
        sheet(k,c.u1,low+0.006,v-0.07,v+0.07,c.flat,top+0.006,v-0.07,v+0.07,F.plinth)
        k:box((c.flat+last)/2,top+0.002,v,last-c.flat,0.008,0.14,F.plinth)
    end
end

local function kerbs(k)
    for s=-1,1,2 do
        for i=0,8 do
            local u = c.u1+(c.flat-c.u1)*(i+0.5)/9
            k:box(u,Plan.slope(u)-0.1,s*(c.v+0.12),(c.flat-c.u1)/9,0.34,0.24,F.coping)
        end
        k:box((c.flat+c.u2)/2,Site.levels.deck-0.1,s*(c.v+0.12),c.u2-c.flat,0.34,0.24,F.coping)
    end
end

-- A planted bed screens the drive from the road. The low stone in front carries the name.
local function bed(b)
    local d,top = island,1.02
    b:wall(d.u1,d.u2,-d.v,d.v,-0.2,top-0.1,F.lime)
    b:box(d.u1-0.05,d.u2+0.05,-d.v-0.05,d.v+0.05,top-0.1,top,F.coping)
    b:box(d.u1+0.25,d.u2-0.25,-d.v+0.25,d.v-0.25,top,top+0.02,F.soil)
    b:draw((d.u1+d.u2)/2,0,1,function(k)
        for i=0,2 do Planting.border(k:at(d.u1+1+i*1.5,top,0,-90),2*d.v-0.8,11+i*5,i==1) end
    end)
    local s = Brand.stele
    b:wall(s.u-0.15,s.u+0.15,-s.w/2,s.w/2,-0.2,low+s.h,F.stone)
end

local function bays(b)
    b:draw(-4.5,0,1,function(k)
        for s=-1,1,2 do
            Markings.row(k:at(-4.5,Site.levels.deck,s*9.1,90),{centre=0,z=0,count=2,width=3,nearest=s>0 and 2 or 1,accessible=s<0})
        end
    end)
end

-- Uplights graze the limewash between narrow beds of sea grass along the facade.
local function facade(b)
    local top = Site.levels.deck
    for s=-1,1,2 do
        local v1,v2 = math.min(s*5.6,s*16.6),math.max(s*5.6,s*16.6)
        b:wall(-1.5,-0.02,v1,v2,top-0.1,top+0.3,F.coping)
        b:draw(-0.76,(v1+v2)/2,1,function(k) Planting.border(k:at(-0.76,top+0.3,(v1+v2)/2,-90),v2-v1-0.3,7+s,true) end)
        for i=0,2 do b:light(-0.9,top+0.75,s*(7.2+i*4),4.2,F.warm,0.85) end
    end
end

function Court.build(b)
    b:draw(-9,0,3,paving)
    b:draw(-9,-1,1,kerbs)
    for _,d in ipairs(Site.drives) do b:draw(c.u1-1,(d.v1+d.v2)/2,3,function(k) drive(k,d) end) end
    bed(b)
    bays(b)
    facade(b)
    for s=-1,1,2 do b:light(-10,3.1,s*11,11,F.warm,0.8,false,true) end
end

return Court
