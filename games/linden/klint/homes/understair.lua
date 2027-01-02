local Closet = require("games.linden.klint.homes.understair.closet")
local Cupboard = require("games.linden.klint.homes.understair.cupboard")
local Plan = require("games.linden.klint.homes.plan")
local Stairs = require("games.linden.klint.homes.stairs")
local Walls = require("games.linden.klint.homes.walls")
local Understair = {}
local spine,tread,sunk = 0.045,0.2,0.01

-- The closed lane from the face of the spine to the wall, as high as the lowest edge of the first tread above it.
local function measure(level,f)
    local b,plan = level.building,level.plan
    local space = Plan.at(plan,f.x,f.z-f.side*0.25)
    local line = f.side>0 and space.x1 or space.x2
    local depth = Walls.depth(plan,space,true,line,f.z-0.25,f.z+0.25)
    return {flight=f,space=space,wide=math.abs(line-f.x)-depth-spine,
        high=b.heights[f.upper]-level.y-tread+sunk,clear=level.clear}
end

-- Places in the lane count from the spine to the wall, up from the floor and into the flight.
local function put(level,f,method)
    return function(across,y,into,w,h,d,color)
        level[method](level,f.x-f.side*(spine+across),level.y+y,f.z-f.side*into,w,h,d,color)
    end
end

-- Nobody can walk below the returning lane, so the lowest storey of every inner stair gets storage there.
-- The collider keeps the whole front closed, the niches behind it are only for the eye.
function Understair.build(level)
    local b = level.building
    for _,f in ipairs(level.plan.flights) do
        if not b.exterior[f] and not Stairs.paired(b.arrivals[level.number],f) then
            local lane = measure(level,f)
            put(level,f,"solid")(lane.wide/2,0,0.04,lane.wide,lane.high,0.08)
            if level.parts then (f.unit and Cupboard or Closet)(put(level,f,"part"),b,lane) end
        end
    end
end

return Understair
