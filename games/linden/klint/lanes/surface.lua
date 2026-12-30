local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Repairs = require("games.linden.scenery.traces.models.repairs")
local Paving = require("games.linden.klint.wear.paving")
local Surface = {road=0.049, base=0.038, apronTop=0.046}
local iron, brass = M.iron+0x353933, M.iron+0x996c39

-- Flush concrete links the coach stands to the loop on both sides.
function Surface.apron(k,w)
    Paint.sheet(k,0,Surface.apronTop,0,w,7.36,M.concrete+0x666762)
    if k.detail>1 then return end
    for i=-1,1 do Paint.sheet(k,0,0.048,1.83*i,w,0.026,0x353639) end
end

local function lantern(k, side, bridge)
    local x, z = 0,side*(bridge and 5.79 or 4.74)
    k:post(x,0,z,0.132,5.63,iron,0.067,6)
    k:rod(x,5.32,z, x,5.92,side*2.7,0.078,iron)
    k:box(x,5.91,side*2.35,0.48,0.2,1.12,iron)
    k:box(x,5.8,side*2.35,0.39,0.08,0.92,0x18ffdc93)
    if k.detail > 1 then return end
    k:post(x,0,z,0.19,0.6,iron,0.163)
    k:post(x,0.53,z,0.18,0.051,brass)
    k:rod(x,4.76,z, x,5.77,side*3.23,0.041,iron)
end

local function drain(k, side)
    local z = side*3.11
    k:box(0,0.062,z,0.73,0.008,0.41,iron)
    for i = -3, 3 do k:box(i*0.094,0.068,z,0.045,0.006,0.33,0x202221) end
end

function Surface.draw(k,p)
    local w = p.length
    if k.detail == 3 then return end
    if p.lamp then lantern(k:at(p.shift,0,0),p.lamp,p.bridge) end
    if not p.clear and not p.entry then return end
    if k.detail > 0 then return end
    if p.index%3 == 1 then drain(k,-1) end
    if p.worn and p.index%2 == 0 then Repairs.teerflicken(k:at(0,0.051,1.9,p.index*31)) end
    if not p.bridge and w>6 then Paving.lane(k,p,Surface.road) end
end

return Surface
