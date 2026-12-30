local Pose = require("games.linden.character.interactions.pose")
local pulse = Pose.pulse

-- Double up around the blow, draw the head in and pull both arms to the body.
return function(pose, t)
    local hit = pulse(t, 0, 0.09, 0.12, 0.45)
    pose:turn("spine_01", -0.20 * hit, 0.05 * hit, 0.03 * hit)
    pose:turn("spine_03", -0.24 * hit, 0.12 * hit, 0.05 * hit)
    pose:turn("neck_01", -0.10 * hit, -0.08 * hit, 0)
    pose:turn("head", -0.16 * hit, -0.12 * hit, -0.06 * hit)
    for side, sign in pairs({l = -1, r = 1}) do
        pose:turn("clavicle_" .. side, 0, 0, sign * 0.10 * hit)
        pose:turn("upperarm_" .. side, 0.22 * hit, 0, 0)
        pose:turn("lowerarm_" .. side, 0.55 * hit, 0, 0)
    end
end
