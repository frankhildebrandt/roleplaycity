local Finish = require("games.linden.klint.homes.finish")
local Leaves = require("games.linden.klint.homes.leaves")
local onto = require("games.linden.klint.homes.masonry").onto
-- The lining takes its place from the wall, so the way through keeps its width. An open leaf turns into the lining
-- and stays clear of the casing. Nothing reaches further than the floor that rooms keep free beside a door.
local Frames = {lining=0.04,reach=0.08}
local reveal,proud = 0.036,0.018
local stop,leaf,rebate = 0.014,0.036,0.066

-- Lifts have a portal of steel. Panes beside a leaf bring their own profiles, and glass that fills the whole storey
-- leaves no room for a casing.
function Frames.around(level,o)
    local door = o.door
    return door~=nil and door.style~="lift" and (door.wide or door.width)-door.width<=0.1
        and o.high+Frames.reach<level.y+level.clear
end

-- Strips along both edges and above an opening. They start this far from it and end that far from it.
local function surround(o,from,to,put)
    put(o.from-to,o.from-from,o.low,o.high+from)
    put(o.to+from,o.to+to,o.low,o.high+from)
    put(o.from-to,o.to+to,o.high+from,o.high+to)
end

-- The leaf closes against a strip on the side it turns away from, which also covers the joint beside a narrower leaf.
-- A sliding one only runs between two rails above it.
local function stops(o,side,sliding,put)
    put(o.from,o.to,o.high-stop,o.high,side)
    if sliding then return put(o.from,o.to,o.high-stop,o.high,-side) end
    local edge = (o.to-o.from-o.door.width)/2+stop
    put(o.from,o.from+edge,o.low,o.high-stop,side)
    put(o.to-edge,o.to,o.low,o.high-stop,side)
end

-- Between two rooms the frame goes through the wall and has a casing on both faces.
local function partition(e,o,box)
    surround(o,0,Frames.lining,function(from,to,low,high) box(from,to,low,high,e.near,e.far) end)
    surround(o,reveal,Frames.reach,function(from,to,low,high)
        box(from,to,low,high,e.near-proud,e.near)
        box(from,to,low,high,e.far,e.far+proud)
    end)
end

-- In an outer wall the frame ends at the leaf. The masonry goes on to the street, where the facade has its portal.
local function indoors(level,e,o,middle,box)
    local inside = e.near<0 and e.near or e.far
    local out = e.near<0 and 1 or -1
    local _,wall = Finish.of(level.building,e.near<0 and e.a or e.b)
    surround(o,0,Frames.lining,function(from,to,low,high)
        box(from,to,low,high,inside,middle)
        box(from,to,low,high,middle,inside+out*(e.far-e.near),wall)
    end)
    surround(o,reveal,Frames.reach,function(from,to,low,high) box(from,to,low,high,inside-out*proud,inside) end)
end

-- Lining, casing and stops, all in the paint of this door.
function Frames.draw(level,e,o)
    if not level.parts then return end
    local door,middle = o.door,(e.near+e.far)/2
    local paint = Leaves.frame(level.building,door)
    local function box(from,to,low,high,one,other,color)
        onto(level,e,from,to,low,high,math.min(one,other),math.max(one,other),"part",color or paint)
    end
    if door.outer then indoors(level,e,o,middle,box) else partition(e,o,box) end
    local deep = door.outer and rebate or (e.far-e.near)/2
    stops(o,door.swing>0 and -1 or 1,door.swing==0,function(from,to,low,high,side)
        box(from,to,low,high,middle+side*leaf,middle+side*deep)
    end)
end

return Frames
