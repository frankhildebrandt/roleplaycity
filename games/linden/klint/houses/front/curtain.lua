local M = require("games.linden.scenery.materials")
local spray = require("games.linden.klint.houses.front.spray")
local slats = require("games.linden.klint.slats")
local iron = M.iron+0x2c3031

-- A roller shutter with the box it winds into, closed down to this height above the ground.
return function(k,u,x,z,low,high,w,n)
    local seed,color = u.seed+n*31,u.curtain
    local bottom,top = low,high-0.3
    if k.detail>1 then return k:panel(x,(bottom+high)/2,z+0.09,w,high-bottom,color) end
    k:box(x,high-0.15,z+0.1,w,0.3,0.34,color)
    if k.detail==0 then slats(k,x,z+0.02,bottom,top,w,color)
    else k:panel(x,(bottom+top)/2,z+0.03,w,top-bottom,color) end
    k:panel(x,bottom+0.04,z+0.045,w,0.08,iron)
    for s=-1,1,2 do k:panel(x+s*(w/2-0.03),top/2+low/2,z+0.045,0.06,top-bottom,iron) end
    spray(k,x,z+0.046,bottom,top,w,color,seed)
end
