local M = require("games.linden.scenery.materials")
local plum = M.planks+0x35161c

-- A velvet bench of any width on a dark plinth, with channels stitched into its back. It faces local +Z.
return function(k,w,color)
    k:box(0,0.12,-0.02,w-0.04,0.22,0.5,plum)
    k:bevel(0,0.345,0,w,0.23,0.6,color,0.07,0.06,true)
    k:bevel(0,0.72,-0.23,w,0.58,0.14,color,0.05,0.05,true)
    if k.detail>0 then return end
    local n = math.floor(w/0.21)
    for i=0,n-1 do k:bevel((i+0.5)*w/n-w/2,0.72,-0.155,w/n-0.012,0.5,0.05,color,0.024,0.02) end
end
