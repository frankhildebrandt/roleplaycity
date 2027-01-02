local curve = require("games.linden.island.paths").curve
local Boardwalk = require("games.linden.klint.beach.boardwalk")
local Site = require("games.linden.klint.tides.site")
local min,max,abs,sqrt = math.min,math.max,math.abs,math.sqrt
local Plan = {half=1.2}

-- Height of the boards by metres from the pavement of Breaker Street, up over the meadow and down to the sand.
local profile = {{0,0.16},{5,0.17},{14,0.3},{20,0.62},{26,1.15},{50,3.25},{58,3.75},{68,4.05},{80,4.05},{88,3.75},
    {112,1.1},{118,0.58},{122,0.4},{128,Site.feast.y}}
local ax,az = Site.point(0,-52)
local bx,bz = Site.point(0,Site.feast.v-Site.feast.r+0.25)
Plan.walk = curve({692.91,12839, 693.15,12840.4, 693,12844, 693,12850, 692.5,12866, 686,12888, 672,12908, 664,12927, ax,az, bx,bz},false,2)
Plan.length = Boardwalk.climb(Plan.walk,profile)
local boardwalk = Boardwalk.new(Plan.half,{Plan.walk})

function Plan.near(x,z)
    return x>590 and x<706 and z>12832 and z<13016
end

-- Distance from the edge of the walk, negative on it, and the height of the closest board.
function Plan.walkway(x,z)
    return boardwalk:nearest(x,z)
end

local function within(u,v,ring,r)
    return u*u+(v-ring.v)^2<=(r or ring.r)^2
end

function Plan.slope(v)
    local r = Site.ramp
    local t = min(1,max(0,(v-r.v1)/(r.v2-0.3-r.v1)))
    return Site.feast.y+(Site.vows.y-Site.feast.y)*t
end

-- The floor of the venue at a place, the stage and the dance floor included.
function Plan.height(x,z)
    if not Plan.near(x,z) then return end
    local u,v = Site.locate(x,z)
    local stage,floor,ramp = Site.stage,Site.floor,Site.ramp
    if within(u,v,Site.vows) then return Site.vows.y+(within(u,v,stage) and stage.h or 0) end
    if within(u,v,Site.feast) then return Site.feast.y+(within(u,v,Site.feast,floor.r) and floor.h or 0) end
    if abs(u)<=ramp.half and v>ramp.v1 and v<ramp.v2 then return Plan.slope(v) end
    local gap,y = Plan.walkway(x,z)
    if gap<=0 then return y end
end

-- Metres to the nearest part of the venue, negative inside.
function Plan.gap(x,z)
    local u,v = Site.locate(x,z)
    local ramp = Site.ramp
    return min(sqrt(u*u+(v-Site.vows.v)^2)-Site.vows.r,sqrt(u*u+(v-Site.feast.v)^2)-Site.feast.r,
        max(abs(u)-ramp.half,ramp.v1-v,v-ramp.v2),(Plan.walkway(x,z)))
end

return Plan
