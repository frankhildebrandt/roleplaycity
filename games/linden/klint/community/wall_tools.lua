local M = require("games.linden.scenery.materials")
local steel,ash = M.iron+0xa4acb0,M.planks+0xb5854f
local Tools = {}

function Tools.spanner(k,x,y,length)
    local h = length/2
    k:box(x,y,0.02,0.024,length,0.012,steel)
    k:loop(x,y-h,0.02,0.03,0.03,0.011,steel,true,10)
    for s=-1,1,2 do k:box(x+s*0.022,y+h+0.022,0.02,0.018,0.05,0.014,steel) end
end

function Tools.hammer(k,x,y,length)
    k:box(x,y,0.025,0.03,length,0.022,ash)
    k:box(x,y+length/2,0.03,0.17,0.045,0.04,steel)
end

function Tools.driver(k,x,y,length,grip)
    k:rod(x,y-length/2,0.025,x,y+length*0.1,0.025,0.006,steel,5)
    k:rod(x,y+length*0.1,0.025,x,y+length/2,0.025,0.018,grip,8)
end

-- The blade narrows from the grip at the right to the tip.
function Tools.saw(k,x,y,length)
    k:tri(x-length/2,y-0.02,0.02,x+length/4,y-0.07,0.02,x+length/4,y+0.06,0.02,steel)
    k:tri(x-length/2,y-0.02,0.02,x+length/4,y+0.06,0.02,x-length/2,y+0.02,0.02,steel)
    k:loop(x+length/4+0.06,y-0.005,0.025,0.055,0.065,0.014,ash,true,10)
end

return Tools
