local Leaf = {}
local quarter = math.pi / 2

-- Model, collider and sign all use the same local X axis through the hinge.
function Leaf.pose(leaf, amount, pose)
    local yaw = leaf.yaw + leaf.turn * amount
    local c, s = math.cos(yaw), math.sin(yaw)
    local offset = leaf.arm + leaf.travel * amount
    pose.x, pose.z = leaf.x + c * offset, leaf.z - s * offset
    pose.cos, pose.sin, pose.yaw, pose.w = c, s, yaw, leaf.width
    return pose
end

-- A GLB may be centred on its panel or have its origin on the hinge.
function Leaf.display(leaf, pose)
    local item = leaf.object
    local dx = item.shape.colliders[1].x
    local sign = leaf.side == 1 and -1 or 1
    item.c, item.s = sign * pose.cos * item.scale, sign * pose.sin * item.scale
    item.x, item.z = pose.x - item.c * dx, pose.z + item.s * dx
    item.yaw = pose.yaw + (sign < 0 and math.pi or 0)
    item.cx, item.cz = pose.x, pose.z
end

-- Existing single sliding panels stay indexed by their original threshold.
function Leaf.slider(box, travel)
    box.travel = travel
    box.leaves = {{
        box = box, object = box.object, x = box.x, z = box.z, yaw = box.object.yaw,
        arm = 0, turn = 0, travel = travel, width = box.w,
    }}
end

-- Overlap paired colliders by one millimetre so a centreline ray cannot leak through the seam.
function Leaf.add(door, side, box)
    local half = door.w / 2
    local width = door.single and door.w or half
    local leaf = {
        side = side, x = door.x + side * half * door.cos, z = door.z - side * half * door.sin,
        yaw = door.yaw, arm = -side * width / 2, turn = side * door.swing * quarter,
        width = door.single and width or width + 0.001,
        travel = door.swing == 0 and side * (width + 0.02) or 0,
    }
    if box then
        leaf.object = box.object
        leaf.object.door = true
        door.object = box.object
    else
        box = {d = door.d, y = door.y, h = door.h, volume = true}
        Leaf.pose(leaf, door.quay and 0 or 1, box)
    end
    box.id = door.id
    leaf.box = box
    door.leaves[#door.leaves + 1] = leaf
    return box
end

return Leaf
