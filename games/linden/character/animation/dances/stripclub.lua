local Arms = require("games.linden.character.animation.dances.arms")
local Rhythm = require("games.linden.character.animation.dances.rhythm")
local Routine = require("games.linden.character.animation.dances.routine")
local sway, rock, hit, between = Rhythm.sway, Rhythm.rock, Rhythm.hit, Rhythm.between

-- Shared sensual hand goals kept clear of the torso and head on both rigs and all builds.
local hipFrame = {"upperarm_r", 0.30, -0.34, 0.14, fingers = {0.32, -0.88, 0.34}, palm = {-0.88, -0.18, 0.42}, elbow = {0.5, 0.1, -0.9},
                  wide = {0.36, -0.32, 0.18, 0.8}}
local lowSweep = {"upperarm_r", 0.38, -0.36, 0.18, fingers = {0.65, -0.68, 0.32}, palm = {-0.55, -0.55, 0.62}, elbow = {0.4, 0.1, -0.9},
                  wide = {0.42, -0.34, 0.20, 0.8}}
local chestSweep = {"upperarm_r", 0.24, -0.06, 0.32, fingers = {-0.18, 0.32, 0.92}, palm = {-0.86, -0.25, -0.44}, elbow = {0.65, -0.85, -0.2},
                    wide = {0.28, -0.04, 0.36, 0.9}}
local crown = {"upperarm_r", 0.22, 0.44, 0.14, fingers = {-0.32, 0.92, 0.22}, palm = {-0.45, -0.28, 0.85}, elbow = {0.9, -0.25, 0.1}, raise = 0.26}
local tease = {"upperarm_r", 0.18, 0.08, 0.34, fingers = {-0.28, 0.56, 0.78}, palm = {-0.84, -0.20, -0.50}, elbow = {0.7, -0.8, -0.2},
               wide = {0.22, 0.10, 0.38, 0.9}, raise = 0.08}

-- Wide stance with slow circular hip rolls and alternating heel lifts while the arms trace soft side arcs.
local hipRoll = Routine.new{
    id = 54, label = "Hüftrolle", note = "Breiter Stand, langsame runde Hüftkreise und weiche Armbögen seitlich am Körper.",
    form = "open", cue = 4, beats = 4, flow = 0.85, shape = "soft", trail = 0.07,
    steps = {
        {0.5, 0.26, 0.02, turn = 0.32, span = 0.9},
        {2.0, 0.26, 0.02, turn = 0.30, heel = 0.32, span = 1.0},
    },
    arms = {{0, hipFrame}, {1.2, Arms.sideLow}, {2.4, Arms.side}, {3.4, lowSweep}},
    move = function(p, beat)
        local side = rock(beat, 4, 0.1)
        local roll = sway(beat, 4, 1.1)
        p.transfer, p.sway = 0.92 * side, 0.16 * side
        p.push, p.tilt = 0.045 * roll, -0.05 * roll
        p.twist, p.chest = 0.16 * roll, -0.20 * sway(beat, 4, 0.3)
        p.dip, p.bow = 0.055 + 0.022 * hit(beat, 0.2), 0.02 - 0.06 * roll
        p.lean = 0.12 * side
        p.pitch, p.yaw, p.roll = 0.04 - 0.05 * roll, 0.18 * side, 0.06 * side
        p.smile, p.brow, p.squint = 0.34, 0.14 - 0.06 * hit(beat, 0.1), 0.14
    end,
}

-- A smooth body wave rippling from chest to hips and back up into a reclined arch as both arms sweep open.
local silkWave = Routine.new{
    id = 55, label = "Seidenwelle", note = "Fließende Brust- und Hüftwelle mit zurückgelehntem Oberkörper und weit öffnenden Armen.",
    form = "open", cue = 4, beats = 8, flow = 0.9, shape = "soft", trail = 0.08,
    steps = {
        {0.5, 0.22, 0.03, turn = 0.26, span = 1.0},
        {3.5, 0.22, 0.03, turn = 0.26, heel = 0.24, span = 1.4},
        {6.2, 0.22, 0.03, turn = 0.26, span = 1.2},
        left = {
            {0.5, 0.22, -0.02, turn = 0.26, span = 1.0},
            {4.5, 0.22, -0.02, turn = 0.26, heel = 0.24, span = 1.4},
            {7.2, 0.22, -0.02, turn = 0.26, span = 1.2},
        },
    },
    arms = {
        {0.5, lowSweep}, {2.4, chestSweep}, {4.4, Arms.sideHigh}, {6.4, Arms.side},
        shift = 0,
    },
    move = function(p, beat)
        local sink = between(beat, 1.0, 4.2, 8, 1.4)
        local arch = between(beat, 4.2, 7.2, 8, 1.2)
        local side = sway(beat, 8, 0.6)
        p.transfer, p.sway = 0.55 * side, 0.10 * side
        p.dip = 0.042 + 0.068 * sink - 0.018 * arch
        p.push = 0.042 * sink - 0.026 * arch
        p.tilt = -0.08 * sink + 0.07 * arch
        p.bow = 0.11 * sink - 0.16 * arch
        p.chest = -0.14 * side - 0.10 * arch
        p.twist, p.lean = 0.12 * side, 0.08 * side
        p.pitch = -0.08 * sink + 0.16 * arch
        p.yaw, p.roll = 0.18 * side, 0.06 * side - 0.06 * arch
        p.smile, p.brow, p.squint = 0.36 + 0.12 * arch, 0.16 + 0.10 * arch, 0.10
    end,
}

-- High arms framing above the shoulders with a slow club head toss and alternating ball-of-foot weight shifts.
local hairToss = Routine.new{
    id = 56, label = "Nackenwurf", note = "Beide Hände hoch über die Schultern, Kopf im Takt zurückwerfen und Gewicht auf die Ballen verlagern.",
    form = "high", cue = 4, beats = 8, flow = 0.85, shape = "open", trail = 0.07,
    steps = {
        {0.5, 0.24, 0.02, turn = 0.28, span = 0.9},
        {2.5, 0.24, 0.02, turn = 0.28, heel = 0.36, span = 1.0},
        {4.5, 0.24, 0.02, turn = 0.28, span = 0.9},
        {6.5, 0.24, 0.02, turn = 0.28, heel = 0.36, span = 1.0},
    },
    arms = {
        {0.5, Arms.sideHigh}, {2.2, crown}, {4.2, Arms.sideHigh}, {6.2, Arms.high},
        shift = 2,
    },
    move = function(p, beat)
        local side = rock(beat, 4, 0.2)
        local toss = between(beat, 1.8, 3.6, 8, 0.8) + between(beat, 5.8, 7.6, 8, 0.8)
        p.transfer, p.sway = 0.78 * side, 0.12 * side
        p.dip = 0.048 + 0.022 * hit(beat, 0.2) - 0.018 * toss
        p.bow = -0.04 - 0.14 * toss
        p.chest, p.twist = -0.18 * side, 0.14 * side
        p.lean = 0.10 * side
        p.pitch = 0.04 + 0.20 * toss
        p.yaw, p.roll = 0.22 * side, 0.10 * side + 0.08 * toss * side
        p.smile, p.brow = 0.40 + 0.14 * toss, 0.18 + 0.12 * toss
    end,
}

-- Deep low club squat-bounce: drops into a wide turned-out stance, pulses twice with hip sway, then rises smoothly.
local lowBounce = Routine.new{
    id = 57, label = "Tiefschwung", note = "Tief in den Knien wippen, Hüften im Takt kreisen lassen und langsam wieder aufsteigen.",
    form = "low", cue = 4, beats = 8, flow = 0.8, shape = "soft", trail = 0.06,
    steps = {
        {0.6, 0.28, 0.02, turn = 0.38, span = 0.9},
        {3.0, 0.28, 0.02, turn = 0.38, heel = 0.22, span = 1.2},
        {5.2, 0.28, 0.02, turn = 0.38, heel = 0.22, span = 1.0},
        {7.0, 0.28, 0.02, turn = 0.36, span = 1.0},
        left = {
            {0.6, 0.28, 0.02, turn = 0.38, span = 0.9},
            {3.0, 0.28, 0.02, turn = 0.38, heel = 0.22, span = 1.2},
            {5.2, 0.28, 0.02, turn = 0.38, heel = 0.22, span = 1.0},
            {7.0, 0.28, 0.02, turn = 0.36, span = 1.0},
        },
    },
    arms = {
        {0.6, Arms.sideLow}, {2.6, hipFrame}, {4.6, lowSweep}, {6.8, Arms.side},
        shift = 0,
    },
    move = function(p, beat)
        local drop = between(beat, 1.6, 6.2, 8, 1.3)
        local pulse = drop * hit(beat, 0.15)
        local side = sway(beat, 4, 0.4)
        p.transfer, p.sway = 0.62 * side, 0.12 * side
        p.dip = 0.055 + 0.088 * drop + 0.022 * pulse
        p.bow = 0.10 * drop + 0.03 * pulse
        p.tilt = -0.08 * drop
        p.chest, p.twist = -0.16 * side, 0.14 * side
        p.lean = 0.08 * side
        p.pitch, p.yaw, p.roll = -0.04 * drop + 0.06 * (1 - drop), 0.14 * side, 0.05 * side
        p.smile, p.brow, p.squint = 0.32, 0.12 + 0.08 * pulse, 0.14
    end,
}

-- Confident catwalk strut on the spot: forward-and-back runway steps with sharp hip pops and a spotlight pose hold.
local catwalk = Routine.new{
    id = 58, label = "Laufsteg", note = "Selbstbewusste Schritte auf der Stelle mit markantem Hüftknick und kurzem Posenhalt.",
    form = "open", cue = 4, beats = 8, flow = 0.75, shape = "flat", trail = 0.05,
    steps = {
        {0.5, 0.14, 0.14, turn = 0.24, heel = 0.10, lift = 0.05, span = 0.7},
        {2.2, 0.22, -0.06, turn = 0.30, heel = 0.24, lift = 0.05, span = 0.75},
        {3.5, 0.20, 0.02, turn = 0.26, lift = 0.05, span = 0.7},
    },
    arms = {
        {0.5, hipFrame}, {2.2, Arms.side}, {4.0, Arms.sideHigh}, {6.2, Arms.sideLow},
    },
    move = function(p, beat)
        local side = rock(beat, 8, 6.0)
        local hold = between(beat, 2.4, 3.6, 8, 0.5) + between(beat, 6.4, 7.6, 8, 0.5)
        p.transfer, p.sway = 0.78 * side, 0.14 * side
        p.dip = 0.044 + 0.018 * hit(beat, 0.1) - 0.014 * hold
        p.bow = -0.02 - 0.08 * hold
        p.chest, p.twist = -0.22 * side, 0.18 * side
        p.lean = 0.11 * side
        p.pitch, p.yaw, p.roll = 0.06 + 0.06 * hold, 0.22 * side, 0.07 * side
        p.smile, p.brow = 0.42 + 0.12 * hold, 0.16 + 0.08 * hold
    end,
}

-- Teasing shoulder isolation and beckoning arm weave with subtle alternating heel lifts.
local shoulderTease = Routine.new{
    id = 59, label = "Schulterspiel", note = "Abwechselndes Schulterrollen und lockende Handbewegung vor dem Oberkörper.",
    form = "open", cue = 2, beats = 4, flow = 0.85, shape = "soft", trail = 0.07,
    steps = {
        {0.5, 0.20, 0.02, turn = 0.24, span = 0.8},
        {2.0, 0.20, 0.02, turn = 0.24, heel = 0.26, span = 0.9},
    },
    arms = {
        {0.2, tease}, {1.2, chestSweep}, {2.2, Arms.side}, {3.2, lowSweep},
    },
    move = function(p, beat)
        local side = sway(beat, 4, 0.15)
        local shimmy = sway(beat, 2, 0.2)
        p.transfer, p.sway = 0.64 * side, 0.10 * side
        p.dip = 0.044 + 0.018 * hit(beat, 0.1)
        p.bow = 0.03 - 0.04 * hit(beat, 0.3)
        p.chest = 0.22 * shimmy - 0.10 * side
        p.twist, p.lean = -0.10 * side, 0.09 * shimmy
        p.pitch, p.yaw, p.roll = 0.04, -0.16 * side, 0.09 * shimmy
        p.smile, p.brow, p.squint = 0.38, 0.18 + 0.08 * hit(beat, 0.2), 0.16
    end,
}

-- Show-stopping spotlight pose: wide lunge with both arms sweeping overhead into an arched finale hold.
local poseSway = Rhythm.curve(8, {0.1, -0.78, 1.6, 0.80, 3.0, -0.80, 3.8, 0.72, 4.8, 0, 6.4, 0, 7.6, -0.60})
local stagePose = Routine.new{
    id = 60, label = "Bühnenpose", note = "Weiter Ausfallschritt, beide Arme hoch ins Licht strecken und die Pose auf den Spitzen halten.",
    form = "high", cue = 4, beats = 8, flow = 0.85, shape = "open", trail = 0.06,
    steps = {
        {0.5, 0.30, 0.02, turn = 0.40, span = 0.8},
        {3.4, 0.18, 0.02, turn = 0.26, span = 0.8},
        {5.0, 0.18, 0.02, turn = 0.26, heel = 0.36, span = 0.7},
        {6.2, 0.18, 0.02, turn = 0.26, span = 0.7},
        left = {
            {2.0, 0.30, 0.02, turn = 0.40, span = 0.8},
            {4.2, 0.18, 0.02, turn = 0.26, span = 0.8},
            {5.0, 0.18, 0.02, turn = 0.26, heel = 0.36, span = 0.7},
            {6.2, 0.18, 0.02, turn = 0.26, span = 0.7},
        },
    },
    arms = {
        {0.5, Arms.side}, {2.2, Arms.sideHigh}, {3.8, Arms.high}, {5.8, crown}, {7.2, Arms.side},
        shift = 0,
    },
    move = function(p, beat)
        local pose = between(beat, 4.2, 6.4, 8, 0.9)
        local side = poseSway(beat)
        p.transfer, p.sway = side, 0.10 * side
        p.dip = 0.052 + 0.018 * math.abs(side) - 0.036 * pose
        p.bow = 0.04 - 0.18 * pose
        p.chest, p.twist = -0.16 * side, 0.10 * side
        p.lean = 0.08 * side
        p.pitch = 0.02 + 0.18 * pose
        p.yaw, p.roll = 0.16 * side, 0.05 * side
        p.smile, p.brow = 0.44 + 0.18 * pose, 0.18 + 0.14 * pose
    end,
}

-- Slow seductive framing pose: side steps on raised heels while alternating high and low arm arcs frame the torso.
local mirrorPose = Routine.new{
    id = 63, label = "Spiegelpose", note = "Langsame Seitschritte auf den Ballen, die Arme rahmen im Wechsel hoch und tief.",
    form = "open", cue = 4, beats = 8, flow = 0.85, shape = "soft", trail = 0.07,
    steps = {
        {0.5, 0.24, 0.02, turn = 0.30, heel = 0.16, span = 0.9},
        {2.5, 0.16, -0.04, turn = 0.24, heel = 0.28, span = 0.9},
        {4.5, 0.24, 0.02, turn = 0.30, span = 0.9},
        {6.5, 0.16, 0.04, turn = 0.24, heel = 0.24, span = 0.9},
    },
    arms = {
        {0.5, crown}, {2.5, Arms.side}, {4.5, hipFrame}, {6.5, Arms.sideHigh},
    },
    move = function(p, beat)
        local side = rock(beat, 8, 2.0)
        local turn = sway(beat, 4, 0.4)
        p.transfer, p.sway = 0.72 * side, 0.14 * side
        p.dip = 0.046 + 0.018 * hit(beat, 0.15)
        p.bow = -0.04 - 0.06 * math.abs(turn)
        p.chest, p.twist = -0.22 * turn, 0.16 * side
        p.lean = 0.10 * side
        p.pitch, p.yaw, p.roll = 0.06, 0.24 * turn, 0.08 * side
        p.smile, p.brow = 0.40, 0.16 + 0.08 * hit(beat, 0.1)
    end,
}

-- Deep sensual knee bend with rolling pelvis and arched chest, rising smoothly onto the balls of the feet.
local kneeArch = Routine.new{
    id = 64, label = "Kniebogen", note = "Tief in die Knie gehen, den Oberkörper aufspannen und weich auf die Ballen aufsteigen.",
    form = "low", cue = 4, beats = 8, flow = 0.85, shape = "soft", trail = 0.07,
    steps = {
        {0.5, 0.26, 0.02, turn = 0.34, span = 0.9},
        {3.2, 0.26, 0.02, turn = 0.34, heel = 0.24, span = 1.2},
        {5.8, 0.26, 0.02, turn = 0.34, heel = 0.32, span = 1.2},
        {7.4, 0.26, 0.02, turn = 0.34, span = 0.9},
        left = {
            {0.5, 0.26, 0.02, turn = 0.34, span = 0.9},
            {3.2, 0.26, 0.02, turn = 0.34, heel = 0.24, span = 1.2},
            {5.8, 0.26, 0.02, turn = 0.34, heel = 0.32, span = 1.2},
            {7.4, 0.26, 0.02, turn = 0.34, span = 0.9},
        },
    },
    arms = {
        {0.5, lowSweep}, {2.8, hipFrame}, {5.4, Arms.sideHigh}, {7.2, Arms.sideLow},
        shift = 0,
    },
    move = function(p, beat)
        local low = between(beat, 1.4, 4.8, 8, 1.2)
        local lift = between(beat, 4.8, 7.2, 8, 1.0)
        local side = sway(beat, 4, 0.3)
        p.transfer, p.sway = 0.56 * side, 0.11 * side
        p.dip = 0.048 + 0.092 * low - 0.024 * lift
        p.bow = 0.09 * low - 0.16 * lift
        p.tilt = -0.07 * low + 0.06 * lift
        p.chest, p.twist = -0.14 * side, 0.12 * side
        p.lean = 0.08 * side
        p.pitch = -0.06 * low + 0.16 * lift
        p.yaw, p.roll = 0.16 * side, 0.06 * side
        p.smile, p.brow = 0.36 + 0.12 * lift, 0.14 + 0.10 * lift
    end,
}

return {label = "Stripclub", tempo = 96, range = {76, 124}, accents = {41, 42},
        hipRoll, silkWave, hairToss, lowBounce, catwalk, shoulderTease, stagePose, mirrorPose, kneeArch}
