local M = require("games.linden.scenery.materials")
local Walk = require("games.linden.klint.sidewalk")
local Profile = require("games.linden.klint.lanes.profile")
local Patina = require("games.linden.scenery.traces.models.patina")
local Door = {}
local zinc,black = M.iron+0x8b9095,M.iron+0x1b1b24
-- Crowd barriers wait folded against the shop front until the queue forms. Metres from the threshold.
local barrier = {x=4.6,z=0.34,w=2.1,h=1.06}

function Door.solids(solid)
    solid(barrier.x,barrier.z,barrier.w,0.2,barrier.h+0.1)
end

local function fence(k,x,z)
    local f = k:at(x,Walk.slope(Profile.wall-z),z)
    local lean = -0.07
    local function bar(u,y,v,h,r) f:rod(u,y,lean*y,v,h,lean*h,r,zinc,k.detail==0 and 8 or 4) end
    local half = barrier.w/2-0.06
    bar(-half,0.2,half,0.2,0.019)
    bar(-half,barrier.h,half,barrier.h,0.019)
    for s=-1,1,2 do
        bar(s*half,0.04,s*half,barrier.h,0.019)
        f:box(s*half*0.8,0.02,0,0.05,0.03,0.2,zinc)
    end
    if k.detail>0 then return end
    for i=1,15 do bar(-half+i*2*half/16,0.2,-half+i*2*half/16,barrier.h,0.007) end
end

-- A dome camera and a tray for cigarettes flank the entrance.
local function post(k)
    k:post(1.72,2.42,0.16,0.07,0.05,zinc,nil,12)
    k:oval(1.72,2.41,0.16,0.055,0.055,0.055,12,M.lacquer+0x14151b)
    k:bevel(-1.74,1.02,0.16,0.2,0.3,0.1,black,0.02,0.012)
    k:box(-1.74,1.176,0.16,0.15,0.008,0.06,zinc)
    for i=1,4 do k:rod(-1.8+i*0.026,1.17,0.155,-1.79+i*0.026,1.2,0.165,0.004,0xd8c8a4,5) end
    Patina.wellensticker(k:at(-1.64,1.42,0.112))
    Patina.sternaufkleber(k:at(1.62,1.3,0.112))
    Patina.inventarmarke(k:at(1.72,1.08,0.112))
end

function Door.draw(k)
    for i=0,1 do fence(k,barrier.x+i*0.07,barrier.z-i*0.06) end
    if k.detail==0 then post(k) end
end

return Door
