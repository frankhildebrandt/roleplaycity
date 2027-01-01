local Hands = require("games.linden.character.animation.hands")
local Rotation = require("games.linden.character.animation.rotation")

local function orient(pose, joint, sign, target, weight)
    local x, y, z, w = pose:orientation(joint)
    local q = Rotation.mix({w, x, y*sign, z*sign}, target, weight)
    local pitch, yaw, roll = Rotation.angles(q)
    pose:rotate(joint, pitch, yaw*sign, roll*sign)
end

-- Blend one arm towards a solved goal of Arm:reach and give its hand this shape.
return function(pose, side, sign, goal, weight, shape)
    orient(pose, "clavicle_" .. side, sign, Rotation.euler({}, 0, goal.forward, goal.raise), weight)
    orient(pose, "upperarm_" .. side, sign, goal[1], weight)
    orient(pose, "lowerarm_" .. side, sign, goal[2], weight)
    orient(pose, "hand_" .. side, sign, goal[3], weight)
    Hands.apply(pose, side, sign, shape)
end
