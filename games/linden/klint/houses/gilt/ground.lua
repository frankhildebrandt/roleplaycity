-- The ground floor: channelled stone, framed windows and, in a house without a shop, a portal below the middle axis.
local M = require("games.linden.scenery.materials")
local Axes = require("games.linden.klint.houses.gilt.axes")
local Masonry = require("games.linden.klint.houses.masonry")
local Panes = require("games.linden.klint.houses.gilt.panes")
local Rooms = require("games.linden.klint.window_rooms")
local Surface = require("games.linden.klint.houses.gilt.surface")
local Zone = require("games.linden.klint.houses.gilt.zone")
local Ground = {}
local iron,brass,lamp = M.iron+0x2a2420,0xb99358,0x01ffd89a
local street,lobby,yard = {low=0.98,high=3.12},{low=0.62,high=3.2},{low=1.62,high=2.9}

-- One wall from below the pavement to the first course. The door takes the place of the middle group.
function Ground.wall(face,b,side)
    local p,front = Masonry.scheme(b),not side and face.offset>0
    local rear = not side and not front
    local s = Surface.new(face)
    local axes = Axes.of(p,face.half*2,not side)
    if not side then table.remove(axes,(#axes+1)/2) end
    local hotel = b.frontage and b.frontage.kind=="hotel"
    local row = rear and yard or hotel and lobby or street
    Zone.draw(s,axes,{low=-0.5,high=4.12,color=p.base,joint=not rear and p.joint,trim=p.trim,plain=rear,
        rows={{floor=0,low=row.low,high=row.high}},pane=Panes.new(b,face.offset,side,true,true)})
    face.bottom = 4.12
end

-- Goods and bins use a plain steel door in the yard.
function Ground.yard(k,b)
    local z,trim = -b.d/2,Masonry.scheme(b).trim
    k:box(0,1.3,z+0.09,1.9,2.6,0.12,iron)
    k:box(0,2.72,z+0.02,2.4,0.24,0.34,trim)
end

local function lantern(k,x,z)
    k:box(x,2.62,z+0.14,0.07,0.07,0.3,iron)
    k:box(x,2.3,z+0.28,0.2,0.46,0.2,lamp)
    k:box(x,2.57,z+0.28,0.3,0.08,0.3,brass)
    k:box(x,2.04,z+0.28,0.24,0.07,0.24,brass)
end

-- Two leaves with a fanlight of bronze and glass stand deep between heavy jambs, just in front of the stone base.
local function portal(k,b,p)
    local z = b.d/2-0.12
    for side=-1,1,2 do
        k:box(side*1.42,1.6,z+0.12,0.56,3.2,0.5,p.trim)
        k:box(side*1.42,0.24,z+0.14,0.64,0.5,0.56,p.base)
    end
    k:box(0,3.36,z+0.12,3.6,0.44,0.52,p.trim)
    k:box(0,3.64,z+0.17,3.9,0.16,0.7,p.trim)
    k:panel(0,1.58,z+0.05,2.28,3.16,iron)
    for side=-1,1,2 do k:panel(side*0.53,1.34,z+0.06,0.86,2.1,M.lit+0x3e4e53) end
    k:panel(0,2.8,z+0.06,2.02,0.5,Rooms.tint(Rooms.plan(b,true),b.seed))
    if k.detail>1 then return end
    for side=-1,1,2 do lantern(k,side*2.02,z) end
    if k.detail>0 then return end
    k:box(0,1.3,z+0.06,0.1,2.56,0.08,brass)
    k:box(0,2.48,z+0.06,2.24,0.08,0.08,brass)
    for side=-1,1,2 do
        k:box(side*0.16,1.2,z+0.13,0.045,0.7,0.07,brass)
        k:box(side*0.56,0.16,z+0.06,0.94,0.24,0.06,brass)
    end
end

function Ground.draw(k,b)
    local p = Masonry.scheme(b)
    k:box(0,0.2,0,b.w-0.16,0.57,b.d-0.16,p.base)
    Ground.yard(k,b)
    portal(k,b,p)
end

return Ground
