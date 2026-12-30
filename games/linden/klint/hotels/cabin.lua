local M = require("games.linden.scenery.materials")
local steel,light = M.lacquer+0x9a9186,0x01fff0ce

return function(b)
    local s,h = b.site,b.h
    local x,wood = s.lift,M.planks+s.wood
    b:opening(x+1.66,0,3.54,1.58,"lift",s.tint,true)
    b:wall(x-1.66,h/2,0,0.2,h,3.54,wood)
    for side=-1,1,2 do
        b:wall(x,h/2,side*1.72,3.46,h,0.2,wood)
        b:box(x,1,side*1.54,2.88,0.055,0.065,steel)
        b:box(x+1.78,1.19,side*0.84,0.08,2.38,0.098,s.trim)
        for i=-1,1 do
            b:box(x+i*0.99,1.5,side*1.608,0.017,2.94,0.018,s.trim)
        end
    end
    b:box(x+1.78,2.398,0,0.08,0.08,1.78,s.trim)
    b:box(x+1.79,1.35,1.18,0.05,0.47,0.19,steel)
    b:box(x+1.82,1.36,1.18,0.018,0.085,0.085,light)
    b:box(x-1.54,1.53,0,0.06,1.6,0.38,0x232934)
    for i=-3,3 do b:box(x-1.5,1.53+i*0.19,0,0.03,0.11,0.11,steel) end
    b:box(x,2.93,0,3.16,0.09,3.25,steel)
    b:box(x,2.875,0,2.54,0.04,2.6,light)
    b:box(x,0.019,0,3.12,0.014,3.21,M.concrete+0x8c8173)
    b:light(x,2.59,0,4,0.9)
end
