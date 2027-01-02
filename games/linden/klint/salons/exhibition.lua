local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Flash = require("games.linden.klint.salons.flash")
local iron,oak,brass,copper = M.iron+0x2c3134,M.planks+0x6d4a33,0xc79a52,0xb96a3c
local Exhibition = {}

-- A free wall shows framed prints on both sides. Local X runs along it.
function Exhibition.wall(k,length,height,thick)
    for s=-1,1,2 do
        k:box(s*(length/2-0.35),0.03,0,0.1,0.06,0.62,iron)
        k:box(s*(length/2-0.03),height/2-0.02,0,0.06,height-0.04,thick,iron)
    end
    k:box(0,height/2+0.07,0,length-0.1,height-0.14,thick-0.03,M.plaster+0x31473f)
    k:box(0,height-0.02,0,length,0.04,thick+0.02,oak)
    if k.detail>0 then return end
    for s=-1,1,2 do
        local face = k:at(0,1.3,s*(thick/2-0.01),s>0 and 0 or 180)
        for i=-1,1 do
            local wide = i==0
            Flash.sheet(face,i*0.95,0,wide and 0.78 or 0.62,wide and 1.04 or 0.84,i*2+s+12,wide and brass or oak)
            Paint.face(face,i*0.95+0.2,-0.66,0.008,0.14,0.06,0xefe4cd)
        end
    end
end

-- Early tattoo machines: a frame, two coils and a long tube.
local function machine(k,tone)
    k:box(0,0.02,0,0.11,0.014,0.02,tone)
    k:box(0.05,0.05,0,0.014,0.07,0.02,tone)
    for s=-1,1,2 do k:post(s*0.022,0.027,0,0.014,0.042,s>0 and 0x7a2b2b or 0x24262a,nil,10) end
    k:box(-0.012,0.077,0,0.11,0.006,0.016,M.iron+0xaab2b5)
    k:rod(-0.055,0.07,0,-0.17,0.012,0,0.009,M.iron+0xaab2b5,8)
end

-- Copper plates, needles and the first machines lie on cloth under glass.
function Exhibition.case(k,length,depth,height)
    for s=-1,1,2 do for t=-1,1,2 do k:box(s*(length/2-0.05),0.37,t*(depth/2-0.05),0.06,0.74,0.06,iron) end end
    k:box(0,0.18,0,length-0.12,0.03,depth-0.12,oak)
    k:box(0,0.72,0,length,0.08,depth,oak)
    local glass,top = height-0.76,k:at(0,0.762,0)
    for s=-1,1,2 do
        top:box(0,glass/2,s*(depth/2-0.01),length,glass,0.012,M.pane+0xeef6f5)
        top:box(s*(length/2-0.01),glass/2,0,0.012,glass,depth,M.pane+0xeef6f5)
        top:box(0,glass,s*(depth/2-0.01),length,0.02,0.022,brass)
        top:box(s*(length/2-0.01),glass,0,0.022,0.02,depth,brass)
    end
    top:box(0,glass,0,length-0.03,0.01,depth-0.03,M.pane+0xeef6f5)
    if k.detail>0 then return end
    Paint.sheet(top,0,0.002,0,length-0.05,depth-0.05,M.wear+0x46232c)
    for i=0,3 do machine(top:at(-0.62+i*0.27,0.003,0.16,i%2*16-8),({brass,0x8f979a,0x3a3f44,brass})[i+1]) end
    for i=0,2 do
        local plate = top:at(-0.58+i*0.36,0.006,-0.14,i*5-5)
        plate:box(0,0,0,0.28,0.008,0.22,copper)
        plate:loop(0,0.006,0,0.07,0.06,0.003,0x5b3221,false,12)
        plate:rod(-0.09,0.006,0.07,0.09,0.006,-0.06,0.003,0x5b3221,3)
    end
    for i=0,2 do
        local sheet = top:at(0.58,0.003+i*0.003,0.02+i*0.02,i*9-4)
        sheet:box(0,0,0,0.34,0.002,0.44,0xefe4cd)
        if i==2 then sheet:loop(0,0.003,0,0.1,0.13,0.005,0x7a2b2b,false,14) end
    end
    for i=0,5 do Paint.sheet(top,-0.62+i%4*0.27,0.004,i<4 and 0.28 or -0.3,0.08,0.04,0xefe4cd) end
    local shelf = k:at(0,0.195,0)
    for i=0,4 do shelf:box(-0.6+i*0.3,0.07+i%2*0.03,0,0.24,0.14+i%2*0.06,0.5,({0x6e4038,0x4b5d57,0xa57f56,0x35506a,0x8a6a48})[i+1],i*3-5) end
end

return Exhibition
