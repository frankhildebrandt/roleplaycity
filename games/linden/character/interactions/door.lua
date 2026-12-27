local Pose = require("games.linden.character.interactions.pose")
local pulse = Pose.pulse
local Door = {}

-- Keep the thumb above the fingers when the palm reaches the vertical pull.
local grip = {
    {0.644, 0.055, 0.381, 0.479, 0.270, -0.234, 0.137, 0.196, 0.234},
    {0.649, 0.066, 0.273, 0.417, 0.263, -0.098, 0.104, 0.328, 0.149},
}
local tucked = {-0.96, -0.24, -0.28, 0.68, 0.90, 0.29, -0.08, 0.035, 0}

-- Estimate the latch of the closed panel. A sliding door opens away from its grip.
function Door.handle(door)
    if not door.single and not door.travel then return door.x, door.z end
    local offset = door.w / 2 - (door.single and 0.20 or 0.13)
    if door.travel and door.travel > 0 then offset = -offset end
    return door.x + offset * door.cos, door.z - offset * door.sin
end

-- Aim once at the entrance and tuck the elbow when the player is already close.
function Door.bearing(layer, player, sign, body)
    local target = layer and layer.nearDoor and layer:nearDoor(player, 2.5)
    if not target then return 0, 0 end
    local x, z = Door.handle(target)
    local dx, dz = player.x - x, player.z - z
    local reach = body == 1 and 0.635 or 0.60
    local bend = math.min(1, math.max(0, (reach - math.sqrt(dx*dx + dz*dz)) / 0.29))
    local yaw = math.atan2(dx, dz) - player.yaw + (0.31 + 0.065 * bend) * sign
    return math.max(-0.48, math.min(0.48, (yaw + math.pi) % (2 * math.pi) - math.pi)), bend
end

-- Take the swing out of the reaching arm without depending on the selected walking style.
local function steady(pose, side, weight)
    local shoulder, elbow, hand = "upperarm_" .. side, "lowerarm_" .. side, "hand_" .. side
    local _, sy, sz = pose:point(shoulder, pose:pivot(shoulder))
    local _, ey, ez = pose:point(elbow, pose:pivot(elbow))
    local _, wy, wz = pose:point(hand, pose:pivot(hand))
    local upper = math.atan2(sz - ez, sy - ey)
    local lower = math.atan2(ez - wz, ey - wy)
    pose:turn(shoulder, (-0.13 - upper) * weight, 0, 0)
    pose:turn(elbow, (0.36 + upper - lower) * weight, 0, 0)
end

-- The thumb lands first. Follow the moving panel briefly, then release before withdrawing.
function Door.apply(pose, motion, sign, t, aim, bend, speed)
    local side = sign < 0 and "l" or "r"
    local glance = pulse(t, 0, 0.21, 0.42, 0.76)
    local reach = pulse(t, 0.02, 0.30, 0.51, 0.88)
    local extend = pulse(t, 0.06, 0.31, 0.53, 0.85)
    local thumb = pulse(t, 0.23, 0.33, 0.49, 0.59)
    local close = pulse(t, 0.285, 0.38, 0.49, 0.61)
    local press = pulse(t, 0.34, 0.48, 0.50, 0.67) * (1 - 0.31 * bend)
    local turn = (sign * 0.131 + aim) * reach
    if speed > 0 then steady(pose, side, reach * math.min(1, speed)) end
    pose:turn("spine_01", -0.058 * reach - 0.046 * press, 0.35 * turn, sign * 0.012 * reach)
    pose:turn("spine_03", -0.04 * reach, 0.65 * turn, -sign * 0.042 * reach)
    pose:turn("clavicle_" .. side, 0, sign * (0.158 * reach + 0.045 * press), sign * 0.05 * reach)
    Pose.arm(pose, side, sign, grip[motion.body], reach, extend, reach)
    local level = (motion.body == 1 and 0 or 0.15) - 1.65 * (motion.scale - 1) - 1.6 * motion.offset
    pose:turn("upperarm_" .. side, level * reach + 0.24 * press, sign * 0.02 * press, 0)
    pose:turn("lowerarm_" .. side, -0.38 * press, -sign * 0.19 * press, sign * 0.04 * press)
    pose:turn("hand_" .. side, -0.05 * press, sign * 0.03 * press, -sign * 0.06 * press)
    local fold = bend * reach
    if fold > 0 then Pose.arm(pose, side, sign, tucked, fold, fold, fold) end
    Pose.grasp(pose, side, sign, 0.91 * close - 0.23 * reach, 0.69 * thumb - 0.16 * reach)
    local down = (motion.body == 1 and 0.72 or 0.68) + 0.45 * bend + 1.2 * (motion.scale - 1)
    Pose.focus(pose, motion.face, glance, -down, -sign * (0.46 + 0.05 * bend), -sign * 0.035)
end

return Door
