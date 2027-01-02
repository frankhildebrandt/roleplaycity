local Bay = require("games.linden.klint.oldtown.bay")
local cornice = require("games.linden.klint.oldtown.cornice")
local dressing = require("games.linden.klint.oldtown.dressing")
local eaves = require("games.linden.klint.oldtown.eaves")
local ivy = require("games.linden.klint.oldtown.ivy")
local planting = require("games.linden.klint.oldtown.planting")
local residence = require("games.linden.klint.breakers.residence")
local Details = require("games.linden.klint.oldtown.details")
local design = require("games.linden.klint.oldtown.design")
local windows = require("games.linden.klint.oldtown.windows")
local portals = require("games.linden.klint.oldtown.portals")
local M = require("games.linden.scenery.materials")
local plinth = require("games.linden.klint.oldtown.plinth")

-- Rotate the working frame, not the footprint. Every elevation faces local +Z.
return function(k,b)
    if b.home then return residence(k,b) end
    if b.shed then return Details.shed(k,b) end
    local color,p = design(b)
    for i=0,3 do
        local side = i%2==1
        local w,z = side and b.d or b.w,(side and b.w or b.d)/2
        local face = i==0 and k or k:at(0,0,0,i*90)
        face.b,face.panel = b,k.panel
        windows(face,b,i==0 and color or p.party,p,w,z,i==0)
        if k.detail<3 then portals(face,b,p,w,z,i) end
    end
    Details.roof(k,b,p.roof=="ridge" and p.party or color,p)
    if p.cornice and p.roof=="flat" then (p.cornice=="tiled" and eaves or cornice)(k,b,p) end
    if k.detail<3 then k:box(0,3.91,0,b.w+0.34,0.24,b.d+0.34,p.belt) end
    if b.wharf then Details.berth(k,b) end
    if k.detail > 2 then return end
    if p.fixture=="balcony" then Details.balcony(k,b,p)
    elseif p.fixture=="stairs" then Details.escape(k,b,b.d/2,p.metal)
    elseif p.fixture=="hoist" and not b.shop then Details.hoist(k,b)
    elseif p.fixture=="bay" then Bay.draw(k,b,p) end
    if p.ivy then ivy(k,b,p) end
    if k.detail > 1 then return end
    planting(k,b,p)
    if p.accent and k.detail==0 then dressing(k,b,p) end
    k:box(0,0.15,0,b.w+0.13,0.58,b.d+0.13,M.concrete+0x60594f)
    plinth(k,b,p)
end
