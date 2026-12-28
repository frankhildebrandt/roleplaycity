local Pose = require("games.linden.character.interactions.pose")
local Rotation = require("games.linden.character.animation.rotation")
local Door = {}
local pulse = Pose.pulse
local current = Rotation.new()

local function angle(pitch, yaw, roll)
    return Rotation.euler({}, pitch, yaw, roll)
end

-- Keep the thumb above the fingers when the palm reaches the vertical pull.
local grip = {
    {angle(0.564, -0.070, -0.244), angle(0.041, 0.211, -0.385), angle(0.149, -0.050, 0.084)},
    {angle(0.541, -0.064, -0.325), angle(0.078, 0.133, -0.288), angle(0.184, 0.023, 0.071)},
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
function Door.begin(layer, player, sign, body)
    local arm = {side = sign < 0 and "l" or "r", sign = sign, aim = 0, bend = 0}
    local target = layer and layer.nearDoor and layer:nearDoor(player, 2.5)
    if not target then return arm end
    local x, z = Door.handle(target)
    local dx, dz = player.x - x, player.z - z
    local reach = body == 1 and 0.635 or 0.60
    arm.bend = math.min(1, math.max(0, (reach - math.sqrt(dx*dx + dz*dz)) / 0.29))
    local yaw = math.atan2(dx, dz) - player.yaw + (0.31 + 0.065 * arm.bend) * sign
    arm.aim = math.max(-0.48, math.min(0.48, (yaw + math.pi) % (2 * math.pi) - math.pi))
    return arm
end

-- Ease out of the initial swing so the next stride cannot throw the hand forward a second time.
local function aimJoint(pose, arm, name, target, weight)
    if weight == 0 then return end
    local sign = arm.sign
    local x, y, z, w = pose:orientation(name)
    current[1], current[2], current[3], current[4] = w, x, sign * y, sign * z
    if arm.settle > 0 and weight < 1 then
        if arm[name] then Rotation.mix(current, arm[name], arm.settle)
        else arm[name] = {w, x, sign * y, sign * z} end
    end
    local pitch, yaw, roll = Rotation.angles(Rotation.mix(current, target, weight))
    pose:rotate(name, pitch, sign * yaw, sign * roll)
end

-- Counter the tilt and twist of the torso, leaving the other arm free to swing.
local function steady(pose, arm, keys, reach, extend)
    local side = arm.side
    local joint = "clavicle_" .. side
    local x, y, z = pose:point(joint, 0, 0, -1)
    local ax, ay, az = pose:point(joint, 0, 0, 0)
    local yaw = math.atan2(ax - x, az - z)
    local pitch = math.asin(math.max(-1, math.min(1, y - ay)))
    pose:turn(joint, -pitch * reach, -yaw * reach, 0)
    aimJoint(pose, arm, "upperarm_" .. side, keys[1], reach)
    aimJoint(pose, arm, "lowerarm_" .. side, keys[2], extend)
    aimJoint(pose, arm, "hand_" .. side, keys[3], reach)
end

-- Reach farther down from raised shoes. Follow the moving panel briefly, then release before withdrawing.
function Door.apply(pose, motion, t, arm)
    local side, sign, bend = arm.side, arm.sign, arm.bend
    local glance = pulse(t, 0, 0.21, 0.42, 0.76)
    local reach = pulse(t, 0.02, 0.30, 0.51, 0.88)
    local extend = pulse(t, 0.06, 0.31, 0.53, 0.85)
    local thumb = pulse(t, 0.23, 0.33, 0.49, 0.59)
    local close = pulse(t, 0.285, 0.38, 0.49, 0.61)
    local press = pulse(t, 0.34, 0.48, 0.50, 0.67) * (1 - 0.31 * bend)
    local turn = (sign * 0.131 + arm.aim) * reach
    arm.settle = t < 0.32 and Pose.ease(t, 0, 0.13) or 0
    steady(pose, arm, grip[motion.body], reach, extend)
    pose:turn("spine_01", -0.058 * reach - 0.046 * press, 0.35 * turn, sign * 0.012 * reach)
    pose:turn("spine_03", -0.04 * reach, 0.65 * turn, -sign * 0.042 * reach)
    pose:turn("clavicle_" .. side, 0, sign * (0.158 * reach + 0.045 * press), sign * 0.05 * reach)
    local level = (motion.body == 1 and 0 or 0.15) - 1.65 * (motion.scale - 1) - 1.6 * motion.offset
    pose:turn("upperarm_" .. side, level * reach + 0.24 * press, sign * 0.02 * press, 0)
    pose:turn("lowerarm_" .. side, -0.38 * press, -sign * 0.19 * press, sign * 0.04 * press)
    pose:turn("hand_" .. side, -0.05 * press, sign * 0.03 * press, -sign * 0.06 * press)
    local fold = math.max(0, bend - 2 * motion.gait.gain) * reach
    if fold > 0 then Pose.arm(pose, side, sign, tucked, fold, fold, fold) end
    Pose.grasp(pose, side, sign, 0.91 * close - 0.23 * reach, 0.69 * thumb - 0.16 * reach)
    local down = (motion.body == 1 and 0.72 or 0.68) + 0.45 * bend + 1.2 * (motion.scale - 1)
    Pose.focus(pose, motion.face, glance, -down, -sign * (0.46 + 0.05 * bend), -sign * 0.035)
end

return Door
