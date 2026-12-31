local M = require("games.linden.scenery.materials")
local Clubhouse = require("games.linden.klint.community.clubhouse")
local black,rust,bone,steel = 0x191616,0xc4562b,0xeadfc8,0xaeb6b8

-- The badge shows an open shark's jaw that has bitten into a spanner.
local function badge(k,r)
    k:rod(0,0,0,0,0,0.03,r,black,36)
    k:loop(0,0,0.03,0.94*r,0.94*r,0.045*r,rust,true,36)
    local rx,ry,count = 0.62*r,0.54*r,18
    k:loop(0,0,0.05,rx,ry,0.075*r,bone,true,28)
    for i=0,count-1 do
        local a,half = i*2*math.pi/count,math.pi/count*0.86
        local length = (0.66-0.1*(i%2))
        k:tri(rx*math.cos(a-half),ry*math.sin(a-half),0.08,rx*math.cos(a+half),ry*math.sin(a+half),0.08,
            rx*length*math.cos(a),ry*length*math.sin(a),0.08,bone)
    end
    local c,s = math.cos(0.42),math.sin(0.42)
    k:rod(-0.6*r*c,-0.6*r*s,0.1,0.6*r*c,0.6*r*s,0.1,0.07*r,steel,8)
    for side=-1,1,2 do
        local x,y = side*0.7*r*c,side*0.7*r*s
        for i=-2,2 do
            local a,b = 0.42+(side<0 and math.pi or 0)+math.pi+(i-0.5)*0.85,0.42+(side<0 and math.pi or 0)+math.pi+(i+0.5)*0.85
            k:rod(x+0.13*r*math.cos(a),y+0.13*r*math.sin(a),0.1,x+0.13*r*math.cos(b),y+0.13*r*math.sin(b),0.1,0.05*r,steel,6)
        end
    end
end

local Rustjaws = {
    shop=true, curtained=true, name="RUSTJAWS MC", trim=black, ink=rust, glow=0xff7a3a,
    skin=M.exterior(M.brick)+0x6b3f30, floor=M.concrete+0x5f5a55, cloth=0x7a2b22,
    wall=M.brick+0x7d4634, paints={0x1b1a1c,0xa83f1e,0x4a4a4a}, badge=badge,
}

function Rustjaws.fit(b)
    Clubhouse.fit(b)
    b:prop("asphalt_boxsack",-1.9,-15.4)
end

Rustjaws.draw = Clubhouse.draw

return Rustjaws
