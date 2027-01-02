-- Skylights. Their panes keep their shape on every level, some show the light of the rooms below at night.
local M = require("games.linden.scenery.materials")
local Glass = {}
local iron,curb,acrylic = M.iron+0x343b3c,M.iron+0x70787a,M.plaster+0xdde3e4
local tints = {M.glass+0x4a626b,M.glass+0x52666a,M.lit+0x5b6f72}

local function bars(s,half,low,high,length)
    for i=0,math.floor(length/0.9) do
        local z = -length/2+i*0.9
        for side=-1,1,2 do
            local a,b = z-side*0.025,z+side*0.025
            s:quad({side*half,low+0.02,b},{side*half,low+0.02,a},{0,high+0.02,a},{0,high+0.02,b},iron)
        end
    end
end

-- A pitched lantern over a studio or a stair.
local function lantern(length)
    return {w=2.7,d=length+0.3,draw=function(s,_,roll)
        local half,low,high,z = 1.2,0.5,1.35,length/2
        local pane = tints[1+math.floor(roll()*3)]
        s:box(0,low/2,0,2*half+0.2,low,length+0.2,curb)
        for side=-1,1,2 do
            s:quad({side*half,low,side*z},{side*half,low,-side*z},{0,high,-side*z},{0,high,side*z},pane)
            s:tri(-side*half,low,side*z,side*half,low,side*z,0,high,side*z,pane)
        end
        if s.detail>1 then return end
        s:box(0,high+0.03,0,0.16,0.08,length+0.1,curb)
        if s.detail==0 then bars(s,half,low,high,length) end
    end}
end
Glass.lantern,Glass.gallery = lantern(3.4),lantern(7.2)

-- A row of acrylic domes, from afar plain white blocks.
Glass.domes = {w=1.5,d=6.6,draw=function(s)
    for i=-1,1 do
        local z = i*2.2
        if s.detail>1 then
            s:box(0,0.25,z,1.3,0.5,1.3,acrylic)
        else
            s:box(0,0.16,z,1.4,0.32,1.4,curb)
            for side=-1,1,2 do
                s:quad({side*0.6,0.32,z+side*0.6},{side*0.6,0.32,z-side*0.6},{side*0.3,0.55,z-side*0.3},{side*0.3,0.55,z+side*0.3},acrylic)
                s:quad({-side*0.6,0.32,z+side*0.6},{side*0.6,0.32,z+side*0.6},{side*0.3,0.55,z+side*0.3},{-side*0.3,0.55,z+side*0.3},acrylic)
            end
            s:flat(0,0.55,z,0.6,0.6,acrylic)
        end
    end
end}

-- A slim flush strip of glass for a tidy roof.
local function strip(length)
    return {w=1.1,d=length,draw=function(s)
        s:box(0,0.12,0,1.05,0.24,length,iron)
        s:flat(0,0.25,0,0.85,length-0.2,M.glass+0x5b7480)
    end}
end
Glass.strip,Glass.slit = strip(5),strip(2.6)

return Glass
