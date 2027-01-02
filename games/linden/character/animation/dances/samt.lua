local Arms = require("games.linden.character.animation.dances.arms")
local Rhythm = require("games.linden.character.animation.dances.rhythm")
local Routine = require("games.linden.character.animation.dances.routine")
local rock, hit, between = Rhythm.rock, Rhythm.hit, Rhythm.between

local hip = {"upperarm_r", 0.30, -0.26, 0.10, fingers = {0.58, -0.68, 0.45}, palm = {-0.42, -0.50, 0.75},
             elbow = {0.32, 0.08, -0.92}}
local trail = {"upperarm_r", 0.32, -0.30, 0.06, fingers = {0.62, -0.72, 0.28}, palm = {-0.45, -0.35, 0.82},
               elbow = {0.28, 0.12, -0.95}}

-- The hips bounce on every beat, the knees give, the hands stay at the waist.
local bounce = Routine.new{
    id = 111, form = "low", cue = 2, label = "Hüftfedern",
    note = "Die Hüfte federt auf jeden Schlag, die Knie geben nach, die Hände an der Taille.",
    beats = 4, flow = 0.55, shape = "flat", trail = 0.05, span = 0.50,
    steps = {
        {0.55, 0.26, 0.02, turn = 0.32, span = 0.75}, {2.55, 0.26, 0.02, turn = 0.28, heel = 0.32, span = 0.75},
    },
    arms = {{0.1, hip}, {1.1, Arms.sideLow}, {2.1, hip}, {3.1, Arms.sideLow}, shift = 0},
    move = function(p, beat)
        local side, give = rock(beat, 4, 0.12), hit(beat, 0.08)
        p.transfer, p.sway = 0.72 * side, 0.08 * side
        p.dip = 0.052 + 0.036 * give
        p.bow, p.chest = 0.08 + 0.06 * give, 0.12 * hit(beat, 0.22) - 0.08 * give
        p.lean, p.twist = 0.10 * side, 0.08 * side
        p.pitch = 0.03 - 0.07 * give
        p.yaw, p.roll = 0.12 * side, 0.05 * side
        p.smile, p.brow, p.squint = 0.42, 0.14 + 0.12 * give, 0.08 * give
    end,
}

-- The wave starts at the hips and rolls up the spine, then the other side takes over.
local reverse = Routine.new{
    id = 112, form = "low", cue = 4, label = "Rückwelle",
    note = "Die Welle beginnt in der Hüfte und rollt die Wirbelsäule hoch. Dann die andere Seite.",
    beats = 8, flow = 0.80, shape = "soft", trail = 0.07, span = 0.55,
    steps = {
        {0.8, 0.26, 0.03, turn = 0.32, span = 0.85}, {4.8, 0.26, 0.03, turn = 0.30, heel = 0.22, span = 0.85},
        left = {{2.8, 0.26, 0.01, turn = 0.30, heel = 0.18, span = 0.85}, {6.8, 0.26, 0.01, turn = 0.32, span = 0.85}},
    },
    arms = {
        {0.2, hip}, {1.6, trail}, {3.4, Arms.sideLow}, {4.2, hip}, {5.6, trail}, {7.4, Arms.sideLow},
        shift = 4,
    },
    move = function(p, beat)
        local side = rock(beat, 8, 0.30)
        local lift = between(beat, 1.8, 3.6, 8, 0.85) + between(beat, 5.8, 7.6, 8, 0.85)
        local drop = between(beat, 0.4, 1.8, 8, 0.85) + between(beat, 4.4, 5.8, 8, 0.85)
        p.transfer, p.sway = 0.78 * side, 0.10 * side
        p.chest = 0.22 * lift - 0.16 * drop
        p.bow = -0.08 * lift + 0.18 * drop
        p.lean, p.twist = 0.08 * side + 0.06 * drop, 0.10 * side
        p.dip = 0.048 + 0.032 * drop
        p.pitch = 0.04 + 0.08 * lift - 0.08 * drop
        p.yaw, p.roll = 0.16 * side, 0.05 * side
        p.smile, p.brow = 0.38 + 0.08 * lift, 0.12 + 0.16 * lift - 0.12 * drop
    end,
}

-- A low, tight hip circle with the knees bent and the hands on the thighs.
local low = Routine.new{
    id = 113, form = "low", cue = 4, label = "Tiefkreis",
    note = "Enger Hüftkreis tief in den Knien, die Hände an den Oberschenkeln.",
    beats = 8, flow = 0.70, shape = "soft", trail = 0.06, span = 0.52,
    steps = {
        {0.8, 0.26, 0.02, turn = 0.32, span = 0.85}, {4.8, 0.26, 0.02, turn = 0.30, heel = 0.20, span = 0.85},
        left = {{2.8, 0.26, 0.01, turn = 0.30, heel = 0.16, span = 0.85}, {6.8, 0.26, 0.01, turn = 0.32, span = 0.85}},
    },
    arms = {{0.2, hip}, {3.2, Arms.sideLow}, {4.2, hip}, {7.2, Arms.sideLow}, shift = 0},
    move = function(p, beat)
        local around, across = rock(beat, 8, 0.15), rock(beat, 8, 2.15)
        p.transfer, p.sway = 0.58 * around, 0.10 * across
        p.dip = 0.058 + 0.022 * across
        p.bow, p.chest = 0.10 + 0.06 * across, 0.06 * around - 0.08 * across
        p.lean, p.twist = 0.08 * around, 0.12 * across
        p.pitch = 0.02 - 0.06 * across
        p.yaw, p.roll = 0.12 * around, 0.06 * across
        p.smile, p.brow = 0.40, 0.16 + 0.12 * around - 0.10 * hit(beat, 0.12)
    end,
}

-- The look finds someone in the room, holds, then the other side takes the glance.
local catch = Routine.new{
    id = 114, form = "open", cue = 4, label = "Blickfang",
    note = "Der Blick sucht jemanden im Raum, hält, dann kommt die andere Seite.",
    beats = 8, flow = 0.65, shape = "soft", trail = 0.05, span = 0.50,
    steps = {
        {0.7, 0.24, 0.02, turn = 0.28, span = 0.8}, {4.6, 0.24, 0.02, turn = 0.24, heel = 0.20, span = 0.85},
        left = {{2.6, 0.24, 0.00, turn = 0.24, span = 0.8}, {6.6, 0.24, 0.00, turn = 0.28, heel = 0.20, span = 0.85}},
    },
    arms = {
        {0.2, Arms.sideLow}, {2.2, Arms.side}, {4.2, Arms.sideHigh},
        left = {{0.2, Arms.side}, {4.2, Arms.sideLow}, {6.2, Arms.sideHigh}},
    },
    move = function(p, beat)
        local side = rock(beat, 8, 0.2)
        local look = between(beat, 0.6, 3.5, 8, 0.7) - between(beat, 4.6, 7.5, 8, 0.7)
        p.transfer, p.sway = 0.60 * side, 0.07 * side
        p.lean, p.twist = 0.10 * side, 0.12 * side + 0.08 * look
        p.dip, p.bow = 0.036 + 0.010 * hit(beat, 0.12), 0.03
        p.chest = 0.10 * math.abs(look)
        p.pitch = 0.05 - 0.06 * math.abs(look)
        p.yaw = 0.10 * side + 0.36 * look
        p.roll = 0.04 * side + 0.06 * look
        p.smile, p.brow = 0.52, 0.20 + 0.12 * math.abs(look) - 0.10 * hit(beat, 0.12)
    end,
}

-- The figure winds down into the knees and spirals back up the other way.
local spiral = Routine.new{
    id = 115, form = "low", cue = 4, label = "Spirale",
    note = "In die Knie winden, dann die andere Richtung wieder hoch.",
    beats = 8, flow = 0.75, shape = "soft", trail = 0.06, span = 0.54,
    steps = {
        {0.8, 0.26, 0.03, turn = 0.32, span = 0.85}, {4.8, 0.26, 0.03, turn = 0.30, heel = 0.22, span = 0.85},
        left = {{2.8, 0.26, 0.01, turn = 0.30, heel = 0.18, span = 0.85}, {6.8, 0.26, 0.01, turn = 0.32, span = 0.85}},
    },
    arms = {
        {0.2, Arms.side}, {2.0, trail}, {4.0, hip}, {6.0, Arms.sideLow},
        shift = 4,
    },
    move = function(p, beat)
        local side = rock(beat, 8, 0.25)
        local down = between(beat, 0.4, 3.6, 8, 0.9) + between(beat, 4.4, 7.6, 8, 0.9)
        p.transfer, p.sway = 0.70 * side, 0.08 * side
        p.dip = 0.040 + 0.034 * down
        p.bow, p.chest = 0.06 + 0.12 * down, 0.16 * (1 - down) - 0.10 * down
        p.lean, p.twist = 0.08 * side, 0.16 * side
        p.pitch = 0.04 - 0.08 * down
        p.yaw, p.roll = 0.22 * side, 0.05 * side
        p.smile, p.brow = 0.40, 0.14 + 0.14 * (1 - down) - 0.10 * hit(beat, 0.12)
    end,
}

-- The torso leans to one side and holds, then the other side takes the tilt.
local tilt = Routine.new{
    id = 116, form = "open", cue = 4, label = "Seitneige",
    note = "Der Oberkörper neigt sich zur Seite und hält, dann kommt die andere.",
    beats = 8, flow = 0.60, shape = "soft", trail = 0.05, span = 0.50,
    steps = {
        {0.7, 0.24, 0.02, turn = 0.28, span = 0.8}, {4.6, 0.24, 0.02, turn = 0.24, heel = 0.20, span = 0.85},
        left = {{2.6, 0.24, 0.00, turn = 0.24, span = 0.8}, {6.6, 0.24, 0.00, turn = 0.28, heel = 0.20, span = 0.85}},
    },
    arms = {
        {0.2, Arms.sideHigh}, {3.2, Arms.side}, {4.2, Arms.sideLow},
        left = {{0.2, Arms.sideLow}, {4.2, Arms.sideHigh}, {7.2, Arms.side}},
    },
    move = function(p, beat)
        local side = rock(beat, 8, 0.2)
        local hold = between(beat, 0.6, 3.5, 8, 0.7) - between(beat, 4.6, 7.5, 8, 0.7)
        p.transfer, p.sway = 0.62 * side, 0.08 * side
        p.lean, p.twist = 0.18 * side + 0.06 * hold, 0.08 * side
        p.dip, p.bow = 0.038 + 0.012 * math.abs(hold), 0.04 + 0.04 * math.abs(hold)
        p.chest = 0.06 * math.abs(hold)
        p.pitch = 0.03
        p.yaw, p.roll = 0.12 * side, 0.10 * side + 0.08 * hold
        p.smile, p.brow = 0.44, 0.16 + 0.12 * math.abs(hold) - 0.10 * hit(beat, 0.12)
    end,
}

-- A shallow bow to the room, the arms open, then the figure comes back up.
local bow = Routine.new{
    id = 117, form = "low", cue = 4, label = "Verneigung",
    note = "Eine flache Verbeugung zum Raum, die Arme öffnen sich, dann wieder hoch.",
    beats = 8, flow = 0.70, shape = "soft", trail = 0.06, span = 0.54, release = 0.47,
    steps = {
        {0.8, 0.24, 0.02, turn = 0.28, span = 0.85}, {4.8, 0.24, 0.02, turn = 0.26, heel = 0.16, span = 0.85},
        left = {{2.8, 0.24, 0.00, turn = 0.26, heel = 0.14, span = 0.85}, {6.8, 0.24, 0.00, turn = 0.28, span = 0.85}},
    },
    arms = {
        {0.2, Arms.sideLow}, {1.8, Arms.side}, {3.6, Arms.sideHigh}, {5.4, Arms.side}, {7.2, Arms.sideLow},
        shift = 0,
    },
    move = function(p, beat)
        local side = rock(beat, 8, 0.30)
        local down = between(beat, 1.2, 4.4, 8, 0.9)
        p.transfer, p.sway = 0.50 * side, 0.06 * side
        p.dip = 0.040 + 0.024 * down
        p.bow, p.chest = 0.06 + 0.16 * down, 0.12 * (1 - down) - 0.08 * down
        p.lean, p.twist = 0.06 * side, 0.06 * side
        p.pitch = 0.04 - 0.10 * down
        p.yaw, p.roll = 0.10 * side, 0.03 * side
        p.smile, p.brow = 0.46, 0.16 + 0.14 * down - 0.10 * hit(beat, 0.12)
    end,
}

return {label = "Samt", tempo = 96, range = {88, 112}, accents = {41, 43}, bounce, reverse, low, catch, spiral, tilt, bow}
