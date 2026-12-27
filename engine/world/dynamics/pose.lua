local Pose = {}
local abs = math.abs

-- Rotate a vector with a unit quaternion in raylib's right-handed coordinate system.
local function rotate(q, x, y, z)
    local a, b, c, d = q.qx, q.qy, q.qz, q.qw
    local u, v, t = 2*(b*z - c*y), 2*(c*x - a*z), 2*(a*y - b*x)
    return x + d*u + b*t - c*v, y + d*v + c*u - a*t, z + d*t + a*v - b*u
end

local function point(mesh, x, y, z)
    local dx, dy, dz = rotate(mesh, x, y, z)
    return mesh.x + dx*mesh.scale, mesh.y + dy*mesh.scale, mesh.z + dz*mesh.scale
end

-- Project all three axes onto the ground frame and vertical. Choose the flatter
-- of the X and Z axes for heading so a side or back can lie flat on the floor.
local function project(box, mesh, x, y, z, w, h, d, yaw)
    local c, s = math.cos(yaw), math.sin(yaw)
    local ux, uy, uz = rotate(mesh, c, 0, -s)
    local vx, vy, vz = rotate(mesh, 0, 1, 0)
    local wx, wy, wz = rotate(mesh, s, 0, c)
    if abs(uy) <= abs(wy) then c, s = ux, -uz else c, s = wz, wx end
    local length = math.sqrt(c*c + s*s)
    c, s = c/length, s/length
    box.w = abs(c*ux - s*uz)*w + abs(c*vx - s*vz)*h + abs(c*wx - s*wz)*d
    box.d = abs(s*ux + c*uz)*w + abs(s*vx + c*vz)*h + abs(s*wx + c*wz)*d
    box.h = abs(uy)*w + abs(vy)*h + abs(wy)*d
    box.x, box.y, box.z = x, y - box.h/2, z
    box.cos, box.sin, box.floor = c, s, mesh.floor
    box.rx, box.rz = (abs(c)*box.w + abs(s)*box.d)/2, (abs(s)*box.w + abs(c)*box.d)/2
end

-- Express each authored pivot in the original body's frame before applying the new pose.
local function pivot(mesh, body)
    local item, home = mesh.object, body.home
    local dx, dz = item.x - home.x, item.z - home.z
    local x, y, z = rotate(body, home.c*dx - home.s*dz, item.y - home.y, home.s*dx + home.c*dz)
    mesh.x, mesh.y, mesh.z = body.x + x, body.y + y, body.z + z
    local half = (item.yaw - body.item.yaw)/2
    local c, s = math.cos(half), math.sin(half)
    mesh.qx, mesh.qy = body.qx*c - body.qz*s, body.qy*c + body.qw*s
    mesh.qz, mesh.qw = body.qz*c + body.qx*s, body.qw*c - body.qy*s
    local b = item.shape.bounds
    local cx, _, cz = point(mesh, b.x, b.y, b.z)
    mesh.cx, mesh.cz, mesh.floor = cx, cz, body.floor
end

local function seat(mesh)
    local source, target = mesh.shape.seats[1], mesh.seat
    target.x, target.y, target.z = point(mesh, source.x or 0, 0, source.z or 0)
    local yaw = math.rad(source.yaw or 180)
    local x, _, z = rotate(mesh, math.sin(yaw), 0, math.cos(yaw))
    target.yaw = (math.atan2(x, z) + math.pi) % (2 * math.pi) - math.pi
end

function Pose.update(mesh, body)
    pivot(mesh, body)
    if mesh.object == body.item then
        project(body.box, mesh, body.x, body.y, body.z, body.w, body.h, body.d, 0)
        if mesh.seat then seat(mesh) end
    else
        for i, b in ipairs(mesh.shape.colliders) do
            local x, y, z = point(mesh, b.x, b.y, b.z)
            project(mesh.boxes[i], mesh, x, y, z, b.w*mesh.scale, b.h*mesh.scale, b.d*mesh.scale, b.yaw or 0)
        end
    end
end

return Pose
