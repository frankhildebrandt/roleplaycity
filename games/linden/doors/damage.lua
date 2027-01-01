-- The marks of a crowbar beside the lock of a broken door, and the paper seal of the police across its gap. Both move
-- with the leaf. The origin lies on its free edge at the height of the lock, X points towards the hinge.
local Breach = require("games.linden.doors.breach")
local Leaf = require("games.linden.doors.leaf")
local Materials = require("games.linden.scenery.materials")
local Damage = {}
local range, height = 45, 1.04
local hole, bare, steel = 0x15110e, 0xb9a88c, Materials.iron + 0xb4bcbf
local paper, blue, ink = 0xf2f0e6, 0x1f4f8f, 0x2a3036
local meshes = {}

-- Gouges on both faces and a strike plate that hangs by one screw. `t` is the thickness of the leaf.
function meshes.marks(g, t)
    g:box(0.017, 0, 0, 0.030, 0.17, t + 0.006, hole)
    for side = -1, 1, 2 do
        local z = side * (t / 2 + 0.004)
        local function chip(x0, y0, x1, y1, x2, y2)
            if side > 0 then g:triangle(x0, y0, z, x1, y1, z, x2, y2, z, bare)
            else g:triangle(x0, y0, z, x2, y2, z, x1, y1, z, bare) end
        end
        chip(0.020, 0.13, 0.020, 0.03, 0.085, 0.075)
        chip(0.020, 0.05, 0.020, -0.05, 0.110, -0.012)
        chip(0.020, -0.03, 0.020, -0.15, 0.070, -0.115)
        g:box(0.046, -0.165, side * (t / 2 + 0.006), 0.050, 0.007, 0.004, steel)
        g:box(0.058, 0.118, side * (t / 2 + 0.006), 0.064, 0.007, 0.004, steel)
    end
end

function meshes.seal(g, t)
    for side = -1, 1, 2 do
        local z = side * (t / 2 + 0.009)
        g:box(0.005, 0.30, z, 0.24, 0.085, 0.002, paper)
        g:box(0.005, 0.327, z + side * 0.0012, 0.24, 0.030, 0.0012, blue)
        g:box(-0.020, 0.292, z + side * 0.0012, 0.15, 0.007, 0.0012, ink)
        g:box(-0.035, 0.276, z + side * 0.0012, 0.12, 0.007, 0.0012, ink)
    end
end

local cache = {}

local function mesh(name, thickness)
    local key = ("%s %.3f"):format(name, thickness)
    if not cache[key] then
        cache[key] = Geometry.new()
        meshes[name](cache[key], thickness)
        cache[key]:upload()
    end
    return cache[key]
end

local scratch = {}

local function mark(renderer, world, door, leaf)
    local pose = world.poses and world.poses[leaf.box] or Leaf.pose(leaf, 0, scratch)
    local hinge = leaf.arm ~= 0 and -leaf.arm or leaf.travel
    local side, half = hinge > 0 and 1 or -1, leaf.width / 2
    local x, z = pose.x - side * half * pose.cos, pose.z + side * half * pose.sin
    local y, yaw = (leaf.box.y or door.y or 0) + height, pose.yaw + (side < 0 and math.pi or 0)
    local thickness = leaf.box.d or door.d
    if not renderer:visible(x, y, z, 0.6) then return end
    renderer:draw(mesh("marks", thickness), x, y, z, yaw, 0, 0)
    if Breach.sealed(world, door) then renderer:draw(mesh("seal", thickness), x, y, z, yaw, 0, 0) end
end

function Damage.draw(renderer, world, eye)
    if not world.breakable then return end
    for id in pairs(world.open) do
        local door = id > Breach.offset and world.breakable[id]
        if door and door.leaves and (door.x - eye.x)^2 + (door.z - eye.z)^2 < range^2 then mark(renderer, world, door, door.leaves[1]) end
    end
end

return Damage
