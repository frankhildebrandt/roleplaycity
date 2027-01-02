-- Puts the order of a tower on its walls, with the rooms behind the panes.
local M = require("games.linden.scenery.materials")
local Designs = require("games.linden.klint.towers.designs")
local Lights = require("games.linden.klint.towers.lights")
local Edge = require("games.linden.klint.towers.edge")
local Orders = require("games.linden.klint.towers.orders")
local Tones = require("games.linden.klint.towers.tones")
local Rooms = require("games.linden.klint.window_rooms")
local Facade = {}
local shades = {0x344656,0x3e4e53,0x42545b,0x37474e,0x495658,0x3f4a4e}
-- Closed blinds and sun-proof glass.
local veils = {0xa9a89c,0x8d9492,0x5c6c74,0xb9b5a6,0x46545c}

-- A style with other measures. The cache keeps them to one table for each style.
local function variant(measure)
    local known = setmetatable({},{__mode="k"})
    return function(style)
        if not known[style] then known[style] = setmetatable(measure(style),{__index=style}) end
        return known[style]
    end
end

-- Lower levels draw one wide window where the others have several narrow ones, and no piers closer than five metres.
local plain = variant(function(style)
    if style.order=="piers" and style.light then return {light=false,pitch=math.max(style.pitch,5)} end
    return {pitch=style.pitch*(style.group and 3 or 1.5),group=style.group and 1,every=1,bar=0,blinds=0}
end)

-- The storeys between the shops and the first setback hold a banking hall behind high windows.
local hall = variant(function(style)
    if style.order=="piers" then return {rise=6.4,sill=0.14,plant=false,belt=false,transom=true} end
    return style.order=="curtain" and {rise=5.6,sill=0.12,plant=false} or {}
end)

-- Neighbouring panes of one office share its room. Guests switch their lamps one by one, offices work in groups. A few
-- dark offices have their blinds down.
local function picker(k,side,low,style)
    local b,known,rows = k.b,{},{}
    local seed,base = b.seed+side*43+math.floor(low),math.floor(low/style.rise+0.5)
    local guests = b.frontage and b.frontage.kind=="hotel"
    local plan = (k.detail<3 or b.fine) and Rooms.plan(b)
    return function(floor,bay)
        local key = floor*100+bay
        if known[key] then return known[key] end
        rows[floor] = rows[floor] or {}
        local number = seed+floor*7+bay*11
        local lit = nil
        if not guests then lit = Lights.on(b.seed,base+floor,side,bay) end
        local veil = Tones.share(seed%997,floor,bay)/math.max(style.blinds or 0,0.001)
        if veil<1 and not lit then known[key] = M.glass+veils[1+math.floor(veil*#veils)]
        else
            known[key] = plan and Rooms.tint(plan,number,rows[floor],lit)
                or ((lit or guests and number%17<8) and M.lit or M.glass)+shades[number%#shades+1]
        end
        return known[key]
    end
end

-- High houses have a storey for their plant.
local function dress(k,edge,low,top,style,number)
    local height = top-low
    local plant = style.plant~=false and height>55 and math.floor(height/style.rise*0.62)
    local measures = (k.detail<3 or k.b.fine) and style or plain(style)
    Orders[style.order](edge,low,top,measures,picker(k,number,low,style),plant)
end

function Facade.plan(k,sides,low,top,style)
    for i,side in ipairs(sides) do dress(k,Edge.new(k,side),low,top,style,i) end
end

function Facade.finials(k,sides,top,style)
    for _,side in ipairs(sides) do Orders.finials(Edge.new(k,side),top,style) end
end

-- One straight wall of a house that brings its own frame, like the podium above the shops.
function Facade.wall(face,low,top,side)
    local s,half = face.offset>0 and 1 or -1,face.half
    local edge = Edge.new(face.kit,{a={-s*half,face.offset},b={s*half,face.offset},first=1,last=1})
    dress(face.kit,edge,low,top,hall(Designs.of(face.kit.b).style),(side and 2 or 0)+s)
end

return Facade
