local M = require("games.linden.scenery.materials")

-- The pub bench starts 22 mm above its seat frame origin. Fill the gap without moving the seat anchors.
return function(k,x,z,yaw)
    if k.detail>0 then return end
    local base = k:at(x,0,z,yaw)
    base:bevel(0,0.021,0,1.88,0.022,0.54,M.planks+0x302728,0.009,0.004)
end
