local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local glaze,bronze = M.roof+0x3d6a57,M.iron+0x6d5436

-- A tiled pent roof instead of a tin cornice. Its lower edge sweeps up at both ends.
return function(k,b)
    local z,half,y = b.d/2,b.w/2+0.1,b.h
    local top,low,out = y+1.15,y+0.3,z+1.05
    Paint.face(k,0,y+0.25,z+0.17,b.w,0.9,bronze)
    local function strip(x1,y1,x2,y2)
        k:tri(x1,y1,out,x2,y2,out,x2,top,z-0.1,glaze)
        k:tri(x1,y1,out,x2,top,z-0.1,x1,top,z-0.1,glaze)
        if k.detail<3 then
            k:tri(x1,y1,out,x2,y2-0.1,z,x2,y2,out,bronze)
            k:tri(x1,y1,out,x1,y1-0.1,z,x2,y2-0.1,z,bronze)
        end
    end
    strip(-half,low+0.34,-half+1.1,low)
    strip(-half+1.1,low,half-1.1,low)
    strip(half-1.1,low,half,low+0.34)
    if k.detail>1 then return end
    k:box(0,top,z-0.1,b.w+0.1,0.16,0.2,glaze)
    for i=-3,3 do k:box(i*(b.w-0.6)/6,y+0.1,z+0.42,0.12,0.16,0.62,bronze) end
end
