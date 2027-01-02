local Finish = require("games.linden.klint.homes.finish")
local Leaves = require("games.linden.klint.homes.leaves")
local width,height,dado,shadow = 0.8,2.03,1.18,0x2a2521

-- A box between two places across the lane and two heights.
local function span(box,from,to,low,high,into,thick,color)
    box((from+to)/2,(low+high)/2,into+thick/2,to-from,high-low,thick,color)
end

-- The wall of the hall runs on below the stair with its skirting and dado.
local function wall(box,from,to,low,high,looks)
    span(box,from,to,low,high,0.03,0.05,looks.wall)
    if low>0 then return end
    span(box,from,to,0,0.09,0.016,0.014,looks.trim)
    if not looks.dado then return end
    span(box,from,to,0.09,dado,0.025,0.005,looks.dado)
    span(box,from,to,dado,dado+0.03,0.021,0.009,looks.trim)
end

-- A plain broom closet with a service door for the stairs that several flats share.
return function(box,b,lane)
    local looks,_ = {}
    _,looks.wall,looks.trim,looks.dado = Finish.of(b,lane.space)
    local left,right = (lane.wide-width)/2,(lane.wide+width)/2
    wall(box,0,left,0,lane.high,looks)
    wall(box,right,lane.wide,0,lane.high,looks)
    wall(box,left,right,height,lane.high,looks)
    span(box,left,right,0,height+0.01,0.088,0.02,shadow)
    local leaf = {}
    function leaf:box(x,y,z,w,h,d,color)
        if z>=0 then box(lane.wide/2-x,y,0.06-z,w,h,d,color) end
    end
    Leaves.draw(leaf,"service",width-0.01,height-0.005,Leaves.tint(b,{style="service"}),1)
end
