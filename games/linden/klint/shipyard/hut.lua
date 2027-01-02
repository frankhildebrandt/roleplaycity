-- The tool store of the slip crew, a worn container with a lamp over its bench.
local M = require("games.linden.scenery.materials")
local Quay = require("games.linden.scenery.coast.quay")
local shell, iron, top = M.iron+0x3f5f5c, M.iron+0x383c39, M.planks+0x6d543d
local Hut = {w=6.2, d=3.4, h=2.7}

function Hut.draw(k)
    local box = k:at(0,0,-0.45)
    box.iron,box.cream = iron,0xa49f90
    if k.detail > 1 then box:box(0,1.3,0,6.1,2.6,2.44,shell) else Quay.container(box,{color=shell}) end
    k:box(-1,0.86,1.25,2.6,0.08,0.7,top)
    k:box(0.9,2.34,0.86,0.5,0.1,0.16,0x18ffdb9a)
    if k.detail > 1 then return end
    for s = -1,1,2 do
        for t = -1,1,2 do k:box(-1+s*1.2,0.42,1.25+t*0.28,0.08,0.84,0.08,iron) end
    end
    k:box(-1.8,1.02,1.25,0.22,0.24,0.34,M.iron+0x35566b)
    k:box(-1.2,0.99,1.3,0.62,0.18,0.24,M.iron+0x8b3126,8)
    k:post(0,0.9,1.2,0.09,0.24,M.iron+0x8d8f88,0.09,8)
    k:post(2.2,0,1.1,0.29,0.88,M.iron+0x7f3b2c,0.29,k.detail == 0 and 12 or 6)
end

return Hut
