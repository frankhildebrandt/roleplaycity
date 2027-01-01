local Leaves = require("games.linden.klint.homes.leaves")
local M = require("games.linden.scenery.materials")
local things = require("games.linden.klint.homes.understair.things")
local oak,walnut = M.lacquer+0x9a7350,M.lacquer+0x60412c
local brass,shadow = M.lacquer+0xb8965c,0x2a2521
local stile,plinth,shelf,deep,joint = 0.03,0.08,0.02,0.36,0.004
local head,bench = 2.1,0.44

local function span(box,from,to,low,high,into,thick,color)
    box((from+to)/2,(low+high)/2,into+thick/2,to-from,high-low,thick,color)
end

-- One framed front with a shadow gap around it.
local function front(box,c,color)
    span(box,c.from+joint,c.to-joint,c.low+joint,c.high-joint,0.012,0.02,color)
    span(box,c.from+0.06,c.to-0.06,c.low+0.06,c.high-0.06,0.006,0.006,color)
end

local function shade(box,c) span(box,c.from,c.to,c.low,c.high,0.036,0.02,shadow) end

local function split(from,to,count,visit)
    for i=1,count do visit(from+(to-from)*(i-1)/count,from+(to-from)*i/count,i) end
end

local cells = {}

-- Wide openings get several leaves. Two neighbours carry their handles side by side, a single leaf opens from the middle.
function cells.doors(box,c,look)
    local count = math.max(1,math.floor((c.to-c.from)/0.6+0.5))
    shade(box,c)
    split(c.from,c.to,count,function(from,to,i)
        front(box,{from=from,to=to,low=c.low,high=c.high},look.front)
        local y = math.max(c.low+0.14,math.min(c.high-0.14,1.05))
        local far = count>1 and i%2==1 or count==1 and to<=look.middle+joint
        box(far and to-0.03 or from+0.03,y,-0.006,0.014,0.16,0.024,brass)
    end)
end

function cells.drawers(box,c,look)
    shade(box,c)
    split(c.low,c.high,math.max(1,math.floor((c.high-c.low)/0.3+0.5)),function(low,high)
        front(box,{from=c.from,to=c.to,low=low,high=high},look.front)
        box((c.from+c.to)/2,(low+high)/2,-0.006,0.16,0.014,0.024,brass)
    end)
end

-- An open box of wood whose shelves carry a few things, unless nobody lives here yet.
function cells.niche(box,c,look)
    span(box,c.from,c.to,c.low,c.high,deep,0.02,look.wood)
    for _,side in ipairs({{c.from,c.from+shelf},{c.to-shelf,c.to}}) do
        span(box,side[1],side[2],c.low,c.high,0.012,deep-0.012,look.wood)
    end
    local from,to = c.from+shelf,c.to-shelf
    span(box,from,to,c.high-shelf,c.high,0.014,deep-0.014,look.wood)
    split(c.low,c.high-shelf,#c.things,function(low,high,i)
        span(box,from,to,low,low+shelf,0.014,deep-0.014,look.wood)
        if look.lived then things[c.things[i]](box,{from=from,to=to,y=low+shelf,room=high-low-shelf,seed=look.seed+i}) end
    end)
end

-- Cells from the spine to the wall as shares of the width: kind, from, to, low, high and the things on each shelf.
local designs = {
    {{"niche",0,0.5,plinth,head,{"basket","books","blankets","books","books"}},{"drawers",0.5,1,plinth,0.98},{"doors",0.5,1,0.98,head}},
    {{"drawers",0,0.5,plinth,bench},{"drawers",0.5,1,plinth,bench},{"niche",0,1,bench,1.16,{"baskets","books"}},{"doors",0,1,1.16,head}},
    {{"doors",0,0.5,plinth,head},{"niche",0.5,1,plinth,1.2,{"basket","blankets","books"}},{"doors",0.5,1,1.2,head}},
}

-- The base stands on the edge of the floor in front, because some stairwells have none of their own.
-- The seed of the home picks one of the designs, so neighbours differ.
return function(box,b,lane)
    local unit = lane.flight.unit
    local pick = unit.seed%#designs+1
    local paint = Leaves.tint(b,{unit=unit,style="room"})
    local look = {front=({paint,M.lacquer+0x75857a,oak})[pick],wood=pick==3 and walnut or oak,seed=unit.seed,lived=unit.furnished,middle=lane.wide/2}
    local top = math.min(lane.clear,lane.high)-0.06
    local left,wide = stile,lane.wide-2*stile
    for _,from in ipairs({0,lane.wide-stile}) do span(box,from,from+stile,plinth,top,0.01,0.05,look.front) end
    span(box,0,lane.wide,top,lane.high,0.008,0.052,look.front)
    span(box,0,lane.wide,0,plinth,-0.004,0.06,look.front)
    for _,c in ipairs(designs[pick]) do
        cells[c[1]](box,{from=left+c[2]*wide,to=left+c[3]*wide,low=c[4],high=c[5],things=c[6]},look)
    end
    cells.doors(box,{from=left,to=left+wide,low=head,high=top},look)
end
