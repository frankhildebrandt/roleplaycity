local Arms = require("games.linden.character.animation.dances.arms")
local Rhythm = require("games.linden.character.animation.dances.rhythm")
local Routine = require("games.linden.character.animation.dances.routine")
local rock, hit, between = Rhythm.rock, Rhythm.hit, Rhythm.between

-- Hand beside the crown, not through the skull: a toss, not a comb.
local hair = {"upperarm_r", 0.16, 0.42, 0.16, fingers = {0.12, 0.90, 0.42}, palm = {-0.48, -0.22, 0.85},
              elbow = {0.92, -0.38, 0.12}, raise = 0.24}
local trail = {"upperarm_r", 0.32, -0.30, 0.06, fingers = {0.62, -0.72, 0.28}, palm = {-0.45, -0.35, 0.82},
               elbow = {0.28, 0.12, -0.95}}
local hip = {"upperarm_r", 0.30, -0.26, 0.10, fingers = {0.58, -0.68, 0.45}, palm = {-0.42, -0.50, 0.75},
             elbow = {0.32, 0.08, -0.92}}

-- A roll runs down the spine: chest lifts, the hips take over, then the other side repeats.
local roll = Routine.new{
    id = 97, form = "low", cue = 4, label = "Körperwelle",
    note = "Die Brust hebt sich, die Hüfte folgt. Dann die andere Seite.",
    beats = 8, flow = 0.75, shape = "soft", trail = 0.07, span = 0.55,
    steps = {
        {0.8, 0.26, 0.03, turn = 0.32, span = 0.85}, {4.8, 0.26, 0.03, turn = 0.30, heel = 0.22, span = 0.85},
        left = {{2.8, 0.26, 0.01, turn = 0.30, heel = 0.18, span = 0.85}, {6.8, 0.26, 0.01, turn = 0.32, span = 0.85}},
    },
    arms = {
        {0.2, Arms.sideLow}, {1.4, Arms.sideHigh}, {3.2, trail}, {4.2, Arms.side}, {5.4, Arms.sideHigh}, {7.2, trail},
        shift = 4,
    },
    move = function(p, beat)
        local side = rock(beat, 8, 0.35)
        local lift = between(beat, 0.4, 2.4, 8, 0.85) + between(beat, 4.4, 6.4, 8, 0.85)
        local drop = between(beat, 1.8, 3.6, 8, 0.85) + between(beat, 5.8, 7.6, 8, 0.85)
        p.transfer, p.sway = 0.92 * side, 0.11 * side
        p.chest = 0.26 * lift - 0.14 * drop
        p.bow = -0.10 * lift + 0.16 * drop
        p.lean, p.twist = 0.10 * side + 0.06 * drop, 0.12 * side
        p.dip = 0.042 + 0.028 * drop
        p.pitch = 0.05 + 0.10 * lift - 0.06 * drop
        p.yaw, p.roll = 0.18 * side, 0.05 * side
        p.smile, p.brow = 0.40 + 0.08 * lift, 0.14 + 0.16 * lift - 0.12 * drop
    end,
}

-- Weight on one hip, a hand at the hair, then the head snaps and the other side takes over.
local toss = Routine.new{
    id = 98, form = "open", cue = 4, label = "Haarwurf",
    note = "Auf einer Hüfte stehen, die Hand ins Haar, der Kopf wirft es zur Seite.",
    beats = 8, flow = 0.65, shape = "soft", trail = 0.06, span = 0.52,
    steps = {
        {0.7, 0.24, 0.02, turn = 0.30, span = 0.8}, {4.6, 0.24, 0.02, turn = 0.22, heel = 0.22, span = 0.85},
        left = {{2.6, 0.24, 0.00, turn = 0.22, span = 0.8}, {6.6, 0.24, 0.00, turn = 0.30, heel = 0.22, span = 0.85}},
    },
    arms = {
        {0.2, trail}, {1.1, hair}, {3.4, Arms.sideHigh}, {4.2, Arms.side},
        left = {{0.2, Arms.sideLow}, {4.2, trail}, {5.1, hair}, {7.4, Arms.sideHigh}},
    },
    move = function(p, beat)
        local side = rock(beat, 8, 0.2)
        local flip = between(beat, 1.5, 2.7, 8, 0.4) - between(beat, 5.5, 6.7, 8, 0.4)
        local hold = between(beat, 0.6, 3.4, 8, 0.7) - between(beat, 4.6, 7.4, 8, 0.7)
        p.transfer, p.sway = 0.62 * side, 0.08 * side
        p.lean, p.twist = 0.12 * side, 0.08 * side
        p.dip, p.bow = 0.038 + 0.012 * hit(beat, 0.12), 0.04 + 0.05 * math.abs(hold)
        p.chest = -0.08 * hold
        p.pitch = 0.04 - 0.22 * math.abs(flip)
        p.yaw = 0.14 * side + 0.38 * flip
        p.roll = 0.06 * side + 0.10 * flip
        p.smile, p.brow = 0.46, 0.20 + 0.10 * math.abs(flip)
    end,
}

-- A wide stance drops into the knees on the beat and the hips pop back up.
local drop = Routine.new{
    id = 99, form = "low", cue = 2, label = "Tiefgang",
    note = "Breiter Stand, tief in die Knie und mit der Hüfte wieder hoch.",
    beats = 4, flow = 0.55, shape = "flat", trail = 0.05, span = 0.50,
    steps = {
        {0.55, 0.28, 0.02, turn = 0.34, span = 0.75}, {2.55, 0.28, 0.02, turn = 0.30, heel = 0.36, span = 0.75},
    },
    arms = {{0.1, hip}, {1.1, Arms.sideLow}, {2.1, hip}, {3.1, Arms.side}, shift = 0},
    move = function(p, beat)
        local side, sink = rock(beat, 4, 0.15), hit(beat, 0.08)
        local pop = hit(beat, 0.22)
        p.transfer, p.sway = 0.88 * side, 0.10 * side
        p.dip = 0.058 + 0.042 * sink
        p.bow, p.chest = 0.10 + 0.08 * sink, 0.16 * pop - 0.10 * sink
        p.lean, p.twist = 0.12 * side, 0.10 * side
        p.pitch = 0.03 - 0.08 * sink + 0.06 * pop
        p.yaw, p.roll = 0.16 * side, 0.05 * side
        p.smile, p.brow, p.squint = 0.44, 0.14 + 0.10 * pop, 0.10 * sink
    end,
}

-- The hips draw a slow circle while the feet stay planted and the hands rest at the waist.
local circle = Routine.new{
    id = 100, form = "low", cue = 4, label = "Hüftkreis",
    note = "Die Hüfte kreist langsam, die Füße bleiben stehen, die Hände an der Taille.",
    beats = 8, flow = 0.70, shape = "soft", trail = 0.06, span = 0.52,
    steps = {
        {0.8, 0.26, 0.02, turn = 0.32, span = 0.85}, {4.8, 0.26, 0.02, turn = 0.30, heel = 0.20, span = 0.85},
        left = {{2.8, 0.26, 0.01, turn = 0.30, heel = 0.16, span = 0.85}, {6.8, 0.26, 0.01, turn = 0.32, span = 0.85}},
    },
    arms = {{0.2, hip}, {3.2, Arms.sideLow}, {4.2, hip}, {7.2, Arms.sideLow}, shift = 0},
    move = function(p, beat)
        local around, across = rock(beat, 8, 0.15), rock(beat, 8, 2.15)
        p.transfer, p.sway = 0.70 * around, 0.10 * across
        p.dip = 0.046 + 0.018 * across
        p.bow, p.chest = 0.06 + 0.05 * across, 0.08 * around - 0.06 * across
        p.lean, p.twist = 0.08 * around, 0.12 * across
        p.pitch = 0.03 - 0.05 * across
        p.yaw, p.roll = 0.14 * around, 0.06 * across
        p.smile, p.brow = 0.42, 0.16 + 0.12 * around - 0.10 * hit(beat, 0.12)
    end,
}

-- A deeper wave: the chest folds, the hips push back, then the figure rolls up the other side.
local floor = Routine.new{
    id = 101, form = "low", cue = 4, label = "Bodenwelle",
    note = "Die Brust faltet sich, die Hüfte schiebt nach hinten, dann rollt die andere Seite hoch.",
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
        local lift = between(beat, 2.6, 4.0, 8, 0.85) + between(beat, 6.6, 8.0, 8, 0.85)
        local fold = between(beat, 0.4, 2.2, 8, 0.85) + between(beat, 4.4, 6.2, 8, 0.85)
        p.transfer, p.sway = 0.78 * side, 0.10 * side
        p.chest = 0.18 * lift - 0.22 * fold
        p.bow = -0.06 * lift + 0.22 * fold
        p.lean, p.twist = 0.08 * side + 0.08 * fold, 0.10 * side
        p.dip = 0.050 + 0.036 * fold
        p.pitch = 0.02 + 0.08 * lift - 0.10 * fold
        p.yaw, p.roll = 0.16 * side, 0.05 * side
        p.smile, p.brow = 0.36 + 0.10 * lift, 0.12 + 0.16 * lift - 0.12 * fold
    end,
}

-- Both arms open to the room, the chest lifts, and the weight offers each hip in turn.
local present = Routine.new{
    id = 102, form = "open", cue = 4, label = "Präsentieren",
    note = "Beide Arme öffnen sich zum Raum, die Brust hebt sich, jede Hüfte kommt einmal vor.",
    beats = 8, flow = 0.70, shape = "open", trail = 0.06, span = 0.54, release = 0.47,
    steps = {
        {0.8, 0.24, 0.02, turn = 0.28, span = 0.85}, {4.8, 0.24, 0.02, turn = 0.26, heel = 0.18, span = 0.85},
        left = {{2.8, 0.24, 0.00, turn = 0.26, heel = 0.16, span = 0.85}, {6.8, 0.24, 0.00, turn = 0.28, span = 0.85}},
    },
    arms = {
        {0.2, Arms.sideLow}, {1.4, Arms.side}, {2.8, Arms.sideHigh}, {4.2, Arms.side}, {5.6, Arms.sideHigh}, {7.2, Arms.side},
        left = {{0.2, Arms.side}, {1.4, Arms.sideHigh}, {2.8, Arms.side}, {4.2, Arms.sideLow}, {5.6, Arms.side}, {7.2, Arms.sideHigh}},
    },
    move = function(p, beat)
        local side = rock(beat, 8, 0.25)
        local offer = between(beat, 0.6, 3.2, 8, 0.8) + between(beat, 4.6, 7.2, 8, 0.8)
        p.transfer, p.sway = 0.68 * side, 0.08 * side
        p.chest = 0.18 * offer
        p.bow, p.dip = -0.04 * offer, 0.036 + 0.014 * hit(beat, 0.10)
        p.lean, p.twist = 0.10 * side, 0.08 * side
        p.pitch = 0.06 + 0.08 * offer
        p.yaw, p.roll = 0.16 * side, 0.04 * side
        p.smile, p.brow = 0.50 + 0.08 * offer, 0.18 + 0.14 * offer - 0.10 * hit(beat, 0.12)
    end,
}

-- One shoulder turns back, the look holds, then the other side takes the glance.
local glance = Routine.new{
    id = 103, form = "open", cue = 4, label = "Schulterblick",
    note = "Eine Schulter dreht sich zurück, der Blick hält, dann kommt die andere Seite.",
    beats = 8, flow = 0.60, shape = "soft", trail = 0.05, span = 0.50,
    steps = {
        {0.7, 0.24, 0.02, turn = 0.28, span = 0.8}, {4.6, 0.24, 0.02, turn = 0.24, heel = 0.20, span = 0.85},
        left = {{2.6, 0.24, 0.00, turn = 0.24, span = 0.8}, {6.6, 0.24, 0.00, turn = 0.28, heel = 0.20, span = 0.85}},
    },
    arms = {
        {0.2, hip}, {3.2, Arms.sideLow}, {4.2, Arms.side},
        left = {{0.2, Arms.sideLow}, {4.2, hip}, {7.2, Arms.sideHigh}},
    },
    move = function(p, beat)
        local side = rock(beat, 8, 0.2)
        local look = between(beat, 0.8, 3.4, 8, 0.7) - between(beat, 4.8, 7.4, 8, 0.7)
        p.transfer, p.sway = 0.58 * side, 0.07 * side
        p.lean, p.twist = 0.10 * side, 0.16 * side + 0.10 * look
        p.dip, p.bow = 0.036 + 0.010 * hit(beat, 0.12), 0.04 + 0.04 * math.abs(look)
        p.chest = -0.06 * look
        p.pitch = 0.04 - 0.08 * math.abs(look)
        p.yaw = 0.12 * side + 0.32 * look
        p.roll = 0.05 * side + 0.08 * look
        p.smile, p.brow = 0.44, 0.18 + 0.12 * math.abs(look) - 0.10 * hit(beat, 0.12)
    end,
}

return {label = "Bühne", tempo = 96, range = {88, 112}, accents = {41, 43}, roll, toss, drop, circle, floor, present, glance}
