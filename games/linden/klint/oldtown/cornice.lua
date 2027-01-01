local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local sheet = {M.iron+0x3c4a40,M.iron+0x57382f,M.iron+0x6e6552,M.iron+0x363b40}

-- A pressed metal cornice closes the front of a walk-up above the top windows. Its crown rests on one bracket between
-- each pair of windows. The outline stays the same from every distance.
return function(k,b,p)
    local z,color = b.d/2,sheet[b.seed%#sheet+1]
    local count = math.max(2,math.floor(b.w/p.pitch))
    k:box(0,b.h+0.12,z+0.1,b.w+0.24,0.86,0.3,color)
    k:box(0,b.h+0.63,z+0.27,b.w+0.52,0.17,0.94,color)
    if k.detail>2 then return end
    for i=0,count do
        local x = (i/count-0.5)*(b.w-0.5)
        if k.detail<2 then k:box(x,b.h+0.17,z+0.43,0.19,0.76,0.4,color)
        else Paint.face(k,x,b.h+0.17,z+0.6,0.19,0.76,color) end
    end
    if k.detail==0 then k:box(0,b.h-0.2,z+0.29,b.w+0.34,0.09,0.1,color) end
end
