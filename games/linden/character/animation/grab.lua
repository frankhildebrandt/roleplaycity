local Hands = require("games.linden.character.animation.hands")
local grip = require("games.linden.character.animation.grip")
local sin, cos = math.sin, math.cos

-- Put a hand on a point of the world while the spine leans forward by this angle. "y" counts from the soles and "front"
-- from the middle of the body, both in metres. Undo the lean before solving the wrist in the rig's neutral shoulder
-- frame, so tall and short people hold the same place.
return function(motion, side, sign, hold, lean, weight)
    local arm, pose, scale = motion.arms.keys.arm, motion.pose, motion.scale
    local shoulder = arm.shoulder
    local _, py, pz = pose:pivot("spine_01")
    local dy, dz = (hold.y - motion.offset)/scale - py, -hold.front/scale - pz
    local s, c, size = sin(lean), cos(lean), 0.53/(arm.upper + arm.lower)
    local goal = arm:reach({
        "upperarm_r", (hold.x/scale - shoulder[1])*size, (py + c*dy - s*dz - shoulder[2])*size,
        (shoulder[3] - pz - s*dy - c*dz)*size, along = hold.along, forward = hold.forward,
        fingers = hold.fingers, palm = hold.palm, elbow = hold.elbow,
    })
    local shape = {}
    Hands.relax(shape, 0.22, -0.08)
    Hands.mix(shape, hold.shape, hold.grip)
    grip(pose, side, sign, goal, weight, shape)
end
