local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local steel, gasket, trim = M.iron+0x5c676a, 0x202c2e, 0x929e9d

-- The two leaves retract behind solid pockets. Keep glass and rails out of the doorway.
return function(k)
    if k.detail > 1 then return end
    for s = -1,1,2 do
        k:bevel(1.37*s,1.44,0,0.14,2.84,0.425,steel,0.019)
        k:box(1.328*s,1.44,0.214,0.018,2.78,0.027,gasket)
        k:bevel(2.07*s,1.43,0,1.33,2.8,0.277,steel,0.026)
        for side = -1,1,2 do
            local panel = k:at(2.07*s,0,0,side == 1 and 0 or 180)
            panel:box(0,1.75,0.154,1.206,1.93,0.033,gasket)
            panel:box(0,1.75,0.174,1.155,1.88,0.014,M.glass+0x263e46)
            panel:box(0,0.231,0.226,1.268,0.36,0.027,trim)
            if k.detail == 0 then
                for i = -4,4 do Paint.face(panel,i*0.12,1.472,0.189,0.076,0.049,0xb6bfb8) end
                for i = -1,1 do
                    panel:rod(i*0.54,0.144,0.238,i*0.54,0.144,0.25,0.012,steel,6)
                end
            end
        end
    end
    k:bevel(0,2.973,0,5.55,0.245,0.5,steel,0.027)
    k:box(0,2.89,0.252,5.48,0.023,0.014,gasket)
    k:bevel(0,2.991,0.274,0.54,0.151,0.121,gasket,0.043,0.025,true)
    k:rod(0,2.991,0.334,0,2.991,0.351,0.048,trim,12)
    k:rod(0,2.991,0.349,0,2.991,0.36,0.034,M.glass+0x15252b,12)
    Paint.sheet(k,0,0.032,0,2.6,0.285,trim)
    for i = -1,1 do Paint.sheet(k,0,0.034,i*0.081,2.6,0.018,gasket) end
end
