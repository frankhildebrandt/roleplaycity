local M = require("games.linden.scenery.materials")
local Live = require("games.linden.scenery.traces.models.live")
local Ceiling = require("games.linden.klint.ceiling_parts")
local Zones = require("games.linden.klint.room_zones")
local Paint = require("games.linden.scenery.traces.paint")
local walnut,coal,cream = M.planks+0x4a3130,0x1d1a22,0xe9dcc4
local bins = {-3.2,-5.15,1.9,0.84,0.95}
-- The islands are the record bins, a monitor wedge and a guitar case.
local SideB = {zones={
    ceiling=3.75, wood=walnut, panel=M.planks+0x7a4d38, iron=coal, ink=0xb8764f, shade=0x4a2a5c,
    tables={{1.75,-3.95},{1.85,-6.05}},
    pendants={{1.75,-3.95,2.05},{1.85,-6.05,2.05},{-3.65,-5.15,2},{-2.75,-5.15,2}},
    screens={{-1.9,-2.3,0.14,2.1,1.2}},
    islands={bins,{3.4,-4.72,0.56,0.36,0.3},{6.78,-3.4,0.2,0.44,1.16}},
}}
local covers = {
    {0xd9743f,0x2a2033}, {0x2c6f73,0xf0c265}, {0xe8dcc0,0xa8323a}, {0x3b2a58,0xe79772},
    {0x8f2f45,0xe8dcc0}, {0xefb85a,0x274b5c}, {0x23262f,0x8c6fc4}, {0x5d8a62,0xf0e2b8},
}

-- Each sleeve combines one of four motifs with the colours of its pressing.
local function cover(k,x,y,i)
    local paper,ink = unpack(covers[(i*5+i%3)%#covers+1])
    k:box(x,y,0.012,0.33,0.33,0.024,paper)
    local kind = i%4
    if kind==0 then k:rod(x,y,0.024,x,y,0.027,0.105,ink,16)
    elseif kind==1 then for n=-2,2 do Paint.face(k,x,y+n*0.05,0.0255,0.26-math.abs(n)*0.05,0.024,ink) end
    elseif kind==2 then k:tri(x-0.12,y-0.11,0.0255,x+0.12,y-0.11,0.0255,x+0.02,y+0.12,0.0255,ink)
    else for n=0,1 do Paint.face(k,x-0.05+n*0.1,y-0.03+n*0.06,0.0255+n*0.001,0.13,0.13,n==0 and ink or cream,45) end end
    Paint.face(k,x-0.07,y+0.145,0.026,0.15,0.014,ink)
end

-- Three picture rails hold the records of the bands that have played here. One sleeve is on the turntable.
local function gallery(k)
    for row=0,2 do
        local y = row*0.46
        k:box(0,y-0.185,0.03,4.2,0.03,0.06,walnut)
        for i=0,9 do
            if row*10+i~=14 then cover(k,(i-4.5)*0.41,y,row*10+i) end
        end
    end
end

-- The low stage in the right corner has a carpet, a monitor and the cables of the last set.
local function stage(k)
    Paint.sheet(k,4.72,0.016,-5.55,3.5,2.5,M.wear+0x4a2a3f)
    for s=-1,1,2 do
        Paint.sheet(k,4.72+s*1.66,0.018,-5.55,0.05,2.4,0xb8764f)
        Paint.sheet(k,4.72,0.018,-5.55+s*1.16,3.37,0.05,0xb8764f)
    end
    local wedge = k:at(3.4,0.016,-4.72,178)
    for s=-1,1,2 do wedge:tri(s*0.27,0,s*0.17,s*0.27,0,-s*0.17,s*0.27,0.29,-0.17,coal) end
    wedge:box(0,0.14,-0.16,0.54,0.28,0.02,coal)
    wedge:tri(-0.27,0,0.17,0.27,0,0.17,0.27,0.29,-0.17,M.iron+0x35323c)
    wedge:tri(-0.27,0,0.17,0.27,0.29,-0.17,-0.27,0.29,-0.17,M.iron+0x35323c)
    k:cord(0.009,coal,{3.28,0.024,-6.3, 3.05,0.024,-5.7, 3.42,0.024,-5.2, 3.3,0.024,-4.9})
    k:cord(0.009,coal,{5.31,0.024,-6.3, 4.9,0.024,-5.9, 5.3,0.024,-5.5, 6.1,0.024,-6, 6.4,0.024,-6.5})
    Live.setliste(k:at(3.72,0.018,-5.66,14))
    Live.klinkenkabel(k:at(4.4,0.018,-6.45,-30))
    Live.gitarrenkoffer(k:at(6.72,0.02,-3.4,-90))
end

-- Visitors flip through the records from both sides of the bins.
local function browser(k,length,depth,height)
    k:box(0,0.06,0,length-0.16,0.12,depth-0.16,coal)
    k:box(0,height/2,0,length,height-0.34,depth,M.planks+0x94623f)
    for s=-1,1,2 do
        k:box(0,height-0.02,s*(depth/2-0.015),length,0.26,0.03,walnut)
        k:box(s*(length/2-0.015),height-0.02,0,0.03,0.26,depth,walnut)
    end
    k:box(0,height-0.02,0,length,0.3,0.03,walnut)
    for i=-1,1 do k:box(i*length/4,height-0.03,0,0.02,0.24,depth-0.04,walnut) end
    for s=-1,1,2 do
        for bin=0,3 do
            local x = (bin-1.5)*length/4
            for i=0,8 do
                local paper,ink = unpack(covers[(i*3+bin*5+s)%#covers+1])
                local front = k:at(x+(i%3-1)*0.008,height-0.16+i%2*0.012,s*(0.06+i*0.034),s>0 and 0 or 180)
                front:box(0,0.155,0,0.31,0.31,0.012,paper)
                if i==8 then Paint.face(front,0,0.2,0.0065,0.18,0.14,ink,bin*20) end
            end
        end
    end
end

-- Light plywood between two long lamps brightens the side of the booth and the record bins.
local function backdrop(k)
    for i=-3,3 do k:box(i*1.02,0,0.005,1.01,1.64,0.01,i%2==0 and 0xe3b98a or 0xd9ab7a) end
    for s=-1,1,2 do k:box(0,s*0.84,0.02,7.14,0.045,0.05,0x01ffc08c) end
end

-- A record of light above the booth answers the wall behind the stage.
local function halo(k)
    k:rod(0,0,0,0,0,0.03,0.52,coal,28)
    k:loop(0,0,0.045,0.47,0.47,0.02,0x01ffb27a,true,28)
    k:loop(0,0,0.04,0.3,0.3,0.009,0x01b969c7,true,24)
    k:rod(0,0,0.03,0,0,0.036,0.16,0x01f48c5e,18)
    k:rod(0,0,0.036,0,0,0.04,0.02,coal,8)
end

-- Light strips below the lips of the record bins.
local function underlight(k,length,depth,height)
    for s=-1,1,2 do k:box(0,height-0.17,s*(depth/2+0.008),length-0.08,0.022,0.016,0x01ffb27a) end
end

function SideB.draw(k)
    Zones.draw(k,SideB.zones)
    browser(k:at(bins[1],0,bins[2]),bins[3],bins[4],bins[5])
    underlight(k:at(bins[1],0,bins[2]),bins[3],bins[4],bins[5])
    backdrop(k:at(-6.995,1.96,-4.35,90))
    halo(k:at(-6.985,2.15,-2.2,90))
    Paint.sheet(k,bins[1],0.014,bins[2],3.1,2,M.wear+0x3a2545)
    Ceiling.track(k:at(4.72,3.3,-3.95,180),3.2,4,0.45)
    Live.plattenkiste(k:at(5.15,1.09,-7.94))
    Live.verstaerker(k:at(6.58,0.01,-8.19))
    for i=-4,4 do
        k:box(3.88+i*0.56,2,-11.963,0.39,1+(i*i+2)%6*0.24,0.058,i%2==0 and 0x18f48c5e or 0x18b969c7)
    end
    gallery(k:at(-6.985,1.5,-5.6,90))
    stage(k)
end

return SideB
