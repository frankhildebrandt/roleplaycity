local curve = require("games.linden.island.paths").curve
local Boardwalk = require("games.linden.klint.beach.boardwalk")
local Site = require("games.linden.klint.saltlight.site")
-- The footpath leads from the car park to the northern edge of the forecourt.
local Trail = {half=1.2}
local p = Site.parking
local x,z = p.x+11.7*p.c+9*p.s,p.z+9*p.c-11.7*p.s
local u,v = Site.point(-12,-16.9)

Trail.points = curve({x,z, 1186,12708, 1193,12718.5, 1197,12726, u,v},false,2)
Trail.length = Boardwalk.climb(Trail.points,{{0,0.12},{8,0.14},{24,0.2},{36,0.44}})
local boards = Boardwalk.new(Trail.half,{Trail.points})

-- Distance from the edge of the boards, negative on them, and the height of the closest board.
function Trail.nearest(x,z)
    return boards:nearest(x,z)
end

return Trail
