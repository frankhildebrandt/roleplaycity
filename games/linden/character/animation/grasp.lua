local Hands = require("games.linden.character.animation.hands")
local Rotation = require("games.linden.character.animation.rotation")

-- Mirror the left arm into the solver's right shoulder frame.
local function localPoint(inverse, sign, x, y, z)
    x, y, z = Rotation.apply(inverse, x, y, z)
    return sign*x, y, -z
end

-- Blend all three joints and the finger curls back to the underlying gesture on release.
local function apply(motion, arm, goal, shape, weight)
    local pose, sign, shown = motion.pose, arm.sign, arm.shown
    if weight < 1 then
        for i, name in ipairs(arm.joints) do
            local x, y, z, w = pose:orientation(name)
            Rotation.mix(goal[i], {w, x, sign*y, sign*z}, 1-weight)
        end
        if shape then
            local start = {unpack(shown.shape)}
            Hands.mix(start, shape, weight)
            shape = start
        end
    end
    local forward = weight*goal.forward + (1-weight)*shown.forward
    local raise = weight*goal.raise + (1-weight)*shown.raise
    pose:rotate(arm.clavicle, 0, sign*forward, sign*raise)
    for i, name in ipairs(arm.joints) do
        local pitch, yaw, roll = Rotation.angles(goal[i])
        pose:rotate(name, pitch, sign*yaw, sign*roll)
    end
    if shape then Hands.apply(pose, arm.name, sign, shape) end
end

-- Use the middle knuckle as a contact point. Coordinates and hand directions are relative to the
-- posed chest, in the space of the target. The pole of the elbow stays relative to the shoulder.
return function(motion, arm, inverse, x, y, z, goal, shape, weight)
    if weight <= 0 then return end
    local rig, sign = motion.arms.keys.arm, arm.sign
    local size = 0.53/((rig.upper + rig.lower)*motion.scale)
    goal[1], goal.along = "spine_03", rig.knuckle
    goal[2], goal[3], goal[4] = localPoint(inverse, sign, x*size, y*size, z*size)
    goal.fingers = {localPoint(inverse, sign, unpack(goal.fingers))}
    goal.palm = {localPoint(inverse, sign, unpack(goal.palm))}
    apply(motion, arm, rig:reach(goal), shape, weight)
end
