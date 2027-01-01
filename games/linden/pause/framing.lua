-- Where the body is and how much of it belongs into the picture. "drop" is the way from the head down to the middle of the
-- picture, "span" the height of the picture there, both in metres, "pitch" the tilt of the camera in radians and "low" the
-- one below a lamp or a bunk.
local Framing = {}
local standing = {drop = 0.37, span = 1.46, pitch = 0.05}
local seated = {drop = 0.27, span = 1.38, pitch = 0.16}
local riding = {drop = 0.14, span = 1.05, pitch = 0.15}
local swimming = {drop = 0.17, span = 1.05, pitch = 0.17}
local diving = {drop = 0.15, span = 1.5, pitch = 0}
local lying = {drop = 0, span = 1.75, pitch = 0.95, low = 0.3, along = true}

local function place(motion, bone)
    local pose, scale = motion.pose, motion.scale
    local x, y, z = pose:point(bone, pose:pivot(bone))
    local c, s = math.cos(motion.yaw) * scale, math.sin(motion.yaw) * scale
    return {x = motion.x + x * c + z * s, y = motion.ground + motion.offset + y * scale, z = motion.z + z * c - x * s}
end

local function flat(head, hips)
    local across = math.sqrt((head.x - hips.x)^2 + (head.z - hips.z)^2)
    return across > head.y - hips.y
end

local function choose(state, motion, down)
    if motion.swimming then return motion.depth and motion.depth >= 0.26 and diving or swimming end
    if down then return lying end
    return state.car and riding or state.sitting and seated or standing
end

-- The middle of the picture, the framing and the heading of a camera that looks the figure in the face. From above it
-- looks along the body, so that the head is up.
function Framing.read(state, motion)
    local head, hips = place(motion, "head"), place(motion, "pelvis")
    local framing = choose(state, motion, flat(head, hips))
    local point = {x = head.x, y = head.y - framing.drop, z = head.z}
    if not framing.along then return point, framing, math.pi - motion.yaw end
    point.x, point.z = head.x + (hips.x - head.x) * 0.4, head.z + (hips.z - head.z) * 0.4
    return point, framing, math.atan2(head.x - hips.x, hips.z - head.z)
end

return Framing
