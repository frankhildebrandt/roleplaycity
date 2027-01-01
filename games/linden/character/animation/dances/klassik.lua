local Arms = require("games.linden.character.animation.dances.arms")
local Rhythm = require("games.linden.character.animation.dances.rhythm")
local Routine = require("games.linden.character.animation.dances.routine")
local sway = Rhythm.sway

local lead = {"upperarm_r", 0.40, 0.00, 0.22, fingers = {0.55, 0.45, 0.70}, palm = {-0.55, -0.35, 0.75}, elbow = {0.3, -0.45, -1}, raise = 0.05}
local leadWide = {"upperarm_r", 0.43, 0.03, 0.18, fingers = {0.62, 0.45, 0.64}, palm = {-0.55, -0.35, 0.75}, elbow = {0.3, -0.45, -1}, raise = 0.07}
local hold = {"upperarm_r", 0.02, -0.06, 0.36, fingers = {-0.78, 0.10, 0.62}, palm = {-0.35, -0.20, -0.9}, elbow = {1, -0.08, 0.1}, raise = 0.06,
              wide = {0.05, -0.03, 0.40, 1}}
local holdWide = {"upperarm_r", 0.05, -0.04, 0.37, fingers = {-0.74, 0.12, 0.66}, palm = {-0.35, -0.20, -0.9}, elbow = {1, -0.02, 0.1}, raise = 0.08,
                  wide = {0.08, -0.01, 0.41, 1}}

-- One long step on the first beat, then two smaller ones that rise onto the balls and close.
local across = Rhythm.curve(6, {0.5, -0.78, 1.5, 0.66, 2.5, 0.38, 3.5, 0.78, 4.5, -0.66, 5.5, -0.38})
local ahead = Rhythm.curve(6, {0, 0.02, 0.7, 0.075, 2.3, 0.085, 3, -0.02, 3.7, -0.075, 5.3, -0.085})
local waltz = Routine.new{
    id = 17, form = "hold", label = "Walzer", note = "Grundschritt im Dreivierteltakt, allein und in Tanzhaltung.",
    beats = 6, flow = 1, shape = "soft",
    steps = {
        {1, 0.17, 0.12, heel = 0.24, span = 0.62}, {1.95, 0.17, 0.12, heel = 0.30, span = 0.5}, {2.45, 0.17, 0.12, span = 0.4},
        {3, 0.15, -0.10, heel = 0.10, span = 0.52}, {3.4, 0.15, -0.10, span = 0.3},
        {5, -0.045, -0.10, heel = 0.28, span = 0.62}, {5.45, -0.045, -0.10, span = 0.4},
        left = {
            {0, 0.15, 0.12, span = 0.52},
            {2, -0.045, 0.12, heel = 0.28, span = 0.62}, {2.45, -0.045, 0.12, span = 0.4},
            {4, 0.17, -0.10, heel = 0.24, span = 0.62}, {4.95, 0.17, -0.10, heel = 0.30, span = 0.5}, {5.45, 0.17, -0.10, span = 0.4},
        },
    },
    arms = {{0.5, holdWide}, {2, hold}, {3.5, holdWide}, {5, hold}, left = {{0.5, leadWide}, {2, lead}, {3.5, leadWide}, {5, lead}}},
    move = function(p, beat)
        local rise = sway(beat, 3, 1.9)
        p.transfer, p.push = across(beat), ahead(beat)
        p.dip, p.bow = 0.004 - 0.024 * rise, -0.035
        p.lean, p.chest = -0.045 * sway(beat, 6, 1.7), 0.12 * sway(beat, 6, 0.3)
        p.pitch, p.yaw, p.roll = 0.05, 0.30 + 0.06 * sway(beat, 6), 0.035 * sway(beat, 6, 1.7)
        p.smile, p.brow = 0.24 + 0.05 * rise, 0.16 + 0.08 * rise
    end,
}

local round = {"upperarm_r", 0.04, -0.41, 0.19, fingers = {-0.72, -0.62, 0.30}, palm = {-0.45, 0.20, -0.87}, elbow = {1, 0, -0.1},
               wide = {0.03, -0.37, 0.29, 1}}
local first = {"upperarm_r", 0.025, -0.13, 0.38, fingers = {-0.92, -0.05, 0.38}, palm = {-0.30, 0, -0.95}, elbow = {1, -0.05, 0},
               wide = {0, -0.10, 0.42, 1}}
local crown = {"upperarm_r", 0.05, 0.45, 0.17, fingers = {-0.72, 0.66, 0.15}, palm = {-0.50, -0.80, -0.3}, elbow = {1, 0.1, 0.1}, raise = 0.20}
local second = {"upperarm_r", 0.46, -0.05, 0.17, fingers = {0.85, -0.10, 0.50}, palm = {-0.45, -0.1, 0.88}, elbow = {0.1, 0.1, -1}, raise = 0.03}
local lowered = {"upperarm_r", 0.30, -0.37, 0.13, fingers = {0.45, -0.85, 0.28}, palm = {-0.75, -0.3, 0.55}, elbow = {0.4, 0.2, -0.9}}

-- Low, in front of the chest, overhead, open to the side and down again. The eyes follow the right hand.
local height = Rhythm.curve(12, {0, 0, 3, 0.35, 6, 1, 9, 0.55, 11, 0.1})
local carriage = Routine.new{
    id = 18, label = "Port de bras", note = "Die Arme steigen rund vor dem Körper auf und öffnen sich über die Seite.",
    beats = 12, flow = 1, shape = "soft", trail = 0.12,
    steps = {
        {3, 0.09, 0.25, turn = 0.45, heel = 0.62, lift = 0.02, span = 1.4}, {5, 0.08, 0.03, turn = 0.45, lift = 0.012, span = 1.2},
        {6, 0.08, 0.03, turn = 0.45, heel = 0.34, span = 0.9}, {7.4, 0.08, 0.03, turn = 0.45, span = 0.8},
        left = {
            {6, 0.08, -0.04, turn = 0.45, heel = 0.34, span = 0.9}, {7.4, 0.08, -0.04, turn = 0.45, span = 0.8},
            {9, 0.25, -0.02, turn = 0.50, heel = 0.62, lift = 0.02, span = 1.4}, {11, 0.08, -0.04, turn = 0.45, lift = 0.012, span = 1.2},
        },
    },
    arms = {{0, round}, {3, first}, {6, crown}, {9, second}, {10.7, lowered}, shift = 0},
    move = function(p, beat)
        local up, pointed = height(beat), Rhythm.between(beat, 1.2, 4.6, 12, 0.9)
        local open = Rhythm.between(beat, 7.2, 10.6, 12, 0.9)
        p.transfer, p.push = -0.42 * pointed + 0.55 * open, -0.012 * pointed
        p.dip, p.bow = 0.016 - 0.044 * up + 0.026 * open, 0.05 - 0.10 * up
        p.lean, p.chest = -0.05 * open, -0.10 * open + 0.05 * pointed
        p.pitch, p.yaw, p.roll = -0.16 + 0.30 * up, -0.10 * pointed - 0.42 * open, -0.07 * open
        p.smile, p.brow = 0.15 + 0.10 * up, 0.08 + 0.34 * up
    end,
}

local offer = {"upperarm_r", 0.25, 0.10, 0.34, fingers = {0.30, 0.62, 0.72}, palm = {-0.40, -0.60, 0.65}, elbow = {0.8, -0.8, -0.2}, raise = 0.08}
local offerUp = {"upperarm_r", 0.22, 0.17, 0.33, fingers = {0.20, 0.75, 0.62}, palm = {-0.40, -0.60, 0.65}, elbow = {0.8, -0.8, -0.2}, raise = 0.10}
local sweep = {"upperarm_r", -0.06, -0.20, 0.33, fingers = {-0.85, -0.20, 0.45}, palm = {-0.20, 0.35, -0.9}, elbow = {1, -0.35, -0.1},
               wide = {0, -0.16, 0.40, 1}}

-- Two balancés with a light plié on the first beat, then a bow with one foot drawn back.
local curtsy = Rhythm.curve(12, {5.8, 0, 7, 0.45, 8.4, 1, 9.6, 1, 11, 0.15})
local minuet = Routine.new{
    id = 19, label = "Menuett", note = "Zierliche Schritte zur Seite mit erhobener Hand, danach eine Verbeugung.",
    beats = 12, flow = 0.8, shape = "soft", trail = 0.08,
    steps = {
        {0, 0.17, 0, turn = 0.35, heel = 0.12, span = 0.7}, {0.5, 0.17, 0, turn = 0.35, span = 0.4},
        {2, 0.17, 0, turn = 0.35, heel = 0.30}, {2.9, 0.17, 0, turn = 0.35, span = 0.5},
        {4, -0.02, -0.13, turn = 0.55, heel = 0.42, span = 0.7}, {5, -0.02, -0.13, turn = 0.55, heel = 0.50}, {6, 0.11, -0.02, turn = 0.35, span = 0.7},
        left = {
            {1, -0.02, -0.13, turn = 0.55, heel = 0.42, span = 0.7}, {2, -0.02, -0.13, turn = 0.55, heel = 0.50},
            {3, 0.17, 0, turn = 0.35, heel = 0.12, span = 0.7}, {3.5, 0.17, 0, turn = 0.35, span = 0.4},
            {5, 0.17, 0, turn = 0.35, heel = 0.26}, {5.5, 0.17, 0, turn = 0.35, span = 0.4},
            {7.6, 0.10, -0.22, turn = 0.50, heel = 0.50, span = 0.9}, {11.2, 0.10, -0.02, turn = 0.35, span = 0.9},
        },
    },
    arms = {{0.5, offer}, {2, offerUp}, {3.2, second}, {5, lowered}, {7, second}, {8.8, sweep}, {10.6, lowered},
            left = {{0.5, lowered}, {2, second}, {3.5, offer}, {5, offerUp}, {7, lowered}, {9, lowered}, {11, lowered}}},
    move = function(p, beat)
        local bend = curtsy(beat)
        local side, soft = (1 - bend) * sway(beat, 6, 1.1), (1 - bend) * sway(beat, 3, 0.25)
        p.transfer = 0.72 * side * Rhythm.between(beat, 11.2, 6.4, 12, 0.8) + 0.65 * bend
        p.dip, p.bow = 0.006 + 0.022 * soft + 0.055 * bend, -0.03 + 0.36 * bend
        p.push, p.lean = -0.02 * bend, -0.04 * side
        p.chest, p.yaw = 0.10 * side, -0.26 * side
        p.pitch, p.roll = 0.05 - 0.16 * bend, -0.05 * side
        p.smile, p.brow = 0.26 + 0.05 * side, 0.20 - 0.10 * bend + 0.06 * soft
    end,
}

return {label = "Klassik", tempo = 90, range = {80, 104}, accents = {41, 42}, waltz, carriage, minuet}
