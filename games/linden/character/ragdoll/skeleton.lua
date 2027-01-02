local Rotation = require("games.linden.character.ragdoll.rotation")
local Joint = require("games.linden.character.ragdoll.joint")
local Skeleton = {}

-- Contact spheres are offsets from the centre of mass, in metres.
local function probe(b, t, radius, x, y, z)
    local k = b.scale
    local p = {x = (t - 0.5)*b.dx + k*(x or 0), y = (t - 0.5)*b.dy + k*(y or 0),
               z = (t - 0.5)*b.dz + k*(z or 0), radius = radius*k, bone = b}
    b[#b + 1] = p
    local reach = math.sqrt(p.x*p.x + p.y*p.y + p.z*p.z) + p.radius
    b.reach = math.max(b.reach, reach + 0.19)
end

-- Construct a rigid segment and its two joint anchors directly from the scaled bind pose.
local function segment(rig, name, parent, mass, radius, limit, x, y, z)
    local pose, k = rig.pose, rig.scale
    local u, v, w = pose:pivot(name)
    local dx, dy, dz = (x-u)*k, (y-v)*k, (z-w)*k
    local b = {name = name, boxes = {}, reach = 0, parent = parent, scale = k, limit = limit,
               dx = dx, dy = dy, dz = dz, bx = -dx/2, by = -dy/2, bz = -dz/2,
               cx = u*k + dx/2, cy = v*k + dy/2, cz = w*k + dz/2,
               invMass = 1/mass, invInertia = 1/(mass*((dx*dx + dy*dy + dz*dz)/10 + (radius*k)^2*0.55))}
    local frame = parent or rig
    b.qx, b.qy, b.qz, b.qw = Rotation.compose(frame, pose:orientation(name))
    b.ax, b.ay, b.az = u*k - frame.cx, v*k - frame.cy, w*k - frame.cz
    local ax, ay, az = Rotation.vector(frame, b.ax, b.ay, b.az)
    local bx, by, bz = Rotation.vector(b, b.bx, b.by, b.bz)
    b.x, b.y, b.z = frame.x + ax - bx, frame.y + ay - by, frame.z + az - bz
    rig[#rig + 1] = b
    return b
end

-- Give the ankle, heel and toe separate contacts so a boot can roll over an edge.
local function leg(rig, hip, side, sign, shoe)
    local pose = rig.pose
    local thigh = segment(rig, "thigh_" .. side, hip, 8, 0.093,
        Joint.ball(-0.45, 1.65, 0.42, -0.30 + sign*0.09, 0.30 + sign*0.09), pose:pivot("calf_" .. side))
    local x, y, z = pose:pivot("foot_" .. side)
    local shin = segment(rig, "calf_" .. side, thigh, 4, 0.075, Joint.hinge(-1.99, 0.09, 1, 0, 0), x, y, z)
    local u, v, w = pose:pivot("ball_" .. side)
    local foot = segment(rig, "foot_" .. side, shin, 1.7, 0.08, Joint.ball(-0.72, 0.45, 0.28, -0.25, 0.25), u, v, w)
    probe(thigh, 0.28, 0.098)
    probe(thigh, 0.66, 0.084)
    probe(thigh, 0.98, 0.076)
    probe(shin, 0.28, 0.077)
    probe(shin, 0.65, 0.067, 0, 0, 0.013)
    probe(shin, 0.92, 0.071, 0, 0, 0.018)
    if rig.workwear then probe(shin, 1, 0.063, 0, 0, 0.035) end
    thigh.kick, shin.kick, foot.kick = 0.16, 0.31, 0.36
    foot.friction = 0.24
    foot.arch = shoe.sole.pitch
    local s, c = math.sin(foot.arch), math.cos(foot.arch)
    local dy = 0.046 - shoe.ball
    probe(foot, 0, 0.058, 0, 0.065-y, 0.014)
    probe(foot, 0, 0.022, 0, shoe.heelY-y+0.022*c, shoe.heelZ+0.022*s)
    probe(foot, 1, 0.046, 0, dy*c+0.034*s, dy*s-0.034*c)
    return thigh, shin, foot
end

-- Protect the fingers in the current rig's rest pose, including the outstretched thumb.
local function fingertip(pose, hand, name, radius)
    local x, y, z = pose:pivot(name)
    local u, v, w = pose:pivot(hand.name)
    probe(hand, 0, radius, x-u, y-v, z-w)
end

-- Elbows flex in the bind plane, which differs between the two rigs.
local function arm(rig, chest, side, sign)
    local pose = rig.pose
    local upper = segment(rig, "upperarm_" .. side, chest, 3.2, 0.07,
        Joint.ball(-0.74, 1.90, 0.75, -0.95 + sign*0.27, 0.95 + sign*0.27), pose:pivot("lowerarm_" .. side))
    local lower = segment(rig, "lowerarm_" .. side, upper, 2, 0.06, nil, pose:pivot("hand_" .. side))
    lower.limit = Joint.elbow(upper, lower)
    local hand = segment(rig, "hand_" .. side, lower, 1, 0.06,
        Joint.ball(-0.55, 0.65, 0.54, -0.54, 0.54), pose:pivot("middle_01_" .. side))
    probe(upper, 0.2, 0.076)
    probe(upper, 0.59, 0.070)
    probe(upper, 0.97, 0.061)
    probe(lower, 0.35, 0.058)
    probe(lower, 0.82, 0.048)
    probe(hand, 0.35, 0.046)
    probe(hand, 1.15, 0.048)
    fingertip(pose, hand, "ring_03_" .. side, 0.031)
    fingertip(pose, hand, "thumb_03_" .. side, 0.026)
    return upper, lower, hand
end

-- Only non-adjacent parts need self contact. Neighbouring spheres intentionally overlap.
local function separate(rig, a, b, start)
    for i = start or 1, #a do
        local first = a[i]
        for _, second in ipairs(b) do
            rig.pairs[#rig.pairs + 1] = {first, second, 0.94*(first.radius + second.radius)}
        end
    end
end

-- Keep the drawing scale and the initial world transform of the animated actor.
function Skeleton.new(pose, look, motion)
    local yaw = motion.yaw/2
    local rig = {pose = pose, yaw = motion.yaw, scale = motion.scale, pairs = {}, arms = {}, cx = 0, cy = 0, cz = 0,
        x = motion.x, y = motion.ground + motion.offset, z = motion.z,
        qx = 0, qy = math.sin(yaw), qz = 0, qw = math.cos(yaw)}
    rig.workwear = look.trousers == 7
    local girth = ((look.build or 5) - 5)*0.004
    local hip = segment(rig, "pelvis", nil, 12, 0.16, nil, pose:pivot("pelvis"))
    local waist = segment(rig, "spine_01", hip, 8, 0.14, Joint.ball(-0.48, 0.26, 0.26, -0.28, 0.28), pose:pivot("spine_03"))
    local chest = segment(rig, "spine_03", waist, 14, 0.15, Joint.ball(-0.44, 0.26, 0.40, -0.31, 0.31), pose:pivot("neck_01"))
    local x, y, z = pose:pivot("head")
    local head = segment(rig, "neck_01", chest, 5, 0.11, Joint.ball(-0.67, 0.69, 1.0, -0.56, 0.56), x, y+0.047, z+0.026)
    probe(hip, 0.5, 0.126+girth, -0.076, -0.008, 0.022)
    probe(hip, 0.5, 0.126+girth,  0.076, -0.008, 0.022)
    probe(waist, 0.49, 0.133+girth)
    probe(chest, 0.33, 0.148+girth)
    probe(chest, 0.28, 0.137+girth, 0, 0, -0.062)
    probe(chest, 0.70, 0.133+girth, -0.067)
    probe(chest, 0.70, 0.133+girth,  0.067)
    probe(head, 0.9, 0.119, 0, 0, -0.026)
    if look.hair == 6 then probe(head, 1, 0.081, 0, 0, 0.046) end
    local lt, ls, lf = leg(rig, hip, "l", -1, motion.gait.feet[1])
    local rt, rs, rf = leg(rig, hip, "r", 1, motion.gait.feet[2])
    separate(rig, lt, rt)
    separate(rig, ls, rs)
    separate(rig, lf, rf)
    for _, sign in ipairs({-1, 1}) do
        local upper, lower, hand = arm(rig, chest, sign < 0 and "l" or "r", sign)
        for link, b in ipairs({upper, lower, hand}) do
            b.side, b.link, rig.arms[#rig.arms + 1] = sign, link, b
        end
        separate(rig, upper, chest, 3)
        separate(rig, upper, waist)
        for _, part in ipairs({hip, chest, head, sign < 0 and lt or rt}) do
            separate(rig, lower, part)
            separate(rig, hand, part)
        end
    end
    return rig
end

return Skeleton
