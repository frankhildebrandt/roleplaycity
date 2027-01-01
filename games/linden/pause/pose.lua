-- A view as an orbit: the point it turns around, the heading, the tilt, the distance to that point and the field of view.
local Pose = {}
local sin, cos, pi = math.sin, math.cos, math.pi

-- Describe a camera by the place on its line of sight that lies next to the point.
function Pose.read(camera, fov, point)
    local eye, at = camera.eye, camera.target
    local x, y, z = at.x - eye.x, at.y - eye.y, at.z - eye.z
    local length = math.sqrt(x * x + y * y + z * z)
    x, y, z = x / length, y / length, z / length
    local distance = math.max(0, (point.x - eye.x) * x + (point.y - eye.y) * y + (point.z - eye.z) * z)
    return {x = eye.x + x * distance, y = eye.y + y * distance, z = eye.z + z * distance,
            yaw = math.atan2(x, -z), pitch = math.asin(-y), distance = distance, fov = fov}
end

-- The place this far ahead of a point, in the direction of the view.
function Pose.ahead(point, yaw, pitch, distance)
    local flat = cos(pitch) * distance
    return {x = point.x + sin(yaw) * flat, y = point.y - sin(pitch) * distance, z = point.z - cos(yaw) * flat}
end

function Pose.eye(pose)
    return Pose.ahead(pose, pose.yaw, pose.pitch, -pose.distance)
end

-- The shortest turn from one heading to the other.
function Pose.turn(from, to)
    return (to - from + pi) % (2 * pi) - pi
end

-- The view between two others, turned by this share of the turn.
function Pose.blend(from, to, turn, share)
    local pose = {}
    for key, value in pairs(from) do pose[key] = value + (to[key] - value) * share end
    pose.yaw = from.yaw + turn * share
    return pose
end

return Pose
