local Kit = require("games.linden.scenery.buildings.kit")
local Wall = require("games.linden.scenery.buildings.wall")
local Turn = require("games.linden.scenery.buildings.coastline.frame")
local M = require("games.linden.scenery.materials")
local Masonry = require("games.linden.klint.houses.masonry")
local windows = require("games.linden.klint.houses.windows")
local Flanks = require("games.linden.klint.houses.flanks")
local tower = require("games.linden.klint.houses.towers")
local roof = require("games.linden.klint.houses.roofs")
local Details = require("games.linden.klint.oldtown.details")
local design = require("games.linden.klint.oldtown.design")
local Stoop = require("games.linden.klint.oldtown.stoop")
local iron = M.iron+0x32383a
local depth = require("games.linden.klint.houses.rook_rooms").back

-- Use the district's normal upper storeys and roofline, starting the first tier above the venue.
local function tier(k,b,scale,low,top,color)
    local w,d = (b.w-0.24)*scale,(b.d-0.24)*scale
    low = math.max(4.12,low)
    for side=-1,1,2 do
        local front = Wall.new(k,w,side*d/2,color)
        local edge = Wall.new(Turn.turn(k),d,side*w/2,color)
        front.bottom,edge.bottom = low,low
        windows(front,b,low,top-0.39)
        windows(edge,b,low,top-0.39,true)
    end
    k:box(0,top-0.195,0,w+0.22,0.39,d+0.22,color)
end

-- A high window on a closed wall, with its bar and sill.
local function window(face,x,scheme)
    face:box(x,2.25,0.025,2.78,1.12,0.061,scheme.frame)
    face:box(x,2.25,0.071,2.62,0.97,0.051,M.glass+0x39464d)
    face:box(x,2.25,0.113,0.066,1,0.044,scheme.frame)
    face:box(x,1.68,0.097,2.92,0.09,0.19,scheme.trim)
end

-- Goods come in through the middle of the rear wall, between the windows of the kitchen and the stores.
local function rear(k,b,scheme)
    local back = k:at(0,0,-b.d/2,180)
    back:box(0,1.61,0.036,4.25,3.22,0.089,scheme.frame)
    for i=1,12 do back:box(0,i*0.25,0.093,4.16,0.033,0.034,scheme.trim) end
    local wing = b.w/2-2.3
    local count = math.floor(wing/3.3)
    for s=-1,1,2 do
        for i=1,count do window(back,s*(2.3+(i-0.5)*wing/count),scheme) end
    end
end

local function base(k,b,center,scheme)
    if k.detail>2 then
        k:box(0,1.8,0,b.w,4.64,b.d,scheme.base)
        return
    end
    k:box(0,3.96,0,b.w+0.09,0.32,b.d+0.09,scheme.trim)
    k:box(0,1.69,-depth/2-0.017,b.w,4.26,b.d-depth-0.034,scheme.base)
    rear(k,b,scheme)
    for s=-1,1,2 do
        local side = k:at(s*b.w/2,0,0,s*90)
        local count = math.floor(b.d/4.1)
        for i=1,count do
            window(side,b.d*((i-0.5)/count-0.5),scheme)
        end
    end
    for s=-1,1,2 do
        local w = b.w/2+s*center-7
        local x = s*(7+w/2)-center
        k:box(x,1.69,(b.d-depth)/2,w,4.26,depth,scheme.base)
        if w>1.3 then
            local n = math.max(1,math.floor(w/2.95))
            for i=1,n do
                local bay = x+((i-0.5)/n-0.5)*w
                k:box(bay,1.9,b.d/2+0.045,w/n-0.59,2.55,0.11,iron)
                k:box(bay,1.9,b.d/2+0.109,w/n-0.8,2.29,0.035,M.glass+0x33474b)
                k:box(bay,2.46,b.d/2+0.14,w/n-0.73,0.08,0.081,iron)
                k:box(bay,1.9,b.d/2+0.14,0.08,2.33,0.081,iron)
                k:box(bay,0.58,b.d/2+0.11,w/n-0.59,0.13,0.27,scheme.trim)
            end
        end
    end
end

return function(frame,b,p)
    if b.facing and b.facing*p.c<0 then b = Flanks.reversed(b) end
    local center = (b.x-p.x)*p.c-(b.z-p.z)*p.s
    local k = frame:at(center,0,-b.d/2)
    k.panel,k.b,k.spire = Kit.panel,b,Kit.spire
    -- The outer frame stops 29.5 cm from the end of each solid wing.
    if k.detail==0 then k.drainInset=0.17 end
    local scheme = Masonry.scheme(b)
    local color = b.style=="finance" and M.exterior(M.concrete)+0xa0927d or M.exterior(M.brick)+0x825448
    base(k,b,center,scheme)
    if b.style=="finance" then tower(k,b,color,tier)
    elseif b.plaque then
        local wall,profile = design(b)
        tier(k,b,1,0,b.h,wall)
        Details.roof(k,b,wall,profile)
        if k.detail<2 then Stoop.draw(k,b) end
    else
        tier(k,b,1,0,b.h,color)
        roof(k,b,color)
    end
end
