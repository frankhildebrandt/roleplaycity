local wall = require("games.linden.klint.lanes.profile").wall
local Site = {}
-- Cross streets run through these eastings and northings, 96 m apart.
local easting,northing,block = 408,11784,96

local function beyond(edge,sign,axis)
    return (sign*(axis-edge))%block
end

-- Remember how a house of the street grid stands on its lot: whether the apron starts at its front, and which of its
-- own flanks looks onto a cross street. Infill houses stand on open ground and get neither.
function Site.mark(b)
    if b.cos then return end
    b.kerb = math.abs(beyond(b.z+b.facing*b.d/2,b.facing,northing)-wall)<0.1
    for s=-1,1,2 do
        local gap = beyond(b.x+s*b.w/2,s,easting)
        if gap>wall-0.1 and gap<wall+2 then b.flank = s*b.facing end
    end
end

-- Height of the sloped apron at this distance from the wall, see Walk.slope.
function Site.apron(out)
    return 0.012+0.092*out
end

return Site
