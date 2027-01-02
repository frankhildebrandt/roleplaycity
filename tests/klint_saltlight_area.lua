-- The ground that guests of Saltlight walk on, with the roof terrace as upper storey. The landing of its stairs belongs
-- to the terrace.
local Site = require("games.linden.klint.saltlight.site")
local Plan = require("games.linden.klint.saltlight.plan")
local o = Site.origin

local function floor(n,x,z)
    local u,v = Site.locate(x,z)
    local roof = Plan.roof(u,v)
    if n==0 then return not (roof and Plan.flight(u,v)) end
    return roof
end

return {x1=o.x-20,x2=o.x+48,z1=o.z-44,z2=o.z+46,start={x=Site.x,z=Site.z},top=1,floor=floor}
