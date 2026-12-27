local Pose = require("games.linden.character.interactions.pose")
local pulse = Pose.pulse
local Lift = {}
local pickupAt, setdownAt = 0.64, 0.74

-- Reach to either side of the load with the elbows outside the knees.
local reach = {
    {1.604, -0.098, 0.263, -0.211, 0.179, -0.479, 0.063, 0.075, 0.238},
    {1.456, 0.019, 0.261, -0.087, 0.163, -0.308, -0.002, 0.193, 0.143},
}

-- Keep the existing sole targets as the hips move back and down.
local function squat(motion, amount)
    if amount == 0 then return end
    local down = (motion.body == 1 and 0.45 or 0.425) + 0.42 * (motion.scale - 1)
    if motion.crouch then return motion:crouch(down * amount, 0.18 * amount) end
    local gait, scale = motion.gait, motion.scale
    local drop, back = down * amount * gait.scale, 0.18 * amount * gait.scale
    motion.offset = motion.offset - drop * scale
    motion.x = motion.x + math.sin(motion.yaw) * back * scale
    motion.z = motion.z + math.cos(motion.yaw) * back * scale
    local function plant(leg, phase)
        local target = setmetatable({lead = leg.lead + back}, {__index = leg})
        gait:leg(target, phase, motion.offset / scale, 0)
    end
    plant(gait.left, gait.phase)
    plant(gait.right, (gait.phase + 0.5) % 1)
end

-- Crossfade the base arm pose only while the hands travel between the load and the chest.
function Lift.carry(pickup, t)
    if pickup then return Pose.ease(t, pickupAt + 0.23, 1.42) end
    return 1 - Pose.ease(t, 0.055, setdownAt - 0.01)
end

-- Lower a load more slowly. Pause on contact before the hands change grip and the legs straighten.
function Lift.apply(pose, motion, pickup, t)
    local contact = pickup and pickupAt or setdownAt
    local depth = pulse(t, 0.075, contact, contact + 0.18, 1.40)
    local lean = pulse(t, 0.025, contact - 0.03, contact + 0.22, 1.47)
    local stretch = pulse(t, 0.055, contact - 0.01, contact + 0.23, 1.42)
    local grip = Pose.ease(t, contact, contact + 0.16)
    if not pickup then grip = 1 - grip end
    local curl = (0.63 * grip - 0.20) * stretch
    squat(motion, depth)
    pose:turn("spine_01", -0.595 * lean, 0, 0)
    pose:turn("spine_03", -0.242 * lean, 0, 0)
    for sign = -1, 1, 2 do
        local side = sign < 0 and "l" or "r"
        pose:turn("clavicle_" .. side, 0, sign * 0.155 * stretch, sign * 0.044 * stretch)
        Pose.arm(pose, side, sign, reach[motion.body], stretch, stretch, stretch)
        Pose.grasp(pose, side, sign, curl, curl)
    end
    local gaze = -1.08 + (motion.body == 1 and 0.74 or 0.63) * lean
    Pose.focus(pose, motion.face, pulse(t, 0, 0.34, 0.97, 1.46), gaze, 0, 0)
    local _, eye = pose:point("eye_l", pose:pivot("eye_l"))
    motion.eyeY = motion.eyeY + (eye * motion.scale + motion.offset - motion.eyeY) * lean
end

return Lift
