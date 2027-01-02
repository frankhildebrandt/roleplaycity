local Deck = require("games.linden.klint.homes.facade.deck")
local Frame = require("games.linden.scenery.city.frame")
local Kit = require("games.linden.scenery.buildings.kit")
local M = require("games.linden.scenery.materials")
local Openings = require("games.linden.klint.homes.openings")
local Pictures = require("games.linden.klint.homes.pictures")
local Skin = require("games.linden.klint.homes.facade.skin")
local Slab = require("games.linden.klint.homes.facade.slab")
local lounges = require("games.linden.klint.homes.hotel.terrace").lounges
local signet = require("games.linden.klint.homes.hotel.signet")
local Layover = {}
local stone,shade = M.plaster+0xd8cdb9,M.plaster+0xa79a86
local bronze,dark = M.lacquer+0x5e4c3b,M.lacquer+0x23282b
local joint = M.lacquer+0x6f695f
local petrol,coral,warm = M.lacquer+0x17474e,0xea7a5c,0x01ffdcae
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
local function pane(k,b,f,along,face,o,level)
    local width = o.to-o.from
    if level>0 or k.detail>1 then
        Skin.panel(k,face,o.from,o.to,o.low,o.high,Pictures.tint(b,level,o.space))
    end
    if k.detail<2 then casement(f,along((o.from+o.to)/2),o.low,width,o.high) end
end

local function band(k,b,level,face,low,high,wall)
    local f,along = side(k,face)
    local at = -face.span/2
    for _,o in ipairs(Skin.holes(b,level,face)) do
        Skin.panel(k,face,at,o.from,low,high,wall)
        Skin.panel(k,face,o.from,o.to,low,o.low,wall)
        Skin.panel(k,face,o.from,o.to,o.high,high,wall)
        if o.door and k.detail>1 then Skin.panel(k,face,o.from,o.to,o.low,o.high,M.glass+0x34464c)
        elseif not o.door then pane(k,b,f,along,face,o,level) end
        at = o.to
    end
    Skin.panel(k,face,at,face.span/2,low,high,wall)
end

-- Rounded fins run from the lobby to the roof. Between them bronze aprons close every storey. They end inside the outer
-- fins and keep behind the frames of the windows.
local function relief(k,b,face,low,top)
    local f = side(k,face)
    local bays,width = face.upright and b.sides or b.bays,face.span-0.2
    for i=0,bays.count do
        local end_ = i==0 or i==bays.count
        local x = (i-bays.count/2)*bays.gap
        if end_ then x = x-(i==0 and -1 or 1)*pier/2 end
        if k.detail>1 then f:box(x,(low+top)/2,0.19,pier,top-low,0.38,stone)
        else f:bevel(x,(low+top)/2,0.18,pier,top-low,0.5,stone,0.13,0.02,true) end
    end
    for n=1,b.site.floors do
        local y = b.heights[n]
        f:box(0,y-0.06,0.095,width,0.92,0.17,bronze)
        if k.detail<2 then f:box(0,y+0.42,0.14,width,0.05,0.3,stone) end
        if k.detail==0 then
            for i=-2,2 do f:box(0,y-0.06+i*0.15,0.19,width,0.028,0.035,dark) end
        end
    end
end

local function plinth(k,face,low)
    local f = side(k,face)
    f:box(0,(3.34+low)/2,0.13,face.span+0.1,low-3.34,0.34,petrol)
    f:box(0,3.36,0.3,face.span+0.08,0.05,0.05,warm)
    if k.detail<2 and face.at<0 then f:box(0,0.1,0.06,face.span,0.28,0.12,shade) end
end

local function glazed(holes,from,to)
    for _,o in ipairs(holes) do if o.from<to and o.to>from then return true end end
end

-- Bronze slats screen the ground floor where kitchen and stores lie behind it, in the rhythm of the panes above.
local function screens(k,b,face)
    local f,along = side(k,face)
    local bays,holes = face.upright and b.sides or b.bays,Skin.holes(b,0,face)
    local count = k.detail<2 and 9 or 4
    for i=1,bays.count do
        local at,width = (i-(bays.count+1)/2)*bays.gap,bays.gap-0.5
        if not glazed(holes,at-width/2,at+width/2) then
            f:box(along(at),1.78,0.03,width-0.02,2.82,0.06,petrol)
            for j=0,count do f:box(along(at)+(j/count-0.5)*(width-0.06),1.78,0.08,0.06,2.84,0.1,bronze) end
            for _,y in ipairs({0.38,3.18}) do f:box(along(at),y,0.07,width,0.06,0.12,bronze) end
        end
    end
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

-- The name stands once, on a petrol board at the edge of the roof. Short struts hold it on the parapet, so the terrace
-- behind stays free.
local function skyline(k,b,top)
    local c = k:at(0,top,b.d/2+0.42)
    for i=-6,6 do
        local x = i*1.5-0.85
        c:box(x,0.62,-0.11,0.06,2.6,0.06,dark)
        if k.detail<2 then c:rod(x,0.95,-0.1,x,0.06,-0.42,0.025,dark,6) end
    end
    c:box(-0.85,1.57,-0.06,20,2.04,0.05,petrol)
    for _,y in ipairs({0.53,2.61}) do c:box(-0.85,y,-0.04,20.1,0.05,0.14,bronze) end
    if k.detail<3 then signet(c,-9.3,1.35,0,2.1,0x18000000+coral) end
end

-- Large pale slabs with narrow joints cover the terrace around the stair. Timber decks carry the two lounges.
local function terrace(k,b,y)
    if k.detail==0 then
        for i=-math.floor(b.w/2.4),math.floor(b.w/2.4) do Slab.draw(k,b,b.top,i*1.2,y+0.002,0,0.012,0.004,b.d,joint) end
        for i=-math.floor(b.d/2.4),math.floor(b.d/2.4) do Slab.draw(k,b,b.top,0,y+0.002,i*1.2,b.w,0.004,0.012,joint) end
    end
    for _,x in ipairs({-lounges.x,lounges.x}) do
        k:box(x,y+0.01,lounges.z,lounges.w,0.02,lounges.d,M.planks+0x8a6a4a)
    end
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
        if detail<3 then screens(k,b,face) end
        relief(k,b,face,low,top)
    end
    Slab.draw(k,b,deck,0,top+0.18,0,b.w,0.39,b.d,M.concrete+0xbdb4a4)
    crown(k,b,top)
    if detail<3 then
        Deck.draw(k,b,deck,shade,bronze)
        terrace(k,b,b.heights[deck])
        Deck.heads(k,b,deck,shade)
    end
    skyline(k,b,b.heights[deck]+mark)
    if detail<3 then canopy(k,b) end
end

-- Three layers give the letters a visible thickness.
function Layover.label(fonts,b)
    local y = b.y+b.heights[b.top]+mark+1.65
    for i=0,2 do
        local x,z = b:point(0.9,b.d/2+0.42-0.08+i*0.035)
        fonts.serif:sign("The Layover",x,y,z,2.5,b.yaw,i==2 and 0xffe9cf or 0xb9573f,0.06,i==2 and 2 or nil)
    end
end

return Layover
