local Arms = require("games.linden.character.animation.dances.arms")
local Rhythm = require("games.linden.character.animation.dances.rhythm")
local Routine = require("games.linden.character.animation.dances.routine")
local rock, hit, between = Rhythm.rock, Rhythm.hit, Rhythm.between

-- A catwalk weight shift on the spot: one hip leads, the opposite heel lifts, then the sides swap.
local walk = Routine.new{
    id = 104, form = "open", cue = 2, label = "Laufschritt",
    note = "Gewicht von einer Hüfte zur anderen, die freie Ferse löst sich, der Blick bleibt vorn.",
    beats = 4, flow = 0.60, shape = "soft", trail = 0.04, span = 0.48,
    steps = {
        {0.55, 0.18, 0.04, turn = 0.22, span = 0.70}, {2.55, 0.18, 0.04, turn = 0.20, heel = 0.28, span = 0.70},
    },
    arms = {{0.1, Arms.sideLow}, {1.1, Arms.side}, {2.1, Arms.sideLow}, {3.1, Arms.side}, shift = 2},
    move = function(p, beat)
        local side = rock(beat, 4, 0.12)
        p.transfer, p.sway = 0.72 * side, 0.06 * side
        p.dip = 0.032 + 0.018 * hit(beat, 0.10)
        p.bow, p.chest = 0.04, 0.10 * side
        p.lean, p.twist = 0.08 * side, 0.06 * side
        p.pitch = 0.05 - 0.04 * hit(beat, 0.16)
        p.yaw, p.roll = 0.12 * side, 0.04 * side
        p.smile, p.brow = 0.40, 0.16 + 0.12 * side - 0.10 * hit(beat, 0.12)
    end,
}

-- Knees pulse in a narrow squat, the hips stay centred, the hands hover at the thighs.
local squat = Routine.new{
    id = 105, form = "low", cue = 2, label = "Kniegang",
    note = "Eng in den Knien federn, die Hüfte bleibt in der Mitte, die Hände an den Oberschenkeln.",
    beats = 4, flow = 0.55, shape = "flat", trail = 0.05, span = 0.50,
    steps = {
        {0.55, 0.22, 0.01, turn = 0.28, span = 0.75}, {2.55, 0.22, 0.01, turn = 0.26, heel = 0.30, span = 0.75},
    },
    arms = {{0.1, Arms.sideLow}, {1.2, Arms.low}, {2.1, Arms.sideLow}, {3.2, Arms.low}, shift = 0},
    move = function(p, beat)
        local side, sink = rock(beat, 4, 0.20), hit(beat, 0.08)
        local pop = hit(beat, 0.24)
        p.transfer, p.sway = 0.36 * side, 0.05 * side
        p.dip = 0.068 + 0.038 * sink
        p.bow, p.chest = 0.12 + 0.08 * sink, 0.12 * pop - 0.12 * sink
        p.lean, p.twist = 0.06 * side, 0.08 * side
        p.pitch = 0.02 - 0.08 * sink + 0.05 * pop
        p.yaw, p.roll = 0.10 * side, 0.04 * side
        p.smile, p.brow, p.squint = 0.38, 0.12 + 0.14 * pop, 0.12 * sink
    end,
}

-- The figure rises out of the knees, both arms climb, and the chest opens to the lights.
local rise = Routine.new{
    id = 106, form = "high", cue = 4, label = "Aufrichten",
    note = "Aus den Knien hoch, beide Arme steigen, die Brust öffnet sich zum Licht.",
    beats = 8, flow = 0.75, shape = "open", trail = 0.06, span = 0.56, release = 0.47,
    steps = {
        {0.8, 0.22, 0.02, turn = 0.26, span = 0.85}, {4.8, 0.22, 0.02, turn = 0.24, heel = 0.16, span = 0.85},
        left = {{2.8, 0.22, 0.00, turn = 0.24, heel = 0.14, span = 0.85}, {6.8, 0.22, 0.00, turn = 0.26, span = 0.85}},
    },
    arms = {
        {0.2, Arms.sideLow}, {1.5, Arms.side}, {3.0, Arms.sideHigh}, {4.6, Arms.high}, {6.2, Arms.sideHigh}, {7.6, Arms.side},
        shift = 0,
    },
    move = function(p, beat)
        local side = rock(beat, 8, 0.30)
        local up = between(beat, 2.4, 7.2, 8, 1.0)
        p.transfer, p.sway = 0.52 * side * (1 - 0.35 * up), 0.06 * side
        p.dip = 0.052 - 0.028 * up
        p.bow, p.chest = 0.08 - 0.12 * up, 0.22 * up
        p.lean, p.twist = 0.06 * side, 0.06 * side
        p.pitch = 0.04 + 0.12 * up
        p.yaw, p.roll = 0.10 * side, 0.03 * side
        p.smile, p.brow = 0.46 + 0.10 * up, 0.14 + 0.18 * up - 0.10 * hit(beat, 0.12)
    end,
}

-- A slow turn on the spot: the look sweeps, the free heel lifts, the arms stay open.
local turn = Routine.new{
    id = 107, form = "open", cue = 4, label = "Drehstand",
    note = "Langsam auf der Stelle drehen, der Blick streicht, die freie Ferse löst sich.",
    beats = 8, flow = 0.65, shape = "soft", trail = 0.05, span = 0.50,
    steps = {
        {0.8, 0.20, 0.03, turn = 0.24, span = 0.85}, {4.8, 0.20, 0.03, turn = 0.22, heel = 0.18, span = 0.85},
        left = {{2.8, 0.20, 0.01, turn = 0.22, heel = 0.16, span = 0.85}, {6.8, 0.20, 0.01, turn = 0.24, span = 0.85}},
    },
    arms = {{0.2, Arms.side}, {2.2, Arms.sideHigh}, {4.2, Arms.side}, {6.2, Arms.sideHigh}, shift = 4},
    move = function(p, beat)
        local side = rock(beat, 8, 0.25)
        p.transfer, p.sway = 0.58 * side, 0.06 * side
        p.dip = 0.034 + 0.012 * hit(beat, 0.10)
        p.bow, p.chest = 0.03, 0.08 * side
        p.lean, p.twist = 0.08 * side, 0.14 * side
        p.pitch = 0.05
        p.yaw, p.roll = 0.32 * side, 0.04 * side
        p.smile, p.brow = 0.42, 0.16 + 0.12 * side - 0.10 * hit(beat, 0.12)
    end,
}

-- The hips swing like a pendulum, each beat a tap of the free heel.
local swing = Routine.new{
    id = 108, form = "open", cue = 2, label = "Pendel",
    note = "Die Hüfte pendelt weit, auf jeden Schlag tippt die freie Ferse.",
    beats = 4, flow = 0.60, shape = "soft", trail = 0.04, span = 0.48,
    steps = {
        {0.55, 0.20, 0.03, turn = 0.24, span = 0.70}, {2.55, 0.20, 0.03, turn = 0.22, heel = 0.30, span = 0.70},
    },
    arms = {{0.1, Arms.sideLow}, {1.1, Arms.side}, {2.1, Arms.sideLow}, {3.1, Arms.side}, shift = 2},
    move = function(p, beat)
        local side = rock(beat, 4, 0.10)
        p.transfer, p.sway = 0.80 * side, 0.08 * side
        p.dip = 0.036 + 0.020 * hit(beat, 0.10)
        p.bow, p.chest = 0.04, 0.10 * side
        p.lean, p.twist = 0.10 * side, 0.08 * side
        p.pitch = 0.04 - 0.04 * hit(beat, 0.16)
        p.yaw, p.roll = 0.14 * side, 0.05 * side
        p.smile, p.brow = 0.40, 0.16 + 0.12 * side - 0.10 * hit(beat, 0.12)
    end,
}

-- One hip and the matching shoulder offer the side, then the other takes the light.
local display = Routine.new{
    id = 109, form = "open", cue = 4, label = "Auslage",
    note = "Eine Hüfte und die Schulter dazu bieten die Seite an, dann übernimmt die andere.",
    beats = 8, flow = 0.70, shape = "open", trail = 0.06, span = 0.52, release = 0.47,
    steps = {
        {0.8, 0.24, 0.02, turn = 0.28, span = 0.85}, {4.8, 0.24, 0.02, turn = 0.26, heel = 0.18, span = 0.85},
        left = {{2.8, 0.24, 0.00, turn = 0.26, heel = 0.16, span = 0.85}, {6.8, 0.24, 0.00, turn = 0.28, span = 0.85}},
    },
    arms = {
        {0.2, Arms.sideLow}, {1.6, Arms.side}, {3.2, Arms.sideHigh}, {4.2, Arms.sideLow}, {5.6, Arms.side}, {7.2, Arms.sideHigh},
        left = {{0.2, Arms.side}, {1.6, Arms.sideHigh}, {3.2, Arms.side}, {4.2, Arms.sideLow}, {5.6, Arms.sideHigh}, {7.2, Arms.side}},
    },
    move = function(p, beat)
        local side = rock(beat, 8, 0.20)
        local offer = between(beat, 0.5, 3.4, 8, 0.8) - between(beat, 4.5, 7.4, 8, 0.8)
        p.transfer, p.sway = 0.70 * side, 0.08 * side
        p.chest = 0.14 * math.abs(offer)
        p.bow, p.dip = -0.02 * math.abs(offer), 0.038 + 0.014 * hit(beat, 0.10)
        p.lean, p.twist = 0.14 * side, 0.10 * side
        p.pitch = 0.05 + 0.06 * math.abs(offer)
        p.yaw, p.roll = 0.18 * side + 0.08 * offer, 0.04 * side
        p.smile, p.brow = 0.48, 0.18 + 0.12 * math.abs(offer) - 0.10 * hit(beat, 0.12)
    end,
}

local crossHigh = {"upperarm_r", -0.05, -0.06, 0.34, fingers = {-0.75, 0.22, 0.62}, palm = {-0.30, -0.45, -0.85}, elbow = {0.8, -0.8, -0.1},
                   wide = {0, -0.03, 0.40, 1}}
local crossLow = {"upperarm_r", -0.05, -0.23, 0.32, fingers = {-0.75, 0.16, 0.62}, palm = {-0.30, -0.45, -0.85}, elbow = {0.8, -0.8, -0.1},
                  wide = {0, -0.20, 0.39, 1}}

-- The arms cross and open on the beat while the weight stays in a narrow stance.
local cross = Routine.new{
    id = 110, form = "open", cue = 2, label = "Überkreuz",
    note = "Die Arme kreuzen und öffnen sich im Takt, das Gewicht bleibt in einem engen Stand.",
    beats = 4, flow = 0.55, shape = "flat", trail = 0.04, span = 0.48,
    steps = {
        {0.55, 0.18, 0.02, turn = 0.20, span = 0.70}, {2.55, 0.18, 0.02, turn = 0.18, heel = 0.24, span = 0.70},
    },
    arms = {{0.1, crossLow}, {1.1, Arms.side}, {2.1, crossHigh}, {3.1, Arms.side}, shift = 2},
    move = function(p, beat)
        local side, shut = rock(beat, 4, 0.15), hit(beat, 0.20)
        p.transfer, p.sway = 0.52 * side, 0.05 * side
        p.dip = 0.034 + 0.016 * hit(beat, 0.10)
        p.bow, p.chest = 0.06, -0.16 * shut
        p.lean, p.twist = 0.06 * side, 0.12 * side
        p.pitch = 0.03 - 0.05 * shut
        p.yaw, p.roll = 0.10 * side, 0.04 * side
        p.smile, p.brow = 0.36, 0.14 + 0.12 * shut - 0.08 * hit(beat, 0.12)
    end,
}

return {label = "Laufsteg", tempo = 96, range = {88, 112}, accents = {41, 43}, walk, squat, rise, turn, swing, display, cross}
