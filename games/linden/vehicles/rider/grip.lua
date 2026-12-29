local reach = require("games.linden.character.animation.grasp")
local sin, cos = math.sin, math.cos
local closed = {
    {0.87, 1.09, 1.03, 0.75, -0.06, 0.32, 0.79, 0.99, 2.3},
    {0.80, 0.99, 0.95, 0.66, 0.01, 0.29, 0.70, 0.80, 1.9},
}

-- Aim just above the bar, with enough palm past the shaft for the fingers to curl underneath.
local function grasp(motion, spec, arm, inverse, x, y, z, steer)
    local sign = arm.sign
    local occupied = sign == 1 and motion.hold.amount or motion.hold.tablet
    local weight = motion.seated*(1-occupied)
    if weight <= 0 then return end
    local c, s = cos(steer), sin(steer)
    local across, back = sign*spec.gripX, spec.gripZ - spec.handleZ - 0.023
    local dx = across*c - back*s - x
    local dy = spec.gripY + 0.024 - y
    local dz = spec.handleZ + across*s + back*c - z
    local wrist = steer - sign*0.19
    reach(motion, arm, inverse, dx, dy, dz, {
        forward = 0.22 - sign*steer*0.30, raise = math.max(0, -sign*steer),
        fingers = {sin(wrist), -0.20, -cos(wrist)}, palm = {0, -1, 0}, elbow = {0.64, -1, -0.4},
    }, closed[motion.body], weight)
end

-- Read the chest after leaning, so the two wrists can stay on the turning bar.
return function(motion, spec, steer, offset, seat, inverse)
    local pose, k = motion.pose, motion.scale
    local x, y, z = pose:point("spine_03", pose:pivot("spine_03"))
    x, y, z = x*k, y*k + offset, z*k + seat
    grasp(motion, spec, motion.arms.left, inverse, x, y, z, steer)
    grasp(motion, spec, motion.arms.right, inverse, x, y, z, steer)
end
