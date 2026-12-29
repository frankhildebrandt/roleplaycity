local Details = require("games.linden.klint.oldtown.details")
local Masonry = require("games.linden.klint.oldtown.masonry")
local windows = require("games.linden.klint.oldtown.windows")
local portals = require("games.linden.klint.oldtown.portals")
local Paint = require("games.linden.scenery.traces.paint")
local M = require("games.linden.scenery.materials")

-- Rotate the working frame, not the footprint. Every elevation faces local +Z.
return function(k,b)
    if b.shed then return Details.shed(k,b) end
    local color,p = Masonry.finish(b)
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
    if b.style == "luxury" or b.style == "estate" then Details.balcony(k,b) end
    if b.style=="quay" and b.seed%7==6 and b.d>=17 then
        Details.escape(k:at(0,0,0,90),b,b.w/2)
    elseif b.style=="tenement" and b.seed%3==0 then
        Details.escape(k:at(0,0,0,180),b,b.d/2)
    end
    if b.style == "quay" and b.seed%3 == 1 and not b.shop then Details.hoist(k,b) end
    k:box(0,3.91,0,b.w+0.54,0.26,b.d+0.54,p.trim)
    k:box(0,0.15,0,b.w+0.13,0.58,b.d+0.13,M.concrete+0x60594f)
    Paint.sheet(k,0,0.018,b.d/2+0.64,b.w+0.42,1.8,M.flags+0x726f68)
end
