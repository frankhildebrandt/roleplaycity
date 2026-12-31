local M = require("games.linden.scenery.materials")
local Walk = require("games.linden.klint.sidewalk")
local Profile = require("games.linden.klint.lanes.profile")
local Paint = require("games.linden.scenery.traces.paint")
local iron,steel = M.iron+0x2d3033,M.iron+0x7d7a71

-- Follow the pavement slope exactly. Only the exposed stone receives rain and wet reflections.
local function strip(k,x,w,a,b,color)
    local y,h = Walk.slope(Profile.wall-a)+0.005,Walk.slope(Profile.wall-b)+0.005
    local l,r = x-w/2,x+w/2
    k:tri(l,y,a,l,h,b,r,h,b,color)
    k:tri(l,y,a,r,h,b,r,y,a,color)
end

return function(k,p)
    local edge = Profile.wall-Profile.slab
    local color = M.flags+p.brand.color
    strip(k,0,2.1,0,edge,color)
    for s=-1,1,2 do strip(k,s*1.1,0.1,0,edge,M.pavers+0x967253) end
    k:box(0,0.015,-0.69,2.28,0.01,1.31,M.wear+0x29272b)
    k:box(0,0.152,edge+0.097,2.32,0.008,0.18,iron)
    if k.detail>0 then return end
    for i=-12,12 do k:box(i*0.091,0.158,edge+0.097,0.02,0.007,0.169,steel) end
    for i=-4,4 do
        k:box(0,0.021,-0.68+i*0.128,2.17,0.004,0.019,0x423e3d)
    end
    -- Chipped edging and a trail of dark heel marks stop just inside the lobby.
    for i=-3,3 do
        Paint.sheet(k,i*0.29,0.024,-0.069-i%3*0.009,0.09+i%4*0.035,0.014,0x8e8070,i%5-3)
    end
    for i=1,3 do
        local x,z = -0.33+(-1)^i*0.113,-0.42*i
        Paint.spot(k,x,0.025,z,0.058,0.087,0x1d1b20,{0.8,1,0.94,1.13,0.78,1.03,0.93,0.65})
        Paint.sheet(k,x,0.025,z+0.134,0.084,0.073,0x1d1b20,i*4-7)
    end
end
