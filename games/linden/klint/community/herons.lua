local M = require("games.linden.scenery.materials")
local Clubhouse = require("games.linden.klint.community.clubhouse")
local Paint = require("games.linden.scenery.traces.paint")
local Floor = require("games.linden.klint.community.club_zones")
local Live = require("games.linden.scenery.traces.models.live")
local night,moon,silver,black = 0x16233d,0xf2b84b,0xcfd8e0,0x1b1c1e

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
    wall=M.plaster+0x3c4a63, badge=badge, darts=-8.6, photos=-5.3, rug=0x1f2c47,
}
local tables = {{2.5,-2.4},{-2.1,-6.3},{-4.9,-6}}
Herons.zones = Floor.layout(Herons,tables,{{2.5,-2.4,2.05},{-2.1,-6.3,2.05},{-4.9,-6,2.05}})

function Herons.fit(b)
    Clubhouse.fit(b)
    b:prop("moewenhof_plattenspieler",6.6,-9.1,-90,0.94)
    b:wall(6.8,0.47,-9.1,0.7,0.94,1.2,night)
    b:prop("ton_drums",-5.3,-1.75,0)
    b:prop("ton_amp",-6.9,-2.6,64)
    b:prop("ton_gitarre",-6.7,-3.75,70)
    b:prop("ton_mikro",-4.7,-3.7,180)
    b:prop("ton_keys",-3,-3.1,155)
    b:prop("kneipe_fasstisch",-3.4,-7.4)
    b:prop("kneipe_wasserglas_benutzt",-3.6,-7.3,0,0.78)
    b:prop("kneipe_roter_priel",-3.2,-7.55,0,0.78)
    for i,t in ipairs(tables) do
        b:prop("kneipe_windlicht",t[1],t[2]-0.08,0,1.12)
        b:prop(i%2==0 and "kneipe_roter_priel" or "kneipe_kaigold",t[1]+0.19,t[2]+0.1,i*70,1.12)
        b:prop("kneipe_wasserglas_benutzt",t[1]-0.17,t[2]+0.12,i*50,1.12)
    end
    b:prop("ganghof_seekarte",7.34,-12.2,-90,1.45)
    b:prop("lotsen_buecher",-7.18,-11.4,90)
end

-- The house band plays on a carpet before the closed gate.
local function stage(k)
    Paint.sheet(k,-4.7,0.006,-2.75,4.9,3.9,M.wear+0x5d2b33)
    for s=-1,1,2 do
        Paint.sheet(k,-4.7+s*2.3,0.008,-2.75,0.07,3.7,moon)
        Paint.sheet(k,-4.7,0.008,-2.75+s*1.8,4.67,0.07,moon)
    end
    k:cord(0.009,black,{-6.8,0.016,-2.8, -6.2,0.016,-3.2, -5.9,0.016,-3.9, -6.6,0.016,-3.8})
    k:cord(0.009,black,{-4.7,0.016,-3.8, -5.3,0.016,-3.3, -6.1,0.016,-2.9, -6.8,0.016,-2.7})
    Live.setliste(k:at(-4.2,0.01,-3.5,160))
    Live.klinkenkabel(k:at(-3.7,0.01,-4,20))
end

function Herons.draw(k,b)
    Clubhouse.draw(k,b)
    if k.detail==0 then stage(k) end
end

return Herons
