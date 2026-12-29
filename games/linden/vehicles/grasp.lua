local Hands = require("games.linden.character.animation.hands")
local Rotation = require("games.linden.character.animation.rotation")
local Grasp = {}
local closed = {
    {0.87, 1.09, 1.03, 0.75, -0.06, 0.32, 0.79, 0.99, 2.3},
    {0.80, 0.99, 0.95, 0.66, 0.01, 0.29, 0.70, 0.80, 1.9},
}

-- Arm:reach measures along the entire hand. Place the middle knuckle using the rig's own palm length.
function Grasp.knuckle(rig)
    local x, y, z = rig.pose:pivot("hand_r")
    local u, v, w = rig.pose:pivot("middle_01_r")
    return math.sqrt((u-x)^2 + (v-y)^2 + (w-z)^2)/rig.hand
end

-- Let go of the grip as the phone or tablet comes up, including during boarding.
function Grasp.apply(motion, arm, goal, weight, resting)
    local pose, sign, shown = motion.pose, arm.sign, arm.shown
    local shape = closed[motion.body]
    if weight < 1 then
        for i, name in ipairs(arm.joints) do
            local x, y, z, w = pose:orientation(name)
            Rotation.mix(goal[i], {w, x, sign*y, sign*z}, 1-weight)
        end
        if not resting then
            shape = {unpack(shown.shape)}
            Hands.mix(shape, closed[motion.body], weight)
        end
    end
    local forward = weight*goal.forward + (1-weight)*shown.forward
    local raise = weight*goal.raise + (1-weight)*shown.raise
    pose:rotate(arm.clavicle, 0, sign*forward, sign*raise)
    for i, name in ipairs(arm.joints) do
        local pitch, yaw, roll = Rotation.angles(goal[i])
        pose:rotate(name, pitch, sign*yaw, sign*roll)
    end
    if not resting then Hands.apply(pose, arm.name, sign, shape) end
end

return Grasp
