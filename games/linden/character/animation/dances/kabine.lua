local Arms = require("games.linden.character.animation.dances.arms")
local Rhythm = require("games.linden.character.animation.dances.rhythm")
local Routine = require("games.linden.character.animation.dances.routine")
local rock, hit, between = Rhythm.rock, Rhythm.hit, Rhythm.between

local hip = {"upperarm_r", 0.30, -0.26, 0.10, fingers = {0.58, -0.68, 0.45}, palm = {-0.42, -0.50, 0.75},
             elbow = {0.32, 0.08, -0.92}}
local trail = {"upperarm_r", 0.32, -0.30, 0.06, fingers = {0.62, -0.72, 0.28}, palm = {-0.45, -0.35, 0.82},
               elbow = {0.28, 0.12, -0.95}}

-- Lean in toward a seated guest, hold, then ease back and offer the other hip.
local lean = Routine.new{
    id = 127, form = "low", cue = 4, label = "Zuneigen",
    note = "Nach vorn lehnen, halten, zurückkommen, die andere Hüfte anbieten. Geht auch allein.",
    beats = 8, flow = 0.70, shape = "soft", trail = 0.05, span = 0.52,
    steps = {
        {0.8, 0.20, 0.04, turn = 0.22, span = 0.85}, {4.8, 0.20, 0.04, turn = 0.20, heel = 0.16, span = 0.85},
        left = {{2.8, 0.20, 0.02, turn = 0.20, heel = 0.14, span = 0.85}, {6.8, 0.20, 0.02, turn = 0.22, span = 0.85}},
    },
    arms = {
        {0.2, hip}, {2.4, Arms.sideLow}, {4.2, hip}, {6.4, Arms.sideLow},
        left = {{0.2, Arms.sideLow}, {4.2, hip}, {6.4, Arms.side}},
    },
    move = function(p, beat)
        local side = rock(beat, 8, 0.25)
        local inw = between(beat, 0.8, 3.6, 8, 0.8) + between(beat, 4.8, 7.6, 8, 0.8)
        p.transfer, p.sway = 0.48 * side, 0.05 * side
        p.dip = 0.046 + 0.018 * inw
        p.bow, p.chest = 0.08 + 0.14 * inw, -0.08 * inw
        p.lean, p.twist = 0.06 * side, 0.08 * side
        p.pitch = 0.02 - 0.10 * inw
        p.yaw, p.roll = 0.10 * side, 0.03 * side
        p.smile, p.brow = 0.44, 0.16 + 0.12 * inw - 0.10 * hit(beat, 0.12)
    end,
}

-- A slow hip rock on a narrow stance, almost on the spot, for practice in a small room.
local rockh = Routine.new{
    id = 128, form = "low", cue = 2, label = "Wiegen",
    note = "Langsames Hüftwiegen auf engem Stand, fast auf der Stelle. Zum Üben im kleinen Raum.",
    beats = 4, flow = 0.60, shape = "soft", trail = 0.04, span = 0.48,
    steps = {
        {0.55, 0.18, 0.03, turn = 0.20, span = 0.70}, {2.55, 0.18, 0.03, turn = 0.18, heel = 0.22, span = 0.70},
    },
    arms = {{0.1, hip}, {1.1, Arms.sideLow}, {2.1, hip}, {3.1, Arms.sideLow}, shift = 2},
    move = function(p, beat)
        local side = rock(beat, 4, 0.15)
        p.transfer, p.sway = 0.56 * side, 0.08 * side
        p.dip = 0.044 + 0.020 * hit(beat, 0.10)
        p.bow, p.chest = 0.08, 0.06 * side
        p.lean, p.twist = 0.08 * side, 0.10 * side
        p.pitch = 0.03 - 0.04 * hit(beat, 0.16)
        p.yaw, p.roll = 0.10 * side, 0.04 * side
        p.smile, p.brow = 0.40, 0.16 + 0.12 * side - 0.10 * hit(beat, 0.12)
    end,
}

-- Both hands travel down the sides, as if tracing the figure, then return to the waist.
local along = Routine.new{
    id = 129, form = "open", cue = 4, label = "Entlang",
    note = "Beide Hände fahren die Seiten hinunter, als zögen sie die Figur nach, dann zurück an die Taille.",
    beats = 8, flow = 0.65, shape = "soft", trail = 0.05, span = 0.50,
    steps = {
        {0.8, 0.20, 0.03, turn = 0.22, span = 0.85}, {4.8, 0.20, 0.03, turn = 0.20, heel = 0.16, span = 0.85},
        left = {{2.8, 0.20, 0.01, turn = 0.20, heel = 0.14, span = 0.85}, {6.8, 0.20, 0.01, turn = 0.22, span = 0.85}},
    },
    arms = {
        {0.2, Arms.side}, {1.8, trail}, {3.6, hip}, {5.4, Arms.sideLow}, {7.2, Arms.side},
        shift = 0,
    },
    move = function(p, beat)
        local side = rock(beat, 8, 0.28)
        local down = between(beat, 1.2, 4.0, 8, 0.8) + between(beat, 5.2, 7.6, 8, 0.8)
        p.transfer, p.sway = 0.44 * side, 0.05 * side
        p.dip = 0.040 + 0.016 * down
        p.bow, p.chest = 0.06 + 0.08 * down, -0.06 * down
        p.lean, p.twist = 0.06 * side, 0.08 * side
        p.pitch = 0.03 - 0.06 * down
        p.yaw, p.roll = 0.08 * side, 0.03 * side
        p.smile, p.brow = 0.42, 0.14 + 0.14 * down - 0.10 * hit(beat, 0.12)
    end,
}

-- Sink low in a small room, stay there a few beats, then come back up without travelling.
local low = Routine.new{
    id = 130, form = "low", cue = 4, label = "Tieflage",
    note = "Tief gehen, ein paar Schläge halten, wieder hoch. Ohne Weg, nur Knie und Hüfte.",
    beats = 8, flow = 0.70, shape = "flat", trail = 0.05, span = 0.52,
    steps = {
        {0.8, 0.22, 0.02, turn = 0.26, span = 0.85}, {4.8, 0.22, 0.02, turn = 0.24, heel = 0.20, span = 0.85},
        left = {{2.8, 0.22, 0.00, turn = 0.24, heel = 0.18, span = 0.85}, {6.8, 0.22, 0.00, turn = 0.26, span = 0.85}},
    },
    arms = {{0.2, hip}, {2.2, Arms.sideLow}, {4.2, hip}, {6.2, Arms.sideLow}, shift = 0},
    move = function(p, beat)
        local side = rock(beat, 8, 0.30)
        local sink = between(beat, 0.6, 5.4, 8, 0.9)
        p.transfer, p.sway = 0.40 * side, 0.05 * side
        p.dip = 0.048 + 0.036 * sink
        p.bow, p.chest = 0.10 + 0.10 * sink, 0.08 * (1 - sink) - 0.10 * sink
        p.lean, p.twist = 0.06 * side, 0.08 * side
        p.pitch = 0.02 - 0.08 * sink
        p.yaw, p.roll = 0.10 * side, 0.04 * side
        p.smile, p.brow, p.squint = 0.38, 0.14 + 0.14 * sink - 0.08 * hit(beat, 0.12), 0.10 * sink
    end,
}

-- The look drops to whoever sits, holds, then lifts again. Weight barely moves.
local down = Routine.new{
    id = 131, form = "open", cue = 4, label = "Senken",
    note = "Der Blick sinkt zu dem, der sitzt, hält, hebt sich wieder. Das Gewicht bleibt fast stehen.",
    beats = 8, flow = 0.55, shape = "soft", trail = 0.04, span = 0.48,
    steps = {
        {0.7, 0.18, 0.03, turn = 0.20, span = 0.8}, {4.6, 0.18, 0.03, turn = 0.18, heel = 0.16, span = 0.85},
        left = {{2.6, 0.18, 0.01, turn = 0.18, span = 0.8}, {6.6, 0.18, 0.01, turn = 0.20, heel = 0.16, span = 0.85}},
    },
    arms = {
        {0.2, Arms.sideLow}, {2.2, hip}, {4.2, Arms.sideLow}, {6.2, Arms.side},
        left = {{0.2, hip}, {4.2, Arms.sideLow}, {6.2, hip}},
    },
    move = function(p, beat)
        local side = rock(beat, 8, 0.3)
        local look = between(beat, 1.0, 5.0, 8, 0.8)
        p.transfer, p.sway = 0.36 * side, 0.04 * side
        p.dip, p.bow = 0.034 + 0.012 * look, 0.06 + 0.08 * look
        p.chest, p.lean = -0.06 * look, 0.05 * side
        p.twist = 0.06 * side
        p.pitch = 0.04 - 0.16 * look
        p.yaw, p.roll = 0.08 * side, 0.03 * side
        p.smile, p.brow = 0.46, 0.18 + 0.12 * look - 0.10 * hit(beat, 0.12)
    end,
}

-- A small hip circle aimed at one seat, then the other, without leaving the spot.
local close = Routine.new{
    id = 132, form = "low", cue = 4, label = "Nahkreis",
    note = "Kleiner Hüftkreis zu einem Platz, dann zum anderen, ohne den Standort zu wechseln.",
    beats = 8, flow = 0.70, shape = "soft", trail = 0.05, span = 0.52,
    steps = {
        {0.8, 0.20, 0.03, turn = 0.24, span = 0.85}, {4.8, 0.20, 0.03, turn = 0.22, heel = 0.16, span = 0.85},
        left = {{2.8, 0.20, 0.01, turn = 0.22, heel = 0.14, span = 0.85}, {6.8, 0.20, 0.01, turn = 0.24, span = 0.85}},
    },
    arms = {{0.2, hip}, {3.2, Arms.sideLow}, {4.2, hip}, {7.2, Arms.sideLow}, shift = 0},
    move = function(p, beat)
        local around, across = rock(beat, 8, 0.2), rock(beat, 8, 2.2)
        p.transfer, p.sway = 0.50 * around, 0.08 * across
        p.dip = 0.046 + 0.016 * across
        p.bow, p.chest = 0.08 + 0.04 * across, 0.04 * around - 0.06 * across
        p.lean, p.twist = 0.07 * around, 0.10 * across
        p.pitch = 0.02 - 0.05 * across
        p.yaw, p.roll = 0.12 * around, 0.05 * across
        p.smile, p.brow = 0.42, 0.16 + 0.12 * around - 0.10 * hit(beat, 0.12)
    end,
}

-- Rise out of the low work, open the chest, and finish facing the seat.
local up = Routine.new{
    id = 133, form = "open", cue = 4, label = "Empor",
    note = "Aus der Tiefe hochkommen, die Brust öffnen, zum Platz stehen bleiben.",
    beats = 8, flow = 0.75, shape = "open", trail = 0.06, span = 0.54, release = 0.47,
    steps = {
        {0.8, 0.20, 0.03, turn = 0.22, span = 0.85}, {4.8, 0.20, 0.03, turn = 0.20, heel = 0.14, span = 0.85},
        left = {{2.8, 0.20, 0.01, turn = 0.20, heel = 0.12, span = 0.85}, {6.8, 0.20, 0.01, turn = 0.22, span = 0.85}},
    },
    arms = {
        {0.2, hip}, {1.6, Arms.sideLow}, {3.2, Arms.side}, {5.0, Arms.sideHigh}, {6.8, Arms.side},
        shift = 0,
    },
    move = function(p, beat)
        local side = rock(beat, 8, 0.28)
        local rise = between(beat, 2.0, 7.0, 8, 1.0)
        p.transfer, p.sway = 0.42 * side * (1 - 0.25 * rise), 0.05 * side
        p.dip = 0.052 - 0.024 * rise
        p.bow, p.chest = 0.10 - 0.12 * rise, 0.18 * rise
        p.lean, p.twist = 0.05 * side, 0.06 * side
        p.pitch = 0.03 + 0.10 * rise
        p.yaw, p.roll = 0.08 * side, 0.03 * side
        p.smile, p.brow = 0.46 + 0.08 * rise, 0.14 + 0.16 * rise - 0.10 * hit(beat, 0.12)
    end,
}

return {label = "Kabine", tempo = 84, range = {72, 100}, accents = {41, 43}, lean, rockh, along, low, down, close, up}
