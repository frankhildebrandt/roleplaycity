local Lanes = require("games.linden.island.lanes")
local Surface = require("games.linden.island.streets.surface")
local Sections = require("games.linden.island.streets.sections")

-- Only go straight to a street in front of this door. Other doors open onto shared lanes.
return function(door)
    local x, z, dx, dz = door.x, door.z, door.dx, door.dz
    local gap, road, t = Lanes.nearest(x, z)
    if not road or gap > (door.reach or door.rear and 9 or 14) then return end
    local u, v = road.x + road.tx*t - x, road.z + road.tz*t - z
    local cosine = (dx*u + dz*v) / (road.radius + gap)
    if cosine < 0.79 then return end
    local distance = gap/cosine
    local curb = distance - (Sections.width - 0.02)/cosine
    if Surface.lift(x+dx*curb, z+dz*curb) > 0 then return curb end
    -- At a bend it is the nearer of the two outer corners that meets the verge.
    local r = door.rear and 0.66 or 0.77
    for _ = 1, 2 do
        local a, b = x + dx*distance, z + dz*distance
        local left = Lanes.nearest(a-dz*r, b+dx*r)
        local right = Lanes.nearest(a+dz*r, b-dx*r)
        distance = distance + (math.min(left, right) - 0.06)/cosine
    end
    return distance
end
