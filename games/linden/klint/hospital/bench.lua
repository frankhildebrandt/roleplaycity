local M = require("games.linden.scenery.materials")
local Boards = require("games.linden.klint.fitout.boards")
local front,top,steel,dark = 0xd3dad3,0x3b4649,0xa3aaa8,0x2b3235
local glass = {0x94bbbd,0xb87a3a,0xd7e2dc,0x6f8f62}

local function microscope(k)
    k:box(0,0.02,0,0.16,0.04,0.24,0xe2e3dc)
    k:box(0,0.17,-0.08,0.06,0.3,0.06,0xe2e3dc)
    k:box(0,0.13,0.02,0.13,0.015,0.13,dark)
    k:rod(0,0.16,0.02,0,0.28,0.02,0.02,steel,8)
    k:box(0,0.32,-0.02,0.08,0.08,0.17,0xe2e3dc)
    for s=-1,1,2 do k:rod(s*0.03,0.35,0.03,s*0.03,0.42,0.1,0.016,dark,8) end
end

local function centrifuge(k)
    k:box(0,0.13,0,0.42,0.26,0.46,0xe2e3dc)
    k:post(0,0.26,-0.02,0.19,0.05,0xaeb8b8,0.15,16)
    k:box(0,0.1,0.235,0.3,0.08,0.01,dark)
    k:box(-0.06,0.1,0.242,0.13,0.045,0.004,0x0192e6c8)
end

-- A shelf down the middle of the island holds the reagents of both sides.
local function island(k,seed)
    k:box(0,0.47,0,4.5,0.8,1.16,front)
    k:box(0,0.06,0,4.4,0.12,1.06,dark)
    k:box(0,0.92,0,4.62,0.05,1.32,top)
    for s=-1,1,2 do
        for i=-2,2 do
            k:box(i*0.89,0.36,s*0.586,0.85,0.52,0.018,front)
            k:box(i*0.89,0.74,s*0.586,0.85,0.2,0.018,0x8fb5b3)
            if k.detail==0 then
                for _,y in ipairs({0.57,0.77}) do k:box(i*0.89,y,s*0.605,0.22,0.018,0.024,steel) end
            end
        end
    end
    for i=-1,1 do k:box(i*1.5,1.2,0,0.04,0.52,0.24,steel) end
    for _,y in ipairs({1.2,1.45}) do k:box(0,y,0,3.1,0.02,0.26,M.pane+0xc9dcd9) end
    for i=-7,7 do
        for j=0,1 do
            local n = (seed+i*3+j*5)%7
            if n>1 then
                local y = j==0 and 1.21 or 1.46
                k:post(i*0.2,y,(n%3-1)*0.06,0.035+n%2*0.012,0.09+n*0.012,glass[n%4+1],0.03,8)
                if k.detail==0 then k:post(i*0.2,y+0.09+n*0.012,(n%3-1)*0.06,0.02,0.02,n%2==0 and 0xc55840 or dark,nil,7) end
            end
        end
    end
end

return function(b,x,z,wall)
    for i=-2,2 do
        b:prop("polizei_kuechenblock",x+i*1.22,z-2.36)
        b:prop(i%2==0 and "krankenhaus_schale" or "krankenhaus_monitor_en",x+i*1.22,z-2.36,0,0.92)
    end
    b:part(island,x,0,z,0,b.floor)
    b:solid(x,0.73,z,4.54,1.46,1.24)
    for i=-1,1 do
        b:prop("krankenhaus_hocker",x+i*1.54,z+1.24)
        b:prop("krankenhaus_klemmbrett_en",x+i*1.54+0.3,z+0.42,9,0.946)
        b:part(i==0 and centrifuge or microscope,x+i*1.54-0.16,0.946,z+0.34)
    end
    wall:part(Boards.chart,3.9,{color=b.color,seed=b.floor+1})
    wall:prop("krankenhaus_uhr",0,2.4)
end
