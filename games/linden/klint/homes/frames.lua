local Leaves = require("games.linden.klint.homes.leaves")
local onto = require("games.linden.klint.homes.masonry").onto
-- The lining takes its place from the wall, so the way through keeps its width. An open leaf turns into the lining
-- and stays clear of the casing. Nothing reaches further than the floor that rooms keep free beside a door.
local Frames = {lining=0.04,reach=0.08}
local reveal,proud = 0.036,0.018
local stop,leaf = 0.014,0.036

-- Every leaf between two rooms hangs in a frame. Lifts have a portal of steel, front doors belong to the facade.
function Frames.around(door)
    return door~=nil and not door.outer and door.style~="lift"
end

-- Strips along both edges and above an opening. They start this far from it and end that far from it.
local function surround(o,from,to,put)
    put(o.from-to,o.from-from,o.low,o.high+from)
    put(o.to+from,o.to+to,o.low,o.high+from)
    put(o.from-to,o.to+to,o.high+from,o.high+to)
end

-- The leaf closes against a strip on the side it turns away from. A sliding one only runs between two rails above it.
local function stops(o,side,sliding,put)
    put(o.from,o.to,o.high-stop,o.high,side)
    if sliding then return put(o.from,o.to,o.high-stop,o.high,-side) end
    put(o.from,o.from+stop,o.low,o.high-stop,side)
    put(o.to-stop,o.to,o.low,o.high-stop,side)
end

-- Lining, casing on both faces of the wall and stops, all in the paint of this door.
function Frames.draw(level,e,o)
    if not level.parts then return end
    local door = o.door
    local color = Leaves.frame(level.building,door)
    local function box(from,to,low,high,near,far) onto(level,e,from,to,low,high,near,far,"part",color) end
    surround(o,0,Frames.lining,function(from,to,low,high) box(from,to,low,high,e.near,e.far) end)
    surround(o,reveal,Frames.reach,function(from,to,low,high)
        box(from,to,low,high,e.near-proud,e.near)
        box(from,to,low,high,e.far,e.far+proud)
    end)
    stops(o,door.swing>0 and -1 or 1,door.swing==0,function(from,to,low,high,side)
        local near,far = side*leaf,side<0 and e.near or e.far
        box(from,to,low,high,math.min(near,far),math.max(near,far))
    end)
end

return Frames
