local dressing = require("games.linden.klint.oldtown.dressing")
local planting = require("games.linden.klint.oldtown.planting")
local residence = require("games.linden.klint.breakers.residence")
local Details = require("games.linden.klint.oldtown.details")
local design = require("games.linden.klint.oldtown.design")
local windows = require("games.linden.klint.oldtown.windows")
local portals = require("games.linden.klint.oldtown.portals")
local M = require("games.linden.scenery.materials")
local mend = require("games.linden.klint.wear.masonry")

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
        windows(face,b,color,p,w,z,i==0)
        if k.detail<2 then portals(face,b,p,w,z,i) end
    end
    Details.roof(k,b,color,p)
    if b.wharf then Details.berth(k,b) end
    if k.detail > 1 then return end
    planting(k,b,p)
    if p.accent and k.detail==0 then dressing(k,b,p) end
    if p.fixture=="balcony" then Details.balcony(k,b)
    elseif p.fixture=="stairs" then Details.escape(k,b,b.d/2)
    elseif p.fixture=="hoist" and not b.shop then Details.hoist(k,b)
    elseif p.fixture=="bay" then Details.bay(k,b,p) end
    k:box(0,3.91,0,b.w+0.54,0.26,b.d+0.54,p.trim)
    k:box(0,0.15,0,b.w+0.13,0.58,b.d+0.13,M.concrete+0x60594f)
    if k.detail==0 and not b.shop and b.seed%7<2 then
        local side = b.seed%2==0 and 1 or -1
        if p.entrance=="side" then side=-side end
        mend(k,side*(b.w/2-1.42),0.234,b.d/2+0.069,b.seed,2)
    end
end
