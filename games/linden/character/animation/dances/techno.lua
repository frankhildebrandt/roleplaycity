local Arms = require("games.linden.character.animation.dances.arms")
local Rhythm = require("games.linden.character.animation.dances.rhythm")
local Routine = require("games.linden.character.animation.dances.routine")
local sway, hit = Rhythm.sway, Rhythm.hit

local punch = {"upperarm_r", 0.03, -0.05, 0.41, fingers = {-0.10, 0.15, 0.98}, palm = {-0.35, -0.93, 0.1}, elbow = {0.7, -0.8, -0.1}, forward = 0.10}
local pulled = {"upperarm_r", 0.14, -0.22, 0.12, fingers = {-0.10, 0.10, 0.99}, palm = {-0.85, -0.5, 0}, elbow = {0.55, -0.4, -1},
                wide = {0.21, -0.19, 0.16, 0.7}}

-- One knee after the other, flat and heavy on the beat. The opposite fist goes forward.
local stomp = Routine.new{
    id = 23, form = "low", label = "Stampfen", note = "Knie hoch und flach aufsetzen, auf jeden Schlag ein Fuß. Die Fäuste arbeiten gegen.",
    beats = 2, shape = "fist",
    steps = {{0, 0.15, 0, turn = 0.16, lift = 0, span = 0.45}, {1.5, 0.15, 0.10, turn = 0.16, up = 0.24, heel = 0.32, lift = 0, span = 0.5}},
    arms = {{0, pulled, span = 0.5}, {1, punch, span = 0.5}},
    move = function(p, beat)
        local side, land = sway(beat, 2, 0.35), hit(beat, 0.12)
        p.transfer, p.dip = 0.72 * side, 0.022 + 0.044 * land
        p.bow, p.chest = 0.20 + 0.06 * land, 0.17 * sway(beat, 2, 0.05)
        p.lean, p.sway = 0.05 * side, -0.03 * side
        p.pitch, p.roll = 0.02 - 0.14 * land, 0.03 * side
        p.smile, p.brow, p.squint = 0.04, -0.12 * land, 0.24 + 0.10 * land
    end,
}

local swing = {"upperarm_r", 0.10, -0.24, 0.30, fingers = {-0.10, 0.28, 0.95}, palm = {-0.9, -0.4, 0}, elbow = {0.5, -1, -0.5},
               wide = {0.16, -0.21, 0.33, 0.8}}
local trailing = {"upperarm_r", 0.20, -0.33, 0.04, fingers = {0.10, -0.42, 0.90}, palm = {-0.9, -0.3, 0}, elbow = {0.45, -0.3, -1},
                  wide = {0.27, -0.30, 0.08, 0.7}}

-- Running on the spot. While the knee comes forward the other foot hops back, just above the ground.
local shuffle = Routine.new{
    id = 24, form = "low", label = "Shuffle", note = "Laufen auf der Stelle. Ein Knie kommt hoch, der andere Fuß huscht nach hinten.",
    beats = 2, shape = "soft", trail = 0.03,
    steps = {
        {0, 0.10, 0.15, turn = 0.10, lift = 0, span = 0.42}, {1, 0.10, -0.15, turn = 0.10, heel = 0.30, lift = 0.022, span = 0.46},
        {1.55, 0.10, 0.10, turn = 0.10, up = 0.25, heel = 0.50, lift = 0.02, span = 0.5},
    },
    arms = {{0.1, trailing}, {1.1, swing}},
    move = function(p, beat)
        local hop = hit(beat, 0.78)
        p.transfer, p.push = 0.20 * sway(beat, 2, 0.3), 0.01
        p.dip, p.bow = 0.046 - 0.050 * hop, 0.14 + 0.03 * hit(beat)
        p.chest, p.twist = 0.15 * sway(beat, 2, 0.1), -0.07 * sway(beat, 2, 0.1)
        p.pitch, p.roll = -0.16 + 0.05 * hop, 0.02 * sway(beat, 2)
        p.smile, p.brow, p.squint = 0.20, 0.06 + 0.10 * hop, 0.08
    end,
}

local tipped = {"upperarm_r", 0.26, 0.42, 0.09, fingers = {0.42, 0.90, 0.10}, palm = {-0.30, 0.1, 0.94}, elbow = {1, -0.2, 0.2}, raise = 0.24}
local folded = {"upperarm_r", 0.00, 0.47, 0.11, fingers = {-0.34, 0.93, 0.12}, palm = {-0.30, -0.1, 0.94}, elbow = {1, 0, 0.2}, raise = 0.26}

local ready = {"upperarm_r", 0.15, 0.37, 0.14, fingers = {-0.03, 1, 0.12}, palm = {-0.35, 0, 0.94}, elbow = {1, -0.35, 0.1}, raise = 0.22}

-- Four beats with both arms swaying overhead, then four beats of pumping.
local pump = Rhythm.curve(8, {0.5, 0, 3.5, 0, 4.5, 1, 7.5, 1})
local hands = Routine.new{
    id = 25, form = "high", label = "Hände in der Luft", note = "Beide Arme oben, erst wiegend, dann im Takt pumpend.",
    beats = 8, span = 0.54, release = 0.485, shape = "open", trail = 0.05,
    steps = {
        {1, 0.16, 0.02, turn = 0.2, heel = 0.34, span = 0.7}, {2, 0.16, 0.02, turn = 0.2, span = 0.6},
        {3, 0.16, 0.02, turn = 0.2, heel = 0.34, span = 0.7}, {4, 0.16, 0.02, turn = 0.2, span = 0.6},
        left = {{1, 0.16, -0.02, turn = 0.2, span = 0.6}, {2, 0.16, -0.02, turn = 0.2, heel = 0.34, span = 0.7},
                {3, 0.16, -0.02, turn = 0.2, span = 0.6}, {4, 0.16, -0.02, turn = 0.2, heel = 0.34, span = 0.7}, {5, 0.16, -0.02, turn = 0.2, span = 0.6}},
    },
    arms = {{0, tipped}, {1, folded}, {2, tipped}, {3, folded}, {4, Arms.high}, {4.5, ready}, {5, Arms.high}, {5.5, ready},
            {6, Arms.high}, {6.5, ready}, {7, Arms.high},
            left = {{0, folded}, {1, tipped}, {2, folded}, {3, tipped}, {4, Arms.high}, {4.5, ready}, {5, Arms.high}, {5.5, ready},
                    {6, Arms.high}, {6.5, ready}, {7, Arms.high}}},
    move = function(p, beat)
        local straight = pump(beat)
        local side, give = sway(beat, 2, 0.05) * (1 - straight), hit(beat, 0.5)
        p.transfer, p.sway = 0.55 * side, 0.05 * side
        p.lean, p.chest = -0.07 * side, 0.05 * side
        p.dip, p.bow = 0.014 + (0.022 + 0.018 * straight) * give, -0.02 + 0.06 * straight * give
        p.pitch, p.roll = 0.13 - 0.14 * give * straight, -0.07 * side
        p.smile, p.brow, p.squint = 0.50, 0.30 - 0.10 * give, 0.22
    end,
}

return {label = "Techno", tempo = 132, range = {116, 136}, accents = {42, 43}, stomp, shuffle, hands}
