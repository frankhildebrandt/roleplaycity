local Arms = require("games.linden.character.animation.dances.arms")
local Rhythm = require("games.linden.character.animation.dances.rhythm")
local Routine = require("games.linden.character.animation.dances.routine")
local sway, rock, hit, between = Rhythm.sway, Rhythm.rock, Rhythm.hit, Rhythm.between

-- Sultry lounge and burlesque hand goals, keeping safe clearance from torso and head on all body builds.
local waist = {"upperarm_r", 0.31, -0.32, 0.14, fingers = {0.35, -0.86, 0.36}, palm = {-0.86, -0.20, 0.46}, elbow = {0.5, 0.1, -0.9},
               wide = {0.37, -0.30, 0.18, 0.8}}
local veil = {"upperarm_r", 0.26, 0.08, 0.32, fingers = {-0.10, 0.45, 0.88}, palm = {-0.82, -0.32, -0.46}, elbow = {0.6, -0.8, -0.2},
              wide = {0.30, 0.10, 0.36, 0.9}, raise = 0.08}
local halo = {"upperarm_r", 0.22, 0.45, 0.14, fingers = {-0.30, 0.92, 0.24}, palm = {-0.45, -0.28, 0.85}, elbow = {0.9, -0.25, 0.1}, raise = 0.26}
local drape = {"upperarm_r", 0.40, -0.34, 0.18, fingers = {0.68, -0.66, 0.30}, palm = {-0.52, -0.58, 0.62}, elbow = {0.4, 0.1, -0.9},
               wide = {0.44, -0.32, 0.20, 0.8}}

-- Slow velvet step-touch with deep hip sway and languid trailing arms.
local velvetStep = Routine.new{
    id = 65, label = "Samtschritt", note = "Langsamer Seitschritt mit weichem Hüftschwung und nachziehenden Armen.",
    form = "open", cue = 4, beats = 8, flow = 0.9, shape = "soft", trail = 0.09,
    steps = {
        {0.5, 0.26, 0.02, turn = 0.30, span = 1.0},
        {2.5, 0.14, 0.04, turn = 0.24, heel = 0.26, span = 1.0},
        {4.5, 0.26, 0.02, turn = 0.30, span = 1.0},
        {6.5, 0.14, -0.02, turn = 0.24, heel = 0.22, span = 1.0},
    },
    arms = {{0.4, drape}, {2.4, Arms.side}, {4.4, waist}, {6.4, Arms.sideLow}},
    move = function(p, beat)
        local side = rock(beat, 8, 6.2)
        p.transfer, p.sway = 0.80 * side, 0.15 * side
        p.dip, p.bow = 0.050 + 0.020 * hit(beat, 0.2), 0.02 - 0.05 * math.abs(side)
        p.chest, p.twist, p.lean = -0.20 * sway(beat, 8, 5.4), 0.14 * side, 0.12 * side
        p.pitch, p.yaw, p.roll = 0.05, 0.20 * side, 0.07 * side
        p.smile, p.brow, p.squint = 0.36, 0.14, 0.12
    end,
}

-- Classic burlesque fan-like sweeping arms rising from low to wide overhead with a proud chest arch.
local fanArms = Routine.new{
    id = 66, label = "Fächerarm", note = "Beide Arme wie ein Fächer von unten weit über den Kopf aufspannen.",
    form = "high", cue = 4, beats = 8, flow = 0.9, shape = "open", trail = 0.08,
    steps = {
        {0.5, 0.22, 0.02, turn = 0.28, span = 1.0},
        {3.5, 0.22, 0.02, turn = 0.28, heel = 0.32, span = 1.2},
        {6.5, 0.22, 0.02, turn = 0.28, span = 1.2},
        left = {
            {0.5, 0.22, 0.02, turn = 0.28, span = 1.0},
            {3.5, 0.22, 0.02, turn = 0.28, heel = 0.32, span = 1.2},
            {6.5, 0.22, 0.02, turn = 0.28, span = 1.2},
        },
    },
    arms = {{0.5, drape}, {2.4, Arms.side}, {4.2, Arms.sideHigh}, {5.8, halo}, {7.4, Arms.sideLow}, shift = 0},
    move = function(p, beat)
        local bloom = between(beat, 2.8, 6.4, 8, 1.2)
        local side = sway(beat, 8, 0.4)
        p.transfer, p.sway = 0.46 * side, 0.09 * side
        p.dip = 0.048 - 0.028 * bloom + 0.012 * hit(beat, 0.1)
        p.bow = 0.04 - 0.18 * bloom
        p.chest, p.twist, p.lean = -0.14 * side, 0.10 * side, 0.07 * side
        p.pitch, p.yaw, p.roll = 0.02 + 0.18 * bloom, 0.14 * side, 0.05 * side
        p.smile, p.brow = 0.40 + 0.16 * bloom, 0.16 + 0.12 * bloom
    end,
}

-- Figure-8 pelvis trace on planted balls of the feet with low fluid hands.
local figureEight = Routine.new{
    id = 67, label = "Hüftacht", note = "Die Hüfte zeichnet auf den Ballen eine liegende Acht, die Hände fließen tief mit.",
    form = "open", cue = 4, beats = 4, flow = 0.9, shape = "soft", trail = 0.08,
    steps = {
        {0.5, 0.24, 0.02, turn = 0.30, heel = 0.18, span = 0.9},
        {2.0, 0.24, 0.02, turn = 0.30, heel = 0.06, span = 0.9},
    },
    arms = {{0, waist}, {1.2, drape}, {2.4, Arms.sideLow}, {3.4, veil}},
    move = function(p, beat)
        local side = sway(beat, 4, 0.0)
        local eight = sway(beat, 2, 0.5)
        p.transfer, p.sway = 0.84 * side, 0.16 * side
        p.push, p.twist = 0.044 * eight, 0.20 * sway(beat, 4, 1.0)
        p.tilt = -0.05 * eight
        p.dip, p.bow = 0.056 + 0.018 * hit(beat, 0.2), 0.02 - 0.04 * eight
        p.chest, p.lean = -0.22 * sway(beat, 4, 0.4), 0.11 * side
        p.pitch, p.yaw, p.roll = 0.04, 0.16 * side, 0.06 * side
        p.smile, p.brow, p.squint = 0.36, 0.14, 0.14
    end,
}

-- Dramatic reclined chest-out sway, stepping back onto alternating raised heels while one arm reaches high.
local backSway = Routine.new{
    id = 68, label = "Rückschwung", note = "Zurückgelehnter Schritt auf die Ballen mit hoch aufziehendem Gegenarm.",
    form = "open", cue = 4, beats = 8, flow = 0.85, shape = "soft", trail = 0.07,
    steps = {
        {0.5, 0.20, -0.08, turn = 0.26, heel = 0.24, span = 0.9},
        {2.8, 0.22, 0.06, turn = 0.28, span = 0.9},
        {4.5, 0.20, -0.08, turn = 0.26, heel = 0.24, span = 0.9},
        {6.8, 0.22, 0.06, turn = 0.28, span = 0.9},
    },
    arms = {{0.5, halo}, {2.5, Arms.side}, {4.5, waist}, {6.5, Arms.sideHigh}},
    move = function(p, beat)
        local side = rock(beat, 8, 6.0)
        local arch = between(beat, 0.8, 3.0, 8, 0.8) + between(beat, 4.8, 7.0, 8, 0.8)
        p.transfer, p.sway = 0.74 * side, 0.13 * side
        p.dip = 0.048 - 0.016 * arch + 0.016 * hit(beat, 0.15)
        p.bow = -0.04 - 0.14 * arch
        p.chest, p.twist, p.lean = -0.18 * side, 0.14 * side, 0.10 * side
        p.pitch, p.yaw, p.roll = 0.06 + 0.12 * arch, 0.18 * side, 0.06 * side
        p.smile, p.brow = 0.38 + 0.10 * arch, 0.16 + 0.08 * arch
    end,
}

-- Slow deep drop into the knees with a rolling spine wave and low sweeping arms.
local deepWave = Routine.new{
    id = 69, label = "Tiefwelle", note = "Langsam tief einsinken, die Wirbelsäule durchrollen und weich wieder aufrichten.",
    form = "low", cue = 4, beats = 8, flow = 0.9, shape = "soft", trail = 0.08,
    steps = {
        {0.5, 0.27, 0.02, turn = 0.36, span = 1.0},
        {3.5, 0.27, 0.02, turn = 0.36, heel = 0.20, span = 1.4},
        {6.5, 0.27, 0.02, turn = 0.36, span = 1.2},
        left = {
            {0.5, 0.27, 0.02, turn = 0.36, span = 1.0},
            {3.5, 0.27, 0.02, turn = 0.36, heel = 0.20, span = 1.4},
            {6.5, 0.27, 0.02, turn = 0.36, span = 1.2},
        },
    },
    arms = {{0.5, drape}, {2.8, waist}, {5.2, veil}, {7.0, Arms.sideLow}, shift = 0},
    move = function(p, beat)
        local drop = between(beat, 1.4, 5.4, 8, 1.4)
        local rise = between(beat, 5.0, 7.6, 8, 1.0)
        local side = sway(beat, 4, 0.4)
        p.transfer, p.sway = 0.54 * side, 0.10 * side
        p.dip = 0.050 + 0.094 * drop
        p.push = 0.036 * drop - 0.022 * rise
        p.bow = 0.11 * drop - 0.14 * rise
        p.tilt = -0.08 * drop + 0.06 * rise
        p.chest, p.twist, p.lean = -0.14 * side, 0.12 * side, 0.08 * side
        p.pitch = -0.07 * drop + 0.14 * rise
        p.yaw, p.roll = 0.14 * side, 0.05 * side
        p.smile, p.brow, p.squint = 0.34 + 0.10 * rise, 0.14, 0.14
    end,
}

-- Poised balance on raised heels with alternating high reaches and narrow runway steps.
local tipToe = Routine.new{
    id = 70, label = "Spitzenstand", note = "Auf den Spitzen schmale Schritte setzen und die Arme im Wechsel hochführen.",
    form = "high", cue = 4, beats = 8, flow = 0.85, shape = "open", trail = 0.07,
    steps = {
        {0.5, 0.16, 0.06, turn = 0.24, heel = 0.34, span = 0.9},
        {2.5, 0.20, -0.04, turn = 0.28, heel = 0.30, span = 0.9},
        {4.5, 0.16, 0.06, turn = 0.24, heel = 0.34, span = 0.9},
        {6.5, 0.20, -0.04, turn = 0.28, heel = 0.20, span = 0.9},
    },
    arms = {{0.5, Arms.sideHigh}, {2.5, Arms.high}, {4.5, halo}, {6.5, Arms.side}, shift = 2},
    move = function(p, beat)
        local side = rock(beat, 8, 6.2)
        p.transfer, p.sway = 0.68 * side, 0.12 * side
        p.dip = 0.030 + 0.016 * hit(beat, 0.1)
        p.bow = -0.08 - 0.06 * hit(beat, 0.2)
        p.chest, p.twist, p.lean = -0.18 * side, 0.14 * side, 0.09 * side
        p.pitch, p.yaw, p.roll = 0.10, 0.18 * side, 0.06 * side
        p.smile, p.brow = 0.42, 0.18 + 0.08 * hit(beat, 0.15)
    end,
}

-- Asymmetric silk-veil arm sweeps crossing smoothly in front of the chest and opening wide to the sides.
local veilSweep = Routine.new{
    id = 71, label = "Schleierzug", note = "Weiche Armzüge vor der Brust kreuzen lassen und weit zur Seite öffnen.",
    form = "open", cue = 4, beats = 8, flow = 0.9, shape = "soft", trail = 0.08,
    steps = {
        {0.6, 0.22, 0.03, turn = 0.28, span = 0.9},
        {3.0, 0.22, 0.03, turn = 0.28, heel = 0.26, span = 1.0},
        {5.4, 0.22, 0.03, turn = 0.28, span = 0.9},
    },
    arms = {
        {0.5, veil}, {2.5, Arms.side}, {4.5, Arms.sideHigh}, {6.5, drape},
        shift = 3,
    },
    move = function(p, beat)
        local side = sway(beat, 8, 0.5)
        local open = between(beat, 2.5, 5.5, 8, 1.0)
        p.transfer, p.sway = 0.66 * side, 0.12 * side
        p.dip = 0.048 + 0.018 * hit(beat, 0.2) - 0.012 * open
        p.bow = 0.02 - 0.10 * open
        p.chest, p.twist, p.lean = -0.20 * sway(beat, 4, 0.3), 0.14 * side, 0.09 * side
        p.pitch, p.yaw, p.roll = 0.04 + 0.08 * open, 0.22 * sway(beat, 8, 1.0), 0.06 * side
        p.smile, p.brow = 0.38, 0.16
    end,
}

-- Sharp teasing hip-pop to each side with bent waist, alternating heel lift and chin tilt.
local sidePop = Routine.new{
    id = 72, label = "Seitenknick", note = "Akzentuierter Hüftknick zu jeder Seite mit gehobener Ferse und schrägem Blick.",
    form = "open", cue = 2, beats = 4, flow = 0.75, shape = "flat", trail = 0.05,
    steps = {
        {0.5, 0.26, 0.01, turn = 0.34, span = 0.7},
        {2.0, 0.26, 0.01, turn = 0.34, heel = 0.38, span = 0.75},
    },
    arms = {{0.2, waist}, {1.2, Arms.side}, {2.2, Arms.sideHigh}, {3.2, drape}},
    move = function(p, beat)
        local side = rock(beat, 4, 0.15)
        local pop = hit(beat / 2, 0.1, 1.5)
        p.transfer, p.sway = 1.02 * side, 0.18 * side
        p.dip = 0.054 + 0.020 * pop
        p.bow = -0.02 - 0.05 * pop
        p.chest, p.twist, p.lean = -0.24 * side, 0.16 * side, 0.15 * side
        p.pitch, p.yaw, p.roll = 0.05, 0.24 * side, 0.10 * side
        p.smile, p.brow, p.squint = 0.40, 0.18 - 0.08 * pop, 0.14
    end,
}

-- Grand burlesque finale: slow wide step, deep dramatic back-arch with both arms framing high in the spotlight.
local finaleSway = Rhythm.curve(8, {0.1, -0.78, 1.4, 0.80, 2.7, -0.80, 3.6, 0.78, 4.6, 0, 6.4, 0, 7.6, -0.65})
local finalePose = Routine.new{
    id = 73, label = "Schlusspose", note = "Breiter Schritt, tiefer Bogen im Rücken und beide Arme weit oben im Scheinwerferlicht.",
    form = "high", cue = 4, beats = 8, flow = 0.9, shape = "open", trail = 0.07,
    steps = {
        {0.5, 0.28, 0.02, turn = 0.38, span = 0.9},
        {3.2, 0.22, 0.02, turn = 0.30, heel = 0.34, span = 0.9},
        {6.2, 0.22, 0.02, turn = 0.30, span = 0.9},
        left = {
            {1.8, 0.28, 0.02, turn = 0.38, span = 0.9},
            {4.0, 0.22, 0.02, turn = 0.30, heel = 0.34, span = 0.9},
            {6.8, 0.22, 0.02, turn = 0.30, span = 0.9},
        },
    },
    arms = {{0.5, Arms.sideLow}, {2.2, Arms.side}, {3.8, Arms.sideHigh}, {5.4, halo}, {7.2, Arms.sideLow}, shift = 0},
    move = function(p, beat)
        local hold = between(beat, 3.4, 6.2, 8, 1.0)
        local side = finaleSway(beat)
        p.transfer, p.sway = side, 0.11 * side
        p.dip = 0.050 + 0.016 * math.abs(side) - 0.032 * hold
        p.bow = 0.02 - 0.20 * hold
        p.chest, p.twist, p.lean = -0.16 * side, 0.10 * side, 0.08 * side
        p.pitch = 0.02 + 0.20 * hold
        p.yaw, p.roll = 0.16 * side, 0.05 * side
        p.smile, p.brow = 0.46 + 0.18 * hold, 0.18 + 0.14 * hold
    end,
}

return {label = "Rotlicht", tempo = 88, range = {70, 112}, accents = {41, 42},
        velvetStep, fanArms, figureEight, backSway, deepWave, tipToe, veilSweep, sidePop, finalePose}
