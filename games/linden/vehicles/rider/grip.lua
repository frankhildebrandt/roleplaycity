local Hands = require("games.linden.character.animation.hands")
local Rotation = require("games.linden.character.animation.rotation")
local sin, cos = math.sin, math.cos
local closed = {
    {0.87, 1.09, 1.03, 0.75, -0.06, 0.32, 0.79, 0.99, 2.3},
    {0.80, 0.99, 0.95, 0.66, 0.01, 0.29, 0.70, 0.80, 1.9},
}

-- Mirror the left arm into the solver's right shoulder frame.
local function localPoint(inverse, sign, x, y, z)
    x, y, z = Rotation.apply(inverse, x, y, z)
    return sign*x, y, -z
end

-- Arm:reach measures along the entire hand. Place the middle knuckle using the rig's own palm length.
local function knuckle(rig)
    local x, y, z = rig.pose:pivot("hand_r")
    local u, v, w = rig.pose:pivot("middle_01_r")
    return math.sqrt((u-x)^2 + (v-y)^2 + (w-z)^2)/rig.hand
end

-- Let go of the grip as the phone or tablet comes up, including during boarding.
local function apply(motion, arm, goal, weight)
    local pose, sign, shown = motion.pose, arm.sign, arm.shown
    local shape = closed[motion.body]
    if weight < 1 then
        for i, name in ipairs(arm.joints) do
            local x, y, z, w = pose:orientation(name)
            Rotation.mix(goal[i], {w, x, sign*y, sign*z}, 1-weight)
        end
        shape = {unpack(shown.shape)}
        Hands.mix(shape, closed[motion.body], weight)
    end
    local forward = weight*goal.forward + (1-weight)*shown.forward
    local raise = weight*goal.raise + (1-weight)*shown.raise
    pose:rotate(arm.clavicle, 0, sign*forward, sign*raise)
    for i, name in ipairs(arm.joints) do
        local pitch, yaw, roll = Rotation.angles(goal[i])
        pose:rotate(name, pitch, sign*yaw, sign*roll)
    end
    Hands.apply(pose, arm.name, sign, shape)
end

-- Aim just above the bar, with enough palm past the shaft for the fingers to curl underneath.
local function grasp(motion, spec, arm, inverse, x, y, z, steer)
    local rig, sign = motion.arms.keys.arm, arm.sign
    local occupied = sign == 1 and motion.hold.amount or motion.hold.tablet
    local weight = motion.seated*(1-occupied)
    if weight <= 0 then return end
    local size = 0.53/((rig.upper + rig.lower)*motion.scale)
    local c, s = cos(steer), sin(steer)
    local across, back = sign*spec.gripX, spec.gripZ - spec.handleZ - 0.023
    local dx = across*c - back*s - x
    local dy = spec.gripY + 0.024 - y
    local dz = spec.handleZ + across*s + back*c - z
    local wrist = steer - sign*0.19
    local out, up, front = localPoint(inverse, sign, dx*size, dy*size, dz*size)
    local goal = rig:reach({
        "spine_03", out, up, front,
        along = knuckle(rig),
        forward = 0.22 - sign*steer*0.30, raise = math.max(0, -sign*steer),
        fingers = {localPoint(inverse, sign, sin(wrist), -0.20, -cos(wrist))},
        palm = {localPoint(inverse, sign, 0, -1, 0)},
        elbow = {0.64, -1, -0.4},
    })
    apply(motion, arm, goal, weight)
end

-- Read the chest after leaning, so the two wrists can stay on the turning bar.
return function(motion, spec, steer, offset, seat, inverse)
    local pose, k = motion.pose, motion.scale
    local x, y, z = pose:point("spine_03", pose:pivot("spine_03"))
    x, y, z = x*k, y*k + offset, z*k + seat
    grasp(motion, spec, motion.arms.left, inverse, x, y, z, steer)
    grasp(motion, spec, motion.arms.right, inverse, x, y, z, steer)
end
