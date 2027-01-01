local Poses = require("games.linden.character.animation.emote_poses")
local Routine = require("games.linden.character.animation.dances.routine")
local cos, sin, pi = math.cos, math.sin, math.pi

-- Settle into the knees just after contact, then let the chin follow.
local function stepTouch(p, beat)
    local t = beat / 2
    local side, bounce = cos(pi * t), cos(4 * pi * (t - 0.05))
    p.transfer = -1.08 * math.tanh(1.65 * side)
    p.dip = 0.045 + 0.018 * bounce - 0.004 * cos(2 * pi * t)
    p.bow, p.chest = 0.052 + 0.019 * bounce, 0.14 * cos(pi * (t - 0.08)) + 0.035 * sin(2 * pi * t)
    p.pitch, p.yaw, p.roll = 0.012 - 0.058 * cos(4 * pi * (t - 0.10)), 0.07 * side, 0.036 * sin(pi * (t - 0.16))
    p.smile, p.brow, p.squint = 0.46 + 0.09 * side, 0.21 - 0.09 * bounce, 0.06 + 0.03 * side
end

return {
    label = "Schlager", tempo = 120,
    Routine.new{
        id = 13, label = "Wechselschritt", note = "Seitschritt, antippen, zurück. Die Arme schwingen mit.",
        beats = 4, trail = 0.053, arm = Poses.dance, move = stepTouch,
        -- The arm opposite the supporting leg comes up. Both elbows rebound on the offbeat.
        beat = function(t, sign)
            return 0.50 + 0.34 * sign * cos(pi * (t - 0.07)) + 0.15 * cos(4 * pi * (t - 0.21))
        end,
        steps = {
            {0.86, 0.204, 0, turn = 0.14, span = 0.72},
            {3.86, -0.01, 0.048, turn = 0.04, heel = 0.115, span = 0.72},
        },
    },
}
