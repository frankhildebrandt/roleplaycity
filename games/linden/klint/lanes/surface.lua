local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Repairs = require("games.linden.scenery.traces.models.repairs")
local Surface = {road=0.049, base=0.038, bend=0.052, apronTop=0.046}
local iron, brass = M.iron+0x353933, M.iron+0x996c39
local road, stone = M.asphalt+0x383939, M.flags+0x73706a
local faded, white = M.chalk+0xbd8943, M.chalk+0xb7b4a4

-- The exposed base remains below the carriageway where the raised pavement drops away.
function Surface.corner(k)
    k:post(0,-0.05,0,5,0.091,stone,5,16)
    k:post(0,Surface.bend-0.012,0,3.5,0.012,road,3.5,16)
end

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
    local w, half = p.length, p.bridge and 6 or 5
    k:box(0,Surface.base-0.086,0,w,0.172,half*2,stone)
    k:box(0,Surface.road-0.024,0,w,0.048,7,road)
    if k.detail == 3 then return end
    if p.lamp then lantern(k:at(p.shift,0,0),p.lamp,p.bridge) end
    if not p.clear and not p.entry then return end
    for s = -1, 1, 2 do
        Paint.sheet(k,0,0.058,s*3.28,w,0.088,white)
        Paint.sheet(k,0,0.059,s*0.13,w,0.093,faded)
    end
    if k.detail > 0 then return end
    if p.index%3 == 1 then drain(k,-1) end
    if p.worn and p.index%2 == 0 then Repairs.teerflicken(k:at(0,0.051,1.9,p.index*31)) end
end

return Surface
