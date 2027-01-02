-- How the houses of Gilt Terrace end at the sky: a deep cornice, or one or two storeys that step back behind a parapet
-- with raised piers. The outline is the same from every distance. Nobody lives behind the panes above real homes.
local M = require("games.linden.scenery.materials")
local Axes = require("games.linden.klint.houses.gilt.axes")
local Design = require("games.linden.klint.houses.gilt.design")
local Frame = require("games.linden.scenery.buildings.coastline.frame")
local Panes = require("games.linden.klint.houses.gilt.panes")
local Surface = require("games.linden.klint.houses.gilt.surface")
local Wall = require("games.linden.scenery.buildings.wall")
local Zone = require("games.linden.klint.houses.gilt.zone")
local Crown = {}
local felt,louvres = M.iron+0x3a4144,M.iron+0x3b4246

-- A parapet with its coping and a step in the middle of the street front.
local function parapet(ring,k,b,p,color)
    ring(k,b.w-0.08,b.d-0.08,b.h,0.85,0.4,color)
    ring(k,b.w+0.14,b.d+0.14,b.h+0.85,0.2,0.54,p.trim)
    local w,z = b.w*(0.22+b.seed%3*0.06),b.d/2-0.26
    k:box(0,b.h+1.55,z,w,1,0.44,color)
    k:box(0,b.h+2.13,z,w+0.3,0.18,0.62,p.trim)
    if b.seed%2==0 then
        k:box(0,b.h+2.62,z,w*0.5,0.8,0.44,color)
        k:box(0,b.h+3.1,z,w*0.5+0.3,0.18,0.62,p.trim)
    end
    for side=-1,1,2 do k:box(side*(w/2+0.9),b.h+1.2,z,0.9,0.72,0.66,p.trim) end
end

local function storey(k,b,p,color,inset,y)
    local w,d,high = b.w-2*inset,b.d-2*inset,y+3.5
    local whole = k.detail<3 or b.fine
    local function louvred() return louvres end
    for s=-1,1,2 do
        for i,face in ipairs({Wall.new(k,w,s*d/2,color),Wall.new(Frame.turn(k),d,s*w/2,color)}) do
            Zone.draw(Surface.new(face),Axes.of(p,face.half*2,i==1,not whole),{low=y,high=high,color=color,corner=p.trim,trim=p.trim,
                plain=true,rows={{floor=90+math.floor(y),low=y+0.75,high=y+2.75}},pane=b.residents and louvred or Panes.new(b,face.offset,i==2,whole)})
        end
    end
    k:box(0,high+0.13,0,w+0.7,0.26,d+0.7,p.trim)
    k:box(0,high+0.29,0,w+0.4,0.06,d+0.4,felt)
    return high+0.32
end

-- Gives the height on which the lift house and the tanks stand.
function Crown.draw(ring,k,b,color)
    local p = Design.of(b)
    if b.h<=34 or b.w<20 or b.d<17 then
        local reach = b.w<18 and 0.14 or 1.1
        ring(k,b.w+reach,b.d+1.1,b.h-0.34,0.58,1.2,p.trim)
        ring(k,b.w-0.08,b.d-0.08,b.h+0.24,0.55,0.4,color)
        ring(k,b.w+0.14,b.d+0.14,b.h+0.79,0.2,0.54,p.trim)
        return b.h
    end
    parapet(ring,k,b,p,color)
    local y = storey(k,b,p,color,2.7,b.h)
    return b.h>42 and b.w>=34 and b.d>=26 and storey(k,b,p,color,5.4,y) or y
end

return Crown
