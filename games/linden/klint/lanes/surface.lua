local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Repairs = require("games.linden.scenery.traces.models.repairs")
local Paving = require("games.linden.klint.wear.paving")
local Lantern = require("games.linden.klint.lanes.lantern")
local Surface = {road=0.049, base=0.038, apronTop=0.046}
local iron = M.iron+0x353933

-- Flush concrete links the coach stands to the loop on both sides.
function Surface.apron(k,w)
    Paint.sheet(k,0,Surface.apronTop,0,w,7.36,M.concrete+0x666762)
    if k.detail>1 then return end
    for i=-1,1 do Paint.sheet(k,0,0.048,1.83*i,w,0.026,0x353639) end
end

local function drain(k, side)
    local z = side*3.11
    k:box(0,0.062,z,0.73,0.008,0.41,iron)
    for i = -3, 3 do k:box(i*0.094,0.068,z,0.045,0.006,0.33,0x202221) end
end

function Surface.draw(k,p)
    local w = p.length
    if k.detail == 3 then return end
    if p.lamp then Lantern.draw(k,p) end
    if not p.clear and not p.entry then return end
    if k.detail > 0 then return end
    if p.index%3 == 1 then drain(k,-1) end
    if p.worn and p.index%2 == 0 then Repairs.teerflicken(k:at(0,0.051,1.9,p.index*31)) end
    if not p.bridge and w>6 then Paving.lane(k,p,Surface.road) end
end

return Surface
