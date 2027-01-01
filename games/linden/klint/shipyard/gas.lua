-- Oxygen and acetylene stand chained in their frame, with the welding set beside them.
local M = require("games.linden.scenery.materials")
local C = require("games.linden.scenery.traces.palette")
local steel, oxygen, acetylene = M.iron+0x3d4341, M.iron+0x3f6f86, M.iron+0x8b3a2c
local set, cable = M.iron+0xb8862f, M.wear+0x232627
local Gas = {w=2.7, d=0.8, h=1.75}

function Gas.draw(k,seed)
    local sides = k.detail == 0 and 12 or 6
    for i = 0,4 do
        local x,z = -1.15+i*0.29,(i%2)*0.2-0.1
        local color = (i+seed)%3 == 0 and acetylene or oxygen
        k:post(x,0.05,z,0.115,1.3,color,0.115,sides)
        if k.detail < 2 then
            k:post(x,1.35,z,0.115,0.1,color,0.05,sides)
            k:post(x,1.45,z,0.04,0.13,C.ochre,0.04,6)
        end
    end
    k:box(0.8,0.52,0,0.95,0.72,0.56,set)
    if k.detail > 1 then return end
    for s = -1,1,2 do
        k:box(-0.57,0.95,s*0.34,1.62,0.05,0.04,steel)
        for t = -1,1,2 do k:post(-0.57+t*0.8,0,s*0.34,0.03,1.7,steel,0.03,4) end
        k:rod(0.8+s*0.3,0.14,-0.32,0.8+s*0.3,0.14,0.32,0.14,cable,sides)
    end
    if k.detail > 0 then return end
    k:box(0.8,0.62,0.285,0.5,0.3,0.02,steel)
    k:cord(0.022,cable,{0.6,0.5,0.3, 0.5,0.05,0.8, -0.2,0.03,1.2, 0.5,0.03,1.7, 1.5,0.03,1.5, 2.2,0.03,2.3})
    k:loop(1.4,0.06,0.9,0.34,0.3,0.03,cable,false,12)
    k:loop(1.43,0.11,0.92,0.31,0.28,0.03,cable,false,12)
end

return Gas
