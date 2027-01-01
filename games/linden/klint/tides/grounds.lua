local Plan = require("games.linden.klint.tides.plan")
local Site = require("games.linden.klint.tides.site")
local min,max,abs,sqrt = math.min,math.max,math.abs,math.sqrt
local Grounds = {near=Plan.near}

local function smooth(t)
    t = min(1,max(0,t))
    return t*t*(3-2*t)
end

-- Dig the sand out below the ramp, so its boards clear the slope.
local function dug(u,v,y)
    local ramp = Site.ramp
    local gap = max(abs(u)-ramp.half,ramp.v1-v,v-ramp.v2)
    return y+min(0,Plan.slope(v)-0.35-y)*smooth((4.5-gap)/2.5)
end

-- Bed the walk into the meadow, with a wider bank where it cuts through the crest, and level the sand around the feast.
-- The surf below the vows stays as it is.
function Grounds.bed(x,z,y,cover)
    local gap,top = Plan.walkway(x,z)
    local bank = 4.2+1.5*max(0,top-0.4)
    y = y+(top-0.15-y)*smooth((bank+0.8-gap)/bank)
    local u,v = Site.locate(x,z)
    local feast = Site.feast
    gap = sqrt(u*u+(v-feast.v)^2)-feast.r
    local level = min(feast.y-0.15,max(feast.y-0.34,y))
    return dug(u,v,y+(level-y)*smooth((6-gap)/4.5)),gap<8 and "sand" or cover
end

-- Rocks, trees and grass stay off the boards and out of the view from the rows to the sea.
function Grounds.taken(x,z,radius)
    return Plan.near(x,z) and Plan.gap(x,z)<radius+0.3
end

return Grounds
