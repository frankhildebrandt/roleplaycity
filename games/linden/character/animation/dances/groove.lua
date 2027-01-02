local Arms = require("games.linden.character.animation.dances.arms")
local Rhythm = require("games.linden.character.animation.dances.rhythm")
local Routine = require("games.linden.character.animation.dances.routine")
local sway, rock, hit, between, awake = Rhythm.sway, Rhythm.rock, Rhythm.hit, Rhythm.between, Rhythm.awake

-- One heel stays down and the toes tap on every beat. The weight rests on the other leg.
local tap = {}
for beat = 0, 7 do
    tap[2 * beat + 1] = {beat, 0.15, 0.10, turn = 0.32, span = 0.28}
    tap[2 * beat + 2] = {beat + 0.55, 0.15, 0.10, turn = 0.32, heel = -0.20, span = 0.38}
end
tap.left = {{0, 0.10, -0.02, turn = 0.14}}
local foot = Routine.new{
    id = 35, label = "Fußwippen", note = "Die Fußspitze tippt mit, sonst bleibt alles ruhig.",
    beats = 8, steps = tap,
    move = function(p, beat)
        local slow, nod = sway(beat, 8, 1), hit(beat, 0.12)
        p.transfer, p.sway = -0.48 + 0.03 * slow, -0.03
        p.dip, p.bow, p.lean = 0.004 + 0.003 * nod, 0.01, 0.02 * slow
        p.chest, p.yaw = -0.03 + 0.02 * slow, 0.06 * sway(beat, 8, 3)
        p.pitch, p.roll = 0.01 - 0.035 * nod, 0.05 + 0.02 * slow
        p.smile, p.brow = 0.16, 0.10 - 0.07 * nod
    end,
}

-- The head leads, the knees only follow a little. Every other beat counts more.
local head = Routine.new{
    id = 36, label = "Kopfnicken", note = "Der Kopf nickt im Takt, die Knie geben leicht nach.",
    beats = 8,
    steps = {
        {3.5, 0.13, 0.03, turn = 0.20, heel = 0.14, span = 0.8}, {4.5, 0.13, 0.03, turn = 0.20, span = 0.8},
        left = {{0.5, 0.13, -0.02, turn = 0.18, span = 0.8}, {7.5, 0.13, -0.02, turn = 0.18, heel = 0.14, span = 0.8}},
    },
    move = function(p, beat)
        local slow, nod, strong = sway(beat, 8, 7), hit(beat, 0.06, 1.2), 0.5 + 0.5 * sway(beat, 2)
        p.pitch = 0.05 - (0.13 + 0.07 * strong) * nod
        p.bow, p.dip = 0.02 + 0.022 * hit(beat, 0), 0.010 + 0.009 * hit(beat, 0)
        p.transfer, p.lean = 0.24 * slow, 0.02 * slow
        p.roll, p.yaw = 0.04 * slow, 0.05 * sway(beat, 8, 2)
        p.smile, p.brow, p.squint = 0.14, 0.05 - 0.09 * nod, 0.16
    end,
}

local lifted = {"upperarm_r", 0.075, -0.475, 0.11, fingers = {0.02, -0.92, 0.38}, palm = {-0.97, 0, 0.22}, elbow = {0.5, -0.2, -0.85}, raise = 0.17, forward = 0.05,
                wide = {0.20, -0.40, 0.15, 0.6}}
local sunk = {"upperarm_r", 0.070, -0.505, 0.06, fingers = {0.06, -0.96, 0.24}, palm = {-0.97, 0, 0.22}, elbow = {0.5, -0.2, -0.85}, raise = -0.03,
              wide = {0.19, -0.45, 0.10, 0.6}}

-- One shoulder after the other comes up while the weight passes from leg to leg.
local shoulders = Routine.new{
    id = 37, label = "Schulterwippen", note = "Die Schultern heben sich abwechselnd, das Gewicht wandert mit.",
    beats = 4, shape = "soft",
    steps = {{0.6, 0.14, 0.01, turn = 0.20, span = 0.7}, {2.1, 0.14, 0.01, turn = 0.20, heel = 0.20, span = 0.8}},
    arms = {{0, sunk, span = 0.9}, {1, lifted, span = 0.9}, {2, sunk, span = 0.9}, {3, lifted, span = 0.9}, shift = 1},
    move = function(p, beat)
        local side, shoulder = sway(beat, 4, 0.2), sway(beat, 2, 1)
        p.transfer, p.sway = 0.48 * side, 0.03 * side
        p.lean, p.chest = 0.035 * side, 0.05 * shoulder
        p.dip, p.bow = 0.010 + 0.012 * hit(beat, 0.1), 0.02
        p.roll, p.pitch, p.yaw = -0.035 * shoulder, 0.02 - 0.05 * hit(beat, 0.12), 0.05 * side
        p.smile, p.brow = 0.28, 0.12 + 0.05 * shoulder
    end,
}

local near = {"upperarm_r", 0.07, -0.20, 0.25, fingers = {-0.38, 0.35, 0.86}, palm = {-0.82, -0.45, -0.20}, elbow = {0.7, -1, -0.3},
              wide = {0.11, -0.18, 0.30, 0.8}}

-- A calm club groove: settle on one leg for two beats with a small double bounce, then on the other. Every fourth side
-- holds for a look across the bar.
local loungeSway = Routine.new{
    id = 80, label = "Tresenblick", note = "Lockeres Hüftwiegen an der Bar mit sanftem Schulterrollen und wechselndem Fersentippen.",
    form = "open", cue = 4, beats = 8, flow = 0.5, shape = "soft", trail = 0.05,
    carry = {out = 0.135, turn = 0.22},
    arms = {
        {0.7, Arms.fore}, {2.6, near}, {4.6, Arms.drift}, {6.7, near},
        left = {{0.8, Arms.drift}, {2.7, Arms.fore}, {4.4, Arms.waist, span = 1.0}, {7.2, Arms.drift, span = 0.9}},
    },
    move = function(p, beat)
        local side, bounce = rock(beat, 4, 0.9), hit(beat, 0.1)
        local look = between(beat, 4.5, 6.6, 8, 0.6)
        p.transfer, p.sway, p.twist = side, 0.05 * side, 0.09 * side
        p.dip, p.push = 0.026 + 0.020 * bounce * (1 - 0.6 * look), 0.012 * bounce
        p.bow, p.arch = 0.03 + 0.025 * bounce, 0.03 * sway(beat, 2, 0.9) + 0.05 * look
        p.lean, p.chest = -0.05 * side, -0.11 * side
        p.pitch, p.yaw, p.roll = 0.02 - 0.06 * bounce + 0.05 * look, 0.10 * side + 0.34 * look, -0.05 * side
        p.smile, p.brow, p.squint = 0.26 + 0.14 * look, 0.10 + 0.10 * look + awake(beat), 0.10
    end,
}

return {label = "Wippen", tempo = 104, range = {84, 140}, accents = {42, 41}, foot, head, shoulders, loungeSway}
