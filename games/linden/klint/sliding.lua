local Leaf = require("games.linden.doors.leaf")
local Sliding = {}

-- Whoever uses the door stands in front of its opening, on the same floor and no further away than its reach.
local function reachable(door,player)
    local x,z = player.x-door.x,player.z-door.z
    return (player.state.floor or 0)==door.floor and math.abs(x*door.cos-z*door.sin)<door.w/2+0.18
        and math.abs(x*door.sin+z*door.cos)<door.reach
end

-- Complete a door with two closed leaves that slide apart. Its table brings id, x, y, z, w, h, yaw, floor and style, and
-- may bring automatic, the thickness d and other terms of use.
function Sliding.new(door)
    door.cos,door.sin = math.cos(door.yaw),math.sin(door.yaw)
    door.d,door.reach = door.d or 0.14,door.reach or 1.3
    door.swing,door.depth,door.leaves,door.reachable = 0,0,{},door.reachable or reachable
    for side=-1,1,2 do
        local box = Leaf.add(door,side)
        Leaf.pose(door.leaves[#door.leaves],0,box)
    end
    return door
end

-- Index the leaves over their entire travel, including the pockets behind each jamb.
function Sliding.install(objects,door)
    local x,z,r = door.x+objects.size/2,door.z+objects.size/2,door.w+1
    objects.klintDoors[#objects.klintDoors+1] = door
    objects.doors:add(door,x,z,x,z)
    for _,leaf in ipairs(door.leaves) do objects.solids:add(leaf.box,x-r,z-r,x+r,z+r) end
end

return Sliding
