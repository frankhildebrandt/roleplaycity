local Clearance = require("games.linden.klint.homes.clearance")
local Leaves = require("games.linden.klint.homes.leaves")
local onto = require("games.linden.klint.homes.masonry").onto
local Walls = require("games.linden.klint.homes.walls")
-- Slim metal profiles around doors of glass, as deep as the wall. An open leaf slides through the hollow posts.
local Glassframes = {lining=0.05}
local slim,proud,leaf = Glassframes.lining,0.012,0.036
local cover,edge,narrow = 0.014,0.01,0.2

-- A post stands beside the leaf with a pane behind it. Where a narrow bay or a wall across leaves too little glass
-- to look through, the post fills the whole side.
local function sidelights(level,o,post,pane)
    local low,high = Clearance.around(level.plan,o.door)
    local middle,half = (o.from+o.to)/2,o.door.width/2
    if (o.to-o.from)/2-half<0.005 then return end
    for side=-1,1,2 do
        local inner,outer = middle+side*half,side<0 and o.from or o.to
        local seen = side<0 and inner-math.max(low,outer) or math.min(high,outer)-inner
        local back = seen<narrow and outer or inner+side*slim
        post(math.min(inner,back),math.max(inner,back))
        if back~=outer then pane(math.min(back,outer),math.max(back,outer)) end
    end
end

-- Jambs and rails go around the opening and stay within their wall. Below a low ceiling the rails cover the
-- top of the leaf.
function Glassframes.draw(level,e,o,pane)
    if not level.parts then return end
    local paint = Leaves.tint(level.building,o.door)
    local ceiling,middle = level.y+level.clear,(e.near+e.far)/2
    local low,high = math.min(o.high-cover,ceiling-slim),math.max(o.high,math.min(o.high+slim,ceiling))
    local near,far = e.near-proud,e.far+proud
    local first,last = Walls.run(level.plan,o.door)
    local from,to = math.max(o.from-slim,first+edge),math.min(o.to+slim,last-edge)
    local function post(from,to) onto(level,e,from,to,o.low,low,near,far,"part",paint) end
    post(from,o.from)
    post(o.to,to)
    onto(level,e,from,to,low,high,near,middle-leaf,"part",paint)
    onto(level,e,from,to,low,high,middle+leaf,far,"part",paint)
    sidelights(level,o,post,function(from,to) pane(level,e,{from=from,to=to,low=o.low,high=low},paint) end)
end

return Glassframes
