local M = require("games.linden.scenery.materials")
local drape = require("games.linden.klint.clubs.velvet")
local silk = M.wear+0xb8843f

-- Tie one heavy velvet panel to the jamb of a doorway. Local X runs across the opening from its centre, and side is
-- the jamb that keeps the cloth. The coarse cut is enough in the half-light.
return function(k,half,side,tint)
    local cut = setmetatable({detail=math.max(1,k.detail)},{__index=k})
    local plan = {x=half-0.13,z=0,outer=half+0.02,leading=half-0.82,grip=0.1,hem=0.17,
        top=2.42,tie=1.2,floor=0.025,cloth=1.35}
    drape.tied(cut,side,plan,tint or 0x701326)
    k:post(side*plan.x,plan.tie-0.025,0,0.118,0.05,silk,nil,k.detail==0 and 14 or 7)
end
