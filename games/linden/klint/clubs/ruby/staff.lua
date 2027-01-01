local M = require("games.linden.scenery.materials")
local Doors = require("games.linden.placements.schiebetueren")
local Leaf = require("games.linden.doors.leaf")
local Leaves = require("games.linden.klint.clubs.leaves")
local curtain = require("games.linden.klint.clubs.ruby.cloth")
local Staff = {}
local brass,plum,top = M.lacquer+0xb98a4a,M.planks+0x471920,M.lacquer+0x2a0f18
local width,height = 0.98,1.1
-- Low counters close the last gaps beside the bar and the booth, so the view of the stage stays free. Centre, width and depth.
local gates = {{-4.15,-5.3,0.84,0.42},{2.97,-4.58,0.12,0.84},{6.85,-5.43,0.3,0.12}}

-- A slider at the end of the counter leads behind the bar. A hinged leaf at the end of the lobby leads past the coats to the booth.
function Staff.doors(site)
    local leaf = Leaves.one(site.world,"rubyrooms","personaltuer","PERSONAL",width)
    Doors.place(site,leaf,{x=-5.5,z=-5.31},-1)
    Doors.place(site,leaf,{x=2.3,z=-3.42,yaw=90},0)
    local doors = site.world.slidingDoors
    local box = doors[#doors]
    box.yaw,box.single,box.swing,box.depth,box.leaves = box.object.yaw,true,1,width,{}
    box.travel,box.reachable = nil,nil
    Leaf.add(box,-1,box)
end

function Staff.solids(solid)
    for _,g in ipairs(gates) do solid(g[1],g[2],g[3],g[4],height) end
end

function Staff.draw(k)
    for _,g in ipairs(gates) do
        local x,z,w,d = unpack(g)
        k:box(x,height/2,z,w-0.02,height-0.04,d-0.03,plum)
        k:bevel(x,height-0.02,z,w+0.04,0.04,d+0.08,top,0.02,0.01,true)
        k:box(x,0.3,z,w,0.02,d-0.01,brass)
    end
    if k.detail==0 then curtain(k:at(3.45,0,-4.1,180),0.5,-1) end
end

return Staff
