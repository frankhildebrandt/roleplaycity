local Grasp = require("games.linden.vehicles.grasp")
local Rotation = require("games.linden.character.animation.rotation")
local sin, cos = math.sin, math.cos

-- Mirror the left arm into the solver's right shoulder frame.
local function localPoint(inverse, sign, x, y, z)
    x, y, z = Rotation.apply(inverse, x, y, z)
    return sign*x, y, -z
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
        along = Grasp.knuckle(rig),
        forward = 0.22 - sign*steer*0.30, raise = math.max(0, -sign*steer),
        fingers = {localPoint(inverse, sign, sin(wrist), -0.20, -cos(wrist))},
        palm = {localPoint(inverse, sign, 0, -1, 0)},
        elbow = {0.64, -1, -0.4},
    })
    Grasp.apply(motion, arm, goal, weight)
end

-- Read the chest after leaning, so the two wrists can stay on the turning bar.
return function(motion, spec, steer, offset, seat, inverse)
    local pose, k = motion.pose, motion.scale
    local x, y, z = pose:point("spine_03", pose:pivot("spine_03"))
    x, y, z = x*k, y*k + offset, z*k + seat
    grasp(motion, spec, motion.arms.left, inverse, x, y, z, steer)
    grasp(motion, spec, motion.arms.right, inverse, x, y, z, steer)
end
