local M = require("games.linden.scenery.materials")
local Clubhouse = require("games.linden.klint.community.clubhouse")
local night,moon,silver = 0x16233d,0xf2b84b,0xcfd8e0

-- The badge shows a heron standing on a piston in front of the full moon.
local function badge(k,r)
    k:rod(0,0,0,0,0,0.03,r,night,36)
    k:loop(0,0,0.03,0.94*r,0.94*r,0.045*r,silver,true,36)
    k:rod(0.04*r,0.08*r,0.03,0.04*r,0.08*r,0.045,0.68*r,moon,32)
    local z = 0.07
    local function tri(a,b,c,d,e,f) k:tri(a*r,b*r,z,c*r,d*r,z,e*r,f*r,z,night) end
    -- Body and folded wing, tail to the left.
    tri(-0.42,-0.2,0.02,-0.22,0.16,0.1)
    tri(-0.42,-0.2,0.16,0.1,-0.06,0.12)
    -- Beak and crest.
    tri(0.12,0.44,0.62,0.4,0.12,0.54)
    tri(-0.22,0.56,0.08,0.48,0.08,0.57)
    k:cord(0.05*r,night,{0.12*r,0.06*r,z,0.24*r,0.16*r,z,0.2*r,0.27*r,z,0.06*r,0.34*r,z,0.02*r,0.43*r,z,0.1*r,0.5*r,z})
    k:oval(0.09*r,0.49*r,z,0.075*r,0.065*r,0.02,10,night)
    k:rod(-0.06*r,-0.18*r,z,-0.04*r,-0.56*r,z,0.022*r,night,6)
    k:cord(0.02*r,night,{0.03*r,-0.18*r,z,0.17*r,-0.3*r,z,0.02*r,-0.38*r,z})
    k:box(-0.04*r,-0.67*r,z,0.42*r,0.2*r,0.05,silver)
    for i=0,1 do k:box(-0.04*r,(-0.63-i*0.06)*r,z+0.03,0.42*r,0.02*r,0.02,night) end
    k:rod(-0.04*r,-0.77*r,z,-0.04*r,-0.88*r,z,0.045*r,silver,6)
end

local Herons = {
    shop=true, curtained=true, name="NIGHT HERONS MC", trim=night, ink=moon, glow=0x5fa0ff,
    skin=M.exterior(M.concrete)+0x59626d, floor=M.planks+0x4f4238, cloth=0x1f4a6e,
    wall=M.plaster+0x3c4a63, paints={0x16233d,0xd8dde2,0x8a6a24}, badge=badge,
}

function Herons.fit(b)
    Clubhouse.fit(b)
    b:prop("moewenhof_plattenspieler",6.6,-9.1,-90,0.95)
    b:wall(6.8,0.47,-9.1,0.7,0.94,1.2,night)
end

Herons.draw = Clubhouse.draw

return Herons
