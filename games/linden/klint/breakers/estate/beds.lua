local M = require("games.linden.scenery.materials")
local Planting = require("games.linden.klint.planting")
local Beds = {}
local stone,soil = M.concrete+0xd8cfbf,M.soil+0x574736
local depth,rim = 0.74,0.46
-- Middle of each raised bed. Together they part the pool terrace from the lawn and leave a gap that leads to the fire.
local beds = {{u=-8.3,v=16.5,w=6.2},{u=-0.3,v=16.5,w=6.2}}

function Beds.solids(put)
    for _,b in ipairs(beds) do put(b.u,b.v,b.w,depth,0,rim) end
end

function Beds.draw(k)
    for i,b in ipairs(beds) do
        k:box(b.u,rim/2,b.v,b.w,rim,depth,stone)
        k:box(b.u,rim+0.003,b.v,b.w-0.16,0.012,depth-0.16,soil)
        if k.detail<3 then Planting.border(k:at(b.u,rim,b.v),b.w-0.2,31+i*7,true) end
    end
end

return Beds
