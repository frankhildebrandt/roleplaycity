local Pose = require("games.linden.character.interactions.pose")
local pulse = Pose.pulse

-- The dial is attached to the forearm. Bring its outward normal towards the eyes before relaxing the wrist.
local read = {
    {0.089, 0.805, 0.725, -0.393, 1.175, 1.354, 0.156, 0.374, 0.133},
    {0.141, 0.790, 0.581, -0.518, 1.200, 1.411, 0.090, 0.426, 0.038},
}

-- Look down first, clear the cuff, read, then look up before lowering the arm.
return function(pose, motion, sign, t)
    local side = sign < 0 and "l" or "r"
    local gaze = pulse(t, 0, 0.42, 1.22, 1.58)
    local raise = pulse(t, 0.055, 0.57, 1.31, 1.81)
    local fold = pulse(t, 0.14, 0.63, 1.35, 1.79)
    local turn = pulse(t, 0.23, 0.67, 1.29, 1.74)
    local clear = pulse(t, 0.055, 0.26, 0.27, 0.61)
    local settle = pulse(t, 0.50, 0.67, 0.68, 0.92)
    pose:turn("spine_01", -0.042 * raise, sign * 0.036 * raise, sign * 0.017 * raise)
    pose:turn("spine_03", -0.072 * gaze, sign * 0.045 * raise, -sign * 0.043 * gaze)
    pose:turn("clavicle_" .. side, 0, sign * 0.16 * raise, sign * 0.045 * raise)
    Pose.arm(pose, side, sign, read[motion.body], raise, fold, turn)
    pose:turn("upperarm_" .. side, 0.35 * clear + 0.038 * settle, 0, 0)
    pose:turn("hand_" .. side, -0.12 * clear, sign * 0.06 * settle, 0)
    Pose.grasp(pose, side, sign, 0.42 * turn - 0.09 * clear, 0.63 * turn)
    local pitch = motion.body == 1 and -0.96 or -1.03
    Pose.focus(pose, motion.face, gaze, pitch, -sign * 0.31, -sign * 0.085)
end
