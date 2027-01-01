local Deck = require("games.linden.klint.homes.facade.deck")
local Frame = require("games.linden.scenery.city.frame")
local Kit = require("games.linden.scenery.buildings.kit")
local M = require("games.linden.scenery.materials")
local Openings = require("games.linden.klint.homes.openings")
local Rooms = require("games.linden.klint.window_rooms")
local Skin = require("games.linden.klint.homes.facade.skin")
local Slab = require("games.linden.klint.homes.facade.slab")
local signet = require("games.linden.klint.homes.hotel.signet")
local Layover = {}
local stone,shade = M.plaster+0xd8cdb9,M.plaster+0xa79a86
local bronze,dark = M.lacquer+0x5e4c3b,M.lacquer+0x23282b
local petrol,coral,warm = M.lacquer+0x17474e,0xea7a5c,0x01ffdcae
local guests = Rooms.plan({frontage={kind="hotel"}})
local pier,mark = 0.36,1.05

-- A frame at one outer wall. X runs along the wall, Z points to the street.
local function side(k,face)
    local out = face.at<0 and -1 or 1
    local f = face.upright and k:at(face.at,0,0,out*90) or k:at(0,0,face.at,out==1 and 0 or 180)
    local sign = face.upright and -out or out
    return f,function(at) return at*sign end
end

local function casement(f,x,low,width,high)
    local middle,h = (low+high)/2,high-low
    for s=-1,1,2 do f:box(x+s*(width/2-0.03),middle,0.045,0.06,h,0.09,dark) end
    f:box(x,low+0.03,0.045,width,0.06,0.09,dark)
    f:box(x,high-0.03,0.045,width,0.06,0.09,dark)
    f:box(x-width*0.2,middle,0.035,0.045,h,0.07,dark)
end

-- Glass, then a slim dark frame. Lobby panes belong to the rooms behind and only appear here from afar.
local function pane(k,b,f,along,face,o,seed,level)
    local width = o.to-o.from
    if level>0 or k.detail>1 then
        Skin.panel(k,face,o.from,o.to,o.low,o.high,Rooms.tint(level>0 and guests or Rooms.plan({frontage={kind="hotel"}},true),seed))
    end
    if k.detail<2 then casement(f,along((o.from+o.to)/2),o.low,width,o.high) end
end

local function band(k,b,level,face,low,high,wall)
    local f,along = side(k,face)
    local at = -face.span/2
    for i,o in ipairs(Skin.holes(b,level,face)) do
        Skin.panel(k,face,at,o.from,low,high,wall)
        Skin.panel(k,face,o.from,o.to,low,o.low,wall)
        Skin.panel(k,face,o.from,o.to,o.high,high,wall)
        if o.door and k.detail>1 then Skin.panel(k,face,o.from,o.to,o.low,o.high,M.glass+0x34464c)
        elseif not o.door then pane(k,b,f,along,face,o,b.seed+level*13+i*29+math.floor(face.at*3),level) end
        at = o.to
    end
    Skin.panel(k,face,at,face.span/2,low,high,wall)
end

-- Rounded fins run from the lobby to the roof. Between them bronze aprons close every storey.
local function relief(k,b,face,low,top)
    local f = side(k,face)
    local bays = face.upright and b.sides or b.bays
    for i=0,bays.count do
        local end_ = i==0 or i==bays.count
        local x = (i-bays.count/2)*bays.gap
        if end_ then x = x-(i==0 and -1 or 1)*pier/2 end
        if k.detail>1 then f:box(x,(low+top)/2,0.19,pier,top-low,0.38,stone)
        else f:bevel(x,(low+top)/2,0.18,pier,top-low,0.5,stone,0.13,0.02,true) end
    end
    for n=1,b.site.floors do
        local y = b.heights[n]
        f:box(0,y-0.06,0.09,face.span,0.92,0.18,bronze)
        if k.detail<2 then f:box(0,y+0.42,0.14,face.span,0.05,0.3,stone) end
        if k.detail==0 then
            for i=-2,2 do f:box(0,y-0.06+i*0.15,0.19,face.span,0.028,0.035,dark) end
        end
    end
end

local function plinth(k,face,low)
    local f = side(k,face)
    f:box(0,(3.34+low)/2,0.13,face.span+0.1,low-3.34,0.34,petrol)
    f:box(0,3.36,0.3,face.span+0.1,0.05,0.05,warm)
    if k.detail<2 and face.at<0 then f:box(0,0.1,0.06,face.span,0.28,0.12,shade) end
end

-- The canopy hangs from four slim rods. Its edge is rolled and carries a coral line.
local function canopy(k,b)
    local z = b.d/2
    local c = k:at(0,0,z)
    c:bevel(0,3.52,1.72,11.6,0.34,3.6,petrol,0.16,0.14,true)
    c:box(0,3.33,1.72,11.1,0.03,3.1,stone)
    c:box(0,3.46,3.53,11.1,0.035,0.03,coral)
    if k.detail>1 then return end
    for i=-2,2 do c:box(i*2.1,3.31,1.8,1.3,0.025,0.1,warm) end
    for s=-1,1,2 do
        for t=0,1 do c:rod(s*(1.9+3.2*t),3.69,2.9,s*(1.9+3.2*t),5.9,0.12,0.022,dark,8) end
        c:bevel(s*3.1,0.27,1.05,1.5,0.5,0.62,petrol,0.08,0.05,true)
        for i=-2,2 do c:ball(s*3.1+i*0.27,0.72+(i%2)*0.06,1.05,0.26,M.leaves+(i%2==0 and 0x42573a or 0x5a714a),0.33) end
    end
    c:box(0,-0.005,1.8,4.2,0.03,3,M.wear+0x39474a)
    signet(c,0,3.53,3.56,0.25,0xf3e3c6)
end

-- The name stands once, in letters on the edge of the roof.
local function skyline(k,b,top)
    local c = k:at(0,top,b.d/2-0.35)
    for i=-5,5 do
        c:box(i*1.5,0.95,-0.1,0.06,1.9,0.06,dark)
        c:rod(i*1.5,1.35,-0.12,i*1.5,0.02,-1.3,0.03,dark,6)
    end
    for _,y in ipairs({1.02,1.8}) do c:box(0,y,-0.07,15.6,0.07,0.07,dark) end
    if k.detail<3 then signet(c,-9.3,1.35,0,2.1,0x18000000+coral) end
end

local function crown(k,b,top)
    for s=-1,1,2 do
        k:bevel(0,top+0.06,s*(b.d/2+0.28),b.w+1.9,0.3,1.3,stone,0.12,0.1,true)
        k:bevel(s*(b.w/2+0.28),top+0.06,0,1.3,0.3,b.d+0.1,stone,0.12,0.1,true)
    end
end

-- The hotel at the airport: lime-coloured fins, deep panes and a dark glass lobby below them.
function Layover.draw(g,origin,b,detail)
    local k = Frame.new(g,origin,b,detail)
    k.b,k.panel = {kind="block",seed=b.seed},Kit.panel
    if detail==0 then k.furniture = origin.furniture end
    local deck,low = b.top,b.heights[1]-0.46
    local top = b.heights[deck]-0.39
    for _,face in ipairs(Openings.faces(b,0)) do
        band(k,b,0,face,-0.5,low,dark)
        for n=1,b.site.floors do band(k,b,n,face,n==1 and low or b.heights[n],b.heights[n+1] or top,shade) end
        plinth(k,face,low)
        relief(k,b,face,low,top)
    end
    Slab.draw(k,b,deck,0,top+0.18,0,b.w,0.39,b.d,M.roof+0x4b4d4b)
    crown(k,b,top)
    if detail<3 then
        Deck.draw(k,b,deck,shade)
        Deck.heads(k,b,deck,shade)
    end
    skyline(k,b,b.heights[deck]+mark)
    if detail<3 then canopy(k,b) end
end

-- Three layers give the letters a visible thickness.
function Layover.label(fonts,b)
    local y = b.y+b.heights[b.top]+mark+1.65
    for i=0,2 do
        local x,z = b:point(0.9,b.d/2-0.33+i*0.035)
        fonts.serif:sign("The Layover",x,y,z,2.5,b.yaw,i==2 and 0xffe9cf or 0xb9573f,0.06,i==2 and 2 or nil)
    end
end

return Layover
