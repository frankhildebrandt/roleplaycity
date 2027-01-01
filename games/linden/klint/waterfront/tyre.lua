local M = require("games.linden.scenery.materials")
local rubber, link = M.wear+0x25282a, M.iron+0x4a403a

-- An old lorry tyre on two chains keeps hulls and piles apart. It hangs flat against the face at Z.
return function(k,x,y,z,top)
    if k.detail > 0 then return k:rod(x,y,z+0.1,x,y,z-0.14,0.46,rubber,k.detail == 1 and 8 or 5) end
    k:loop(x,y,z,0.36,0.36,0.13,rubber,true,12)
    for s = -1,1,2 do k:rod(x+s*0.16,y+0.36,z,x+s*0.34,top,z+0.2,0.02,link,3) end
end
