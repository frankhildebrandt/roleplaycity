local Arms = require("games.linden.character.animation.dances.arms")
local Rhythm = require("games.linden.character.animation.dances.rhythm")
local Routine = require("games.linden.character.animation.dances.routine")
local rock, hit, between = Rhythm.rock, Rhythm.hit, Rhythm.between

local hair = {"upperarm_r", 0.16, 0.42, 0.16, fingers = {0.12, 0.90, 0.42}, palm = {-0.48, -0.22, 0.85},
              elbow = {0.92, -0.38, 0.12}, raise = 0.24}

-- One shoulder rolls back, then the other, while the weight stays narrow.
local shoulders = Routine.new{
    id = 118, form = "open", cue = 4, label = "Schulterkreis",
    note = "Eine Schulter rollt nach hinten, dann die andere, das Gewicht bleibt eng.",
    beats = 8, flow = 0.65, shape = "soft", trail = 0.05, span = 0.50,
    carry = {out = 0.138, turn = 0.24},
    arms = {
        {0.2, Arms.drift}, {1.8, Arms.open}, {3.6, Arms.rise}, {5.4, Arms.open}, {7.2, Arms.drift},
        left = {{0.2, Arms.open}, {1.8, Arms.rise}, {3.6, Arms.open}, {5.4, Arms.drift}, {7.2, Arms.open}},
    },
    move = function(p, beat)
        local side = rock(beat, 8, 0.25)
        local roll = rock(beat, 4, 0.4)
        p.transfer, p.sway = 0.48 * side, 0.05 * side
        p.chest, p.lean = 0.14 * roll, -0.08 * side
        p.dip, p.bow = 0.032 + 0.012 * hit(beat, 0.10), 0.03
        p.twist = 0.10 * side
        p.pitch, p.yaw, p.roll = 0.04 + 0.06 * roll, 0.10 * side, 0.08 * roll
        p.smile, p.brow = 0.40, 0.16 + 0.12 * roll - 0.10 * hit(beat, 0.12)
    end,
}

-- A hand at the nape, the head tips, then the other side takes over.
local nape = Routine.new{
    id = 119, form = "open", cue = 4, label = "Nacken",
    note = "Eine Hand in den Nacken, der Kopf neigt sich, dann die andere Seite.",
    beats = 8, flow = 0.65, shape = "soft", trail = 0.06, span = 0.52,
    carry = {out = 0.154, turn = 0.3},
    arms = {
        {0.2, Arms.drift}, {1.2, hair}, {3.4, Arms.open}, {4.2, Arms.drift},
        left = {{0.2, Arms.drift}, {4.2, Arms.drift}, {5.2, hair}, {7.4, Arms.open}},
    },
    move = function(p, beat)
        local side = rock(beat, 8, 0.2)
        local tip = between(beat, 1.2, 3.0, 8, 0.5) - between(beat, 5.2, 7.0, 8, 0.5)
        p.transfer, p.sway = 0.60 * side, 0.07 * side
        p.lean, p.twist = -0.10 * side, 0.08 * side
        p.dip, p.bow = 0.036 + 0.012 * hit(beat, 0.12), 0.04 + 0.04 * math.abs(tip)
        p.arch = -0.06 * math.abs(tip)
        p.pitch = 0.04 - 0.16 * math.abs(tip)
        p.yaw = 0.12 * side + 0.22 * tip
        p.roll = 0.05 * side + 0.08 * tip
        p.smile, p.brow = 0.44, 0.18 + 0.12 * math.abs(tip)
    end,
}

-- The hips draw a figure eight, slow on top, tighter below.
local eight = Routine.new{
    id = 120, form = "low", cue = 4, label = "Acht",
    note = "Die Hüfte zeichnet eine Acht, oben langsam, unten enger.",
    beats = 8, flow = 0.70, shape = "soft", trail = 0.06, span = 0.52,
    carry = {out = 0.162, turn = 0.32},
    arms = {{0.2, Arms.waist}, {2.2, Arms.drift}, {4.2, Arms.waist}, {6.2, Arms.drift}, shift = 0},
    move = function(p, beat)
        local wide, tight = rock(beat, 8, 0.1), rock(beat, 4, 0.3)
        p.transfer, p.sway = 0.64 * wide, 0.10 * tight
        p.push = 0.040 * tight
        p.dip = 0.048 + 0.016 * tight
        p.bow, p.chest = 0.06 + 0.04 * tight, 0.08 * wide
        p.lean, p.twist = -0.08 * wide, 0.12 * tight
        p.pitch = 0.03 - 0.04 * tight
        p.yaw, p.roll = 0.14 * wide, 0.05 * tight
        p.smile, p.brow = 0.42, 0.16 + 0.12 * wide - 0.10 * hit(beat, 0.12)
    end,
}

-- Almost still: a held pose, a small breath, then the other hip takes the weight.
local hold = Routine.new{
    id = 121, form = "open", cue = 4, label = "Halten",
    note = "Fast still: eine Haltung, ein Atem, dann die andere Hüfte.",
    beats = 8, flow = 0.55, shape = "soft", trail = 0.04, span = 0.48,
    carry = {out = 0.146, turn = 0.26},
    arms = {
        {0.2, Arms.waist}, {2.4, Arms.drift}, {4.2, Arms.open}, {6.4, Arms.drift},
        left = {{0.2, Arms.drift}, {4.2, Arms.waist}, {6.4, Arms.open}},
    },
    move = function(p, beat)
        local side = rock(beat, 8, 0.3)
        local breath = hit(beat, 0.12)
        p.transfer, p.sway = 0.46 * side, 0.05 * side
        p.dip, p.bow = 0.030 + 0.010 * breath, 0.04
        p.arch, p.lean = 0.06 * breath, -0.08 * side
        p.twist = 0.06 * side
        p.pitch = 0.04 - 0.04 * breath
        p.yaw, p.roll = 0.10 * side, 0.03 * side
        p.smile, p.brow = 0.38, 0.14 + 0.14 * breath
    end,
}

-- The look goes over one shoulder and stays, then the other side answers.
local aside = Routine.new{
    id = 122, form = "open", cue = 4, label = "Seitblick",
    note = "Der Blick geht über eine Schulter und bleibt, dann antwortet die andere Seite.",
    beats = 8, flow = 0.60, shape = "soft", trail = 0.05, span = 0.50,
    carry = {out = 0.154, turn = 0.28},
    arms = {
        {0.2, Arms.waist}, {3.2, Arms.drift}, {4.2, Arms.open},
        left = {{0.5, Arms.drift}, {4.2, Arms.waist}, {6.6, Arms.open}},
    },
    move = function(p, beat)
        local side = rock(beat, 8, 0.2)
        local look = between(beat, 0.8, 3.4, 8, 0.7) - between(beat, 4.8, 7.4, 8, 0.7)
        p.transfer, p.sway = 0.56 * side, 0.06 * side
        p.lean, p.twist = -0.08 * side, 0.14 * side + 0.10 * look
        p.dip, p.bow = 0.034 + 0.010 * hit(beat, 0.12), 0.04 + 0.03 * math.abs(look)
        p.chest = -0.04 * look
        p.pitch = 0.04 - 0.06 * math.abs(look)
        p.yaw = 0.10 * side + 0.34 * look
        p.roll = 0.04 * side + 0.08 * look
        p.smile, p.brow = 0.42, 0.18 + 0.12 * math.abs(look) - 0.10 * hit(beat, 0.12)
    end,
}

-- A small pulse in the knees, the hips stay centred, the hands hang.
local pulse = Routine.new{
    id = 123, form = "low", cue = 2, label = "Kniepuls",
    note = "Kleiner Impuls in den Knien, die Hüfte bleibt in der Mitte, die Hände hängen.",
    beats = 4, flow = 0.50, shape = "flat", trail = 0.04, span = 0.48,
    steps = {
        {0.55, 0.20, 0.01, turn = 0.24, span = 0.75}, {2.55, 0.20, 0.01, turn = 0.22, heel = 0.26, span = 0.75},
    },
    arms = {{0.1, Arms.drift}, {1.2, Arms.low}, {2.1, Arms.drift}, {3.2, Arms.low}, shift = 0},
    move = function(p, beat)
        local side, sink = rock(beat, 4, 0.22), hit(beat, 0.08)
        local pop = hit(beat, 0.24)
        p.transfer, p.sway = 0.32 * side, 0.04 * side
        p.dip = 0.060 + 0.032 * sink
        p.bow, p.arch = 0.10 + 0.06 * sink, 0.10 * pop - 0.08 * sink
        p.lean, p.twist = -0.05 * side, 0.06 * side
        p.pitch = 0.02 - 0.06 * sink + 0.04 * pop
        p.yaw, p.roll = 0.08 * side, 0.03 * side
        p.smile, p.brow, p.squint = 0.36, 0.12 + 0.14 * pop, 0.10 * sink
    end,
}

return {label = "Nische", tempo = 96, range = {88, 112}, accents = {41, 43}, shoulders, nape, eight, hold, aside, pulse}
