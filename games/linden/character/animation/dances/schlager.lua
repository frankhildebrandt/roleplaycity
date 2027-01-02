local Arms = require("games.linden.character.animation.dances.arms")
local Poses = require("games.linden.character.animation.emote_poses")
local Rhythm = require("games.linden.character.animation.dances.rhythm")
local Routine = require("games.linden.character.animation.dances.routine")
local cos, sin, pi = math.cos, math.sin, math.pi
local sway, hit = Rhythm.sway, Rhythm.hit

-- Settle into the knees just after contact, then let the chin follow.
local stepTouch = Routine.new{
    id = 13, label = "Wechselschritt", note = "Seitschritt, antippen, zurück. Die Arme schwingen mit.",
    beats = 4, trail = 0.053, arm = Poses.dance,
    steps = {{0.86, 0.204, 0, turn = 0.14, span = 0.72}, {3.86, -0.01, 0.048, turn = 0.04, heel = 0.115, span = 0.72}},
    -- The arm opposite the supporting leg comes up. Both elbows rebound on the offbeat.
    beat = function(t, sign)
        return 0.50 + 0.34 * sign * cos(pi * (t - 0.07)) + 0.15 * cos(4 * pi * (t - 0.21))
    end,
    move = function(p, beat)
        local t = beat / 2
        local side, bounce = cos(pi * t), cos(4 * pi * (t - 0.05))
        p.transfer = -1.08 * math.tanh(1.65 * side)
        p.dip = 0.045 + 0.018 * bounce - 0.004 * cos(2 * pi * t)
        p.bow, p.chest = 0.052 + 0.019 * bounce, 0.14 * cos(pi * (t - 0.08)) + 0.035 * sin(2 * pi * t)
        p.pitch, p.yaw, p.roll = 0.012 - 0.058 * cos(4 * pi * (t - 0.10)), 0.07 * side, 0.036 * sin(pi * (t - 0.16))
        p.smile, p.brow, p.squint = 0.46 + 0.09 * side, 0.21 - 0.09 * bounce, 0.06 + 0.03 * side
    end,
}

local partner = {"upperarm_r", 0.10, -0.22, 0.34, fingers = {-0.30, 0.18, 0.92}, palm = {-0.35, -0.9, 0.05}, elbow = {0.7, -1, -0.3},
                 wide = {0.14, -0.18, 0.38, 0.9}}
local drawn = {"upperarm_r", 0.17, -0.23, 0.22, fingers = {-0.30, 0.02, 0.95}, palm = {-0.35, -0.9, 0.05}, elbow = {0.7, -0.9, -0.6},
               wide = {0.24, -0.19, 0.28, 0.9}}

-- Two steps forward and a tap, two steps back and a tap. The left foot always taps and leads again.
local forward = Rhythm.curve(6, {0, 0.045, 1.2, 0.095, 2, 0.085, 3, -0.03, 4.2, -0.085, 5, -0.075})
local weight = Rhythm.curve(6, {0, -0.50, 1, 0.52, 2, 0.60, 3, -0.50, 4, 0.52, 5, 0.60})
local foxtrot = Routine.new{
    id = 26, form = "hold", label = "Discofox", note = "Zwei Schritte vor, antippen, zwei zurück, antippen. Die Hände führen vor dem Körper.",
    beats = 6, shape = "loose", trail = 0.04,
    steps = {
        {1, 0.12, 0.13}, {4, 0.12, -0.11, heel = 0.14}, {4.4, 0.12, -0.11, span = 0.3},
        left = {{0, 0.12, 0.13}, {2, 0.03, 0.10, heel = 0.34}, {3, 0.12, -0.11, heel = 0.14}, {3.4, 0.12, -0.11, span = 0.3}, {5, 0.03, -0.09, heel = 0.34}},
    },
    arms = {{0.1, partner, span = 0.8}, {1.1, drawn, span = 0.8}, {2, partner, span = 0.7}, {3.1, drawn, span = 0.8}, {4.1, partner, span = 0.8}, {5, drawn, span = 0.7},
            left = {{0.1, drawn, span = 0.8}, {1.1, partner, span = 0.8}, {2, drawn, span = 0.7}, {3.1, partner, span = 0.8}, {4.1, drawn, span = 0.8}, {5, partner, span = 0.7}}},
    move = function(p, beat)
        local side, give = weight(beat), hit(beat, 0.15)
        p.transfer, p.push = side, forward(beat)
        p.dip, p.bow = 0.022 + 0.022 * give, 0.03 + 0.02 * give
        p.chest, p.twist, p.sway = -0.16 * side, 0.14 * side, 0.05 * side
        p.lean, p.roll, p.yaw = 0.03 * side, -0.05 * side, 0.05 * side
        p.pitch, p.smile, p.brow = 0.01 - 0.05 * give, 0.48, 0.24 - 0.10 * give
    end,
}

local linked = {"upperarm_r", 0.38, 0.04, 0.17, fingers = {0.80, 0.25, 0.45}, palm = {-0.10, -0.95, 0.1}, elbow = {0.2, -0.9, -0.7}, raise = 0.10}
local linkedUp = {"upperarm_r", 0.37, 0.11, 0.17, fingers = {0.78, 0.32, 0.45}, palm = {-0.10, -0.95, 0.1}, elbow = {0.2, -0.9, -0.7}, raise = 0.16}

-- Four beats swaying with the arms around the neighbours, then four claps.
local clapping = Rhythm.curve(8, {0.3, 0, 3.2, 0, 4.2, 1, 7, 1})
local schunkeln = Routine.new{
    id = 27, label = "Schunkeln", note = "Wiegen wie eingehakt auf der Bank, danach viermal klatschen.",
    beats = 8, shape = "flat",
    steps = {
        {1, 0.19, 0, turn = 0.18, heel = 0.22, span = 0.8}, {2, 0.19, 0, turn = 0.18, span = 0.7},
        {5, 0.19, 0, turn = 0.18, heel = 0.16, span = 0.6}, {5.7, 0.19, 0, turn = 0.18, span = 0.6},
        left = {{3, 0.19, 0, turn = 0.18, heel = 0.22, span = 0.8}, {4, 0.19, 0, turn = 0.18, span = 0.7},
                {7, 0.19, 0, turn = 0.18, heel = 0.16, span = 0.6}, {7.7, 0.19, 0, turn = 0.18, span = 0.6}},
    },
    arms = {
        {0.1, linked, span = 1}, {1, linkedUp}, {3, linked}, {4, Arms.clap, span = 0.95}, {4.5, Arms.clapOpen}, {5, Arms.clap}, {5.5, Arms.clapOpen},
        {6, Arms.clap}, {6.5, Arms.clapOpen}, {7, Arms.clap},
        left = {{0.1, linked, span = 1}, {1, linked}, {3, linkedUp}, {4, Arms.catch, span = 0.95}, {4.5, Arms.catchOpen}, {5, Arms.catch}, {5.5, Arms.catchOpen},
                {6, Arms.catch}, {6.5, Arms.catchOpen}, {7, Arms.catch}},
    },
    move = function(p, beat)
        local clap = clapping(beat)
        local side = -sway(beat, 4, 1) * (1 - 0.45 * clap)
        p.transfer, p.lean = 0.85 * side, -0.14 * side * (1 - clap)
        p.sway, p.chest = 0.05 * side, 0.05 * side * clap
        p.dip, p.bow = 0.018 + 0.014 * hit(beat, 0.15) + 0.008 * clap, 0.02 + 0.02 * clap
        p.roll, p.pitch = -0.08 * side, 0.03 - 0.05 * hit(beat, 0.1) * clap
        p.smile, p.brow = 0.70, 0.30 - 0.10 * hit(beat, 0.15)
    end,
}

local onto = {"upperarm_r", 0.01, 0.00, 0.46, fingers = {-0.08, 0.16, 0.98}, palm = {-0.10, -0.98, 0.1}, elbow = {0.8, -0.8, 0}, forward = 0.06, raise = 0.06}
local ontoUp = {"upperarm_r", 0.01, 0.05, 0.44, fingers = {-0.08, 0.20, 0.97}, palm = {-0.10, -0.98, 0.1}, elbow = {0.8, -0.8, 0}, forward = 0.06, raise = 0.10}
local pull = {"upperarm_r", 0.19, 0.16, 0.22, fingers = {-0.05, 0.98, 0.18}, palm = {-0.9, 0, 0.4}, elbow = {0.9, -0.7, 0.1}, raise = 0.14}

-- Marching in a line with the hands on the shoulders ahead. At the end of the phrase the free arm waves.
local polonaise = Routine.new{
    id = 28, form = "hold", label = "Polonaise", note = "Im Gleichschritt, die Hände auf den Schultern vor dir. Zum Schluss winkt ein Arm.",
    beats = 8, shape = "flat",
    steps = {
        {0, 0.15, 0.02, lift = 0, span = 0.45}, {1.5, 0.15, 0.05, up = 0.11, heel = 0.30, lift = 0},
        {2, 0.15, 0.02, lift = 0, span = 0.45}, {3.5, 0.15, 0.05, up = 0.11, heel = 0.30, lift = 0},
        {4, 0.15, 0.02, lift = 0, span = 0.45}, {5.5, 0.15, 0.05, up = 0.11, heel = 0.30, lift = 0},
        {6, 0.15, 0.02, lift = 0, span = 0.45}, {7.5, 0.15, 0.05, up = 0.11, heel = 0.30, lift = 0},
        left = {
            {0.5, 0.15, 0.05, up = 0.11, heel = 0.30, lift = 0}, {1, 0.15, 0.02, lift = 0, span = 0.45},
            {2.5, 0.15, 0.05, up = 0.11, heel = 0.30, lift = 0}, {3, 0.15, 0.02, lift = 0, span = 0.45},
            {4.5, 0.15, 0.05, up = 0.11, heel = 0.30, lift = 0}, {5, 0.15, 0.02, lift = 0, span = 0.45},
            {6.5, 0.15, 0.05, up = 0.11, heel = 0.30, lift = 0}, {7, 0.15, 0.02, lift = 0, span = 0.45},
        },
    },
    arms = {{0, onto, span = 0.7}, {1, ontoUp}, {2, onto}, {3, ontoUp}, {3.9, onto}, {4.9, Arms.high}, {5.5, pull}, {6.1, Arms.high}, {6.7, pull},
            left = {{1, onto}, {2, ontoUp}, {3, onto}, {4, ontoUp}, {5, onto}, {6, ontoUp}, {7, onto}, {8, ontoUp}}},
    move = function(p, beat)
        local side, give = sway(beat, 2, 0.35), hit(beat, 0.15)
        local wave = Rhythm.between(beat, 4, 7, 8, 0.8)
        p.transfer, p.dip = 0.66 * side, 0.018 + 0.020 * give
        p.sway, p.lean = 0.05 * side, 0.06 * side
        p.bow, p.chest = 0.05 + 0.015 * give, 0.07 * side - 0.10 * wave
        p.roll, p.yaw, p.pitch = -0.07 * side, -0.16 * wave, 0.02 + 0.10 * wave
        p.smile, p.brow = 0.62 + 0.12 * wave, 0.20 + 0.10 * wave + 0.08 * give
    end,
}

return {label = "Schlager", tempo = 120, range = {100, 136}, accents = {42, 41}, stepTouch, foxtrot, schunkeln, polonaise}
