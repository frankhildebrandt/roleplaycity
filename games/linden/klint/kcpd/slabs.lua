local Site = require("games.linden.klint.kcpd.site")
local Ramp = require("games.linden.klint.kcpd.ramp")
local x,z,width = Site.x,Site.z,Site.flightWidth
local stairs = {x-width,z+Site.start,x+width,z+Site.back}
local ramp = {x+Ramp.left,z,x+Ramp.right,z+Ramp.run}

-- The garage ceiling and the street around it only open at the stairs and the ramp.
-- Its lamps reach 24.3 m. A stair lamp hangs right above the ceiling, so it never hides light from above.
local slabs = {{-0.3,-math.huge,x-42,z-24,x+72,z+89,{stairs[1],stairs[2],stairs[3],stairs[4],unpack(ramp)}}}

-- The floor finish of each upper storey, as drawn by Shell.draw.
for _,s in ipairs({{1,18,25,0},{2,18,25,0},{5,14,21,0},{6,14,21,0},{3,14,21,Site.setback}}) do
    local top,w,d = Site.heights[s[1]],s[2],s[3]
    slabs[#slabs+1] = {top-0.07,top,x-w,z+25-d,x+w,z+25+d-s[4],stairs}
end

return slabs
