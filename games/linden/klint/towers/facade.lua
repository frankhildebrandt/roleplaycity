-- Puts the order of a tower on its walls, with the rooms behind the panes.
local M = require("games.linden.scenery.materials")
local Designs = require("games.linden.klint.towers.designs")
local Edge = require("games.linden.klint.towers.edge")
local Orders = require("games.linden.klint.towers.orders")
local Rooms = require("games.linden.klint.window_rooms")
local Facade = {}
local shades = {0x344656,0x3e4e53,0x42545b,0x37474e,0x495658,0x3f4a4e}
local louvres = M.iron+0x2c3134

-- Lower levels draw one wide window where the others have several narrow ones.
local plain = setmetatable({},{__mode="k"})
local function measures(k,style)
    if k.detail<2 or k.b.fine then return style end
    if not plain[style] then plain[style] = setmetatable({pitch=style.pitch*(style.group and 3 or 1.5),group=style.group and 1,every=1,
        bar=0},{__index=style}) end
    return plain[style]
end

-- Neighbouring panes of one office share its room. High houses have a storey for their plant.
local function picker(k,seed,height,style)
    local b,known,rows = k.b,{},{}
    local plan = (k.detail<2 or b.fine) and Rooms.plan(b)
    local plant = style.plant~=false and height>55 and math.floor(height/style.rise*0.62)
    return function(floor,bay)
        if floor==plant then return louvres end
        local key = floor*100+bay
        if known[key] then return known[key] end
        rows[floor] = rows[floor] or {}
        local number = seed+floor*7+bay*11
        known[key] = plan and Rooms.tint(plan,number,rows[floor])
            or (number*3+floor*floor)%13<3 and M.lit+shades[number%#shades+1] or M.glass+shades[number%#shades+1]
        return known[key]
    end
end

local function dress(k,edge,low,top,style,number)
    Orders[style.order](edge,low,top,measures(k,style),picker(k,k.b.seed+number*43+math.floor(low),top-low,style))
end

function Facade.plan(k,sides,low,top,style)
    for i,side in ipairs(sides) do dress(k,Edge.new(k,side),low,top,style,i) end
end

-- One straight wall of a house that brings its own frame, like the podium above the shops.
function Facade.wall(face,low,top,side)
    local s,half = face.offset>0 and 1 or -1,face.half
    local edge = Edge.new(face.kit,{a={-s*half,face.offset},b={s*half,face.offset},first=1,last=1})
    dress(face.kit,edge,low,top,Designs.of(face.kit.b).style,(side and 2 or 0)+s)
end

return Facade
