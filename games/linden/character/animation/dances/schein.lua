local Arms = require("games.linden.character.animation.dances.arms")
local Rhythm = require("games.linden.character.animation.dances.rhythm")
local Routine = require("games.linden.character.animation.dances.routine")
local rock, hit, between = Rhythm.rock, Rhythm.hit, Rhythm.between

-- Both arms climb, the chest lifts, the figure stretches into the lights.
local stretch = Routine.new{
    id = 124, form = "high", cue = 4, label = "Streckung",
    note = "Beide Arme steigen, die Brust hebt sich, die Figur streckt sich ins Licht.",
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
        local up = between(beat, 1.8, 6.6, 8, 1.0)
        p.transfer, p.sway = 0.48 * side * (1 - 0.30 * up), 0.05 * side
        p.dip = 0.048 - 0.026 * up
        p.bow, p.chest = 0.06 - 0.10 * up, 0.24 * up
        p.lean, p.twist = 0.05 * side, 0.05 * side
        p.pitch = 0.04 + 0.14 * up
        p.yaw, p.roll = 0.08 * side, 0.03 * side
        p.smile, p.brow = 0.48 + 0.08 * up, 0.14 + 0.18 * up - 0.10 * hit(beat, 0.12)
    end,
}

-- The arms open wide like wings, the chest follows, each hip takes a turn.
local wings = Routine.new{
    id = 125, form = "high", cue = 4, label = "Flügel",
    note = "Die Arme öffnen sich weit, die Brust folgt, jede Hüfte kommt einmal.",
    beats = 8, flow = 0.70, shape = "open", trail = 0.06, span = 0.54, release = 0.47,
    steps = {
        {0.8, 0.24, 0.02, turn = 0.28, span = 0.85}, {4.8, 0.24, 0.02, turn = 0.26, heel = 0.18, span = 0.85},
        left = {{2.8, 0.24, 0.00, turn = 0.26, heel = 0.16, span = 0.85}, {6.8, 0.24, 0.00, turn = 0.28, span = 0.85}},
    },
    arms = {
        {0.2, Arms.sideLow}, {1.4, Arms.side}, {2.8, Arms.sideHigh}, {4.2, Arms.side}, {5.6, Arms.sideHigh}, {7.2, Arms.side},
        shift = 0,
    },
    move = function(p, beat)
        local side = rock(beat, 8, 0.22)
        local open = between(beat, 1.0, 3.6, 8, 0.8) + between(beat, 5.0, 7.6, 8, 0.8)
        p.transfer, p.sway = 0.62 * side, 0.07 * side
        p.chest = 0.20 * open
        p.bow, p.dip = -0.04 * open, 0.036 + 0.012 * hit(beat, 0.10)
        p.lean, p.twist = 0.10 * side, 0.08 * side
        p.pitch = 0.06 + 0.08 * open
        p.yaw, p.roll = 0.14 * side, 0.04 * side
        p.smile, p.brow = 0.50 + 0.08 * open, 0.18 + 0.14 * open - 0.10 * hit(beat, 0.12)
    end,
}

-- The chest lifts, the head tips back, the figure leans into the light and returns.
local back = Routine.new{
    id = 126, form = "open", cue = 4, label = "Rücklage",
    note = "Die Brust hebt sich, der Kopf legt sich zurück, die Figur lehnt ins Licht und kommt wieder.",
    beats = 8, flow = 0.65, shape = "soft", trail = 0.05, span = 0.52, release = 0.47,
    steps = {
        {0.8, 0.22, 0.02, turn = 0.26, span = 0.85}, {4.8, 0.22, 0.02, turn = 0.24, heel = 0.16, span = 0.85},
        left = {{2.8, 0.22, 0.00, turn = 0.24, heel = 0.14, span = 0.85}, {6.8, 0.22, 0.00, turn = 0.26, span = 0.85}},
    },
    arms = {
        {0.2, Arms.sideLow}, {1.6, Arms.side}, {3.2, Arms.sideHigh}, {5.0, Arms.side}, {6.8, Arms.sideLow},
        shift = 0,
    },
    move = function(p, beat)
        local side = rock(beat, 8, 0.28)
        local lay = between(beat, 1.4, 5.2, 8, 0.9)
        p.transfer, p.sway = 0.50 * side * (1 - 0.25 * lay), 0.05 * side
        p.dip = 0.036 - 0.012 * lay
        p.bow, p.chest = 0.04 - 0.10 * lay, 0.22 * lay
        p.lean, p.twist = 0.06 * side, 0.06 * side
        p.pitch = 0.04 + 0.16 * lay
        p.yaw, p.roll = 0.10 * side, 0.03 * side
        p.smile, p.brow = 0.46 + 0.08 * lay, 0.16 + 0.14 * lay - 0.10 * hit(beat, 0.12)
    end,
}

return {label = "Schein", tempo = 96, range = {88, 112}, accents = {41, 43}, stretch, wings, back}
