local Arms = require("games.linden.character.animation.dances.arms")
local Rhythm = require("games.linden.character.animation.dances.rhythm")
local Routine = require("games.linden.character.animation.dances.routine")
local sway, hit = Rhythm.sway, Rhythm.hit

-- One hand crosses above the other.
local crossHigh = {"upperarm_r", -0.05, -0.06, 0.34, fingers = {-0.75, 0.22, 0.62}, palm = {-0.30, -0.45, -0.85}, elbow = {0.8, -0.8, -0.1},
                   wide = {0, -0.03, 0.40, 1}}
local crossLow = {"upperarm_r", -0.05, -0.23, 0.32, fingers = {-0.75, 0.16, 0.62}, palm = {-0.30, -0.45, -0.85}, elbow = {0.8, -0.8, -0.1},
                  wide = {0, -0.20, 0.39, 1}}
local flare = {"upperarm_r", 0.33, -0.22, 0.20, fingers = {0.45, -0.35, 0.82}, palm = {-0.62, -0.75, 0.1}, elbow = {0.6, 0, -0.8}}

-- The knees give on every half beat and the weight stays low. The torso leans against the step.
local bounce = Routine.new{
    id = 20, form = "low", label = "Two-Step", note = "Tief in den Knien, raus und ran. Die Unterarme schwingen vor dem Körper.",
    beats = 4, shape = "loose", trail = 0.05,
    steps = {{0, 0.24, 0.02, turn = 0.28, span = 0.62}, {3, -0.06, -0.02, turn = 0.16, span = 0.6}},
    arms = {{0.1, flare}, {1.1, crossLow}, {2.1, Arms.low}, {3.1, crossHigh}},
    move = function(p, beat)
        local side, give = sway(beat, 4, 1.1), hit(2 * beat, 0.2)
        p.transfer, p.dip = 1.02 * side, 0.075 + 0.026 * give
        p.bow, p.lean = 0.17 + 0.05 * give, 0.085 * side
        p.chest, p.twist = -0.22 * sway(beat, 4, 0.25), 0.10 * side
        p.pitch, p.roll, p.yaw = -0.02 - 0.09 * hit(beat, 0.15), 0.09 * sway(beat, 4, 1.3), -0.10 * side
        p.smile, p.brow, p.squint = 0.18, 0.05 - 0.08 * give, 0.18
    end,
}

local flat = {"upperarm_r", 0.49, 0.02, 0.12, fingers = {1, 0, 0.10}, palm = {0, -1, 0}, elbow = {0.1, -0.35, -1}, raise = 0.04}
local wrist = {"upperarm_r", 0.45, 0.10, 0.12, fingers = {0.74, -0.50, 0.46}, palm = {-0.54, -0.84, 0}, elbow = {0.1, -0.5, -1}, raise = 0.05}
local elbow = {"upperarm_r", 0.40, -0.05, 0.14, fingers = {0.95, 0.18, 0.14}, palm = {0.22, -0.97, 0}, elbow = {0.1, 1, -0.45}, raise = 0.10}
local shoulder = {"upperarm_r", 0.46, -0.06, 0.13, fingers = {0.95, -0.22, 0.24}, palm = {-0.2, -0.95, 0}, elbow = {0.1, 0.1, -1}, raise = 0.30}

-- The bend runs from one hand over both shoulders to the other hand and back again.
local wave = Routine.new{
    id = 21, label = "Armwelle", note = "Eine Welle läuft durch beide Arme und wieder zurück.",
    beats = 8, flow = 0.6, shape = "flat",
    steps = {
        {3.5, 0.17, 0.03, turn = 0.22, heel = 0.28, span = 0.8}, {4.5, 0.17, 0.03, turn = 0.22, span = 0.8},
        left = {{0.5, 0.17, 0, turn = 0.22, span = 0.8}, {7.5, 0.17, 0, turn = 0.22, heel = 0.28, span = 0.8}},
    },
    arms = {{0, wrist}, {0.6, elbow}, {1.25, shoulder}, {1.9, flat, span = 0.6}, {5.9, flat}, {6.6, shoulder}, {7.2, elbow}, {7.7, flat},
            left = {{1.9, flat}, {2.6, shoulder}, {3.2, elbow}, {3.7, flat}, {4, wrist}, {4.6, elbow}, {5.25, shoulder}, {5.9, flat}}},
    move = function(p, beat)
        local pass = sway(beat, 8, 7.7)
        local middle = Rhythm.between(beat, 1.3, 2.3, 8, 0.6) + Rhythm.between(beat, 5.3, 6.3, 8, 0.6)
        p.transfer, p.lean = 0.42 * pass, 0.07 * sway(beat, 8, 6.9)
        p.dip, p.bow = 0.040 + 0.034 * middle + 0.010 * hit(beat), 0.02 + 0.09 * middle
        p.chest, p.shrug = 0.05 * pass, 0
        p.yaw, p.pitch, p.roll = -0.42 * sway(beat, 8, 0.2), -0.10 - 0.06 * middle, -0.06 * sway(beat, 8, 7)
        p.smile, p.brow, p.squint = 0.12, 0.10 + 0.07 * middle, 0.10
    end,
}

local open = {"upperarm_r", 0.41, -0.08, 0.16, fingers = {0.72, 0.30, 0.55}, palm = {-0.20, -0.85, 0.5}, elbow = {0.3, -0.6, -0.9}, raise = 0.05}

-- Each foot kicks across the other one and steps back home, with a small hop in between.
local toprock = Routine.new{
    id = 22, form = "low", label = "Rocking", note = "Schritt über Kreuz und zurück. Die Arme öffnen und kreuzen sich.",
    beats = 4, shape = "loose", trail = 0.04,
    steps = {
        {0, -0.05, 0.17, turn = 0.30, heel = 0.05, lift = 0.09, span = 0.55}, {1, 0.14, -0.05, turn = 0.25, heel = 0.20, lift = 0.07, span = 0.5},
        {1.5, 0.14, -0.05, turn = 0.25, span = 0.3}, {2, 0.14, -0.05, turn = 0.25, heel = 0.25, span = 0.4}, {3, 0.14, -0.05, turn = 0.25, span = 0.4},
    },
    arms = {{0.05, open}, {1.05, crossLow}, {2.05, open}, {3.05, crossHigh}},
    move = function(p, beat)
        local side = sway(beat, 4, 0.1)
        p.transfer, p.push = -0.25 * side, 0.035 * sway(beat, 2)
        p.dip, p.bow = 0.046 + 0.030 * sway(beat, 1, 0.2), 0.14 + 0.05 * sway(beat, 2, 1)
        p.chest, p.twist, p.lean = 0.20 * side, 0.16 * side, 0.05 * side
        p.pitch, p.roll, p.yaw = -0.03 - 0.06 * hit(beat, 0.1), 0.06 * side, -0.08 * side
        p.smile, p.brow, p.squint = 0.26, 0.10 + 0.08 * hit(beat, 0.1), 0.12
    end,
}

return {label = "Hip-Hop", tempo = 96, range = {84, 112}, accents = {43, 41}, bounce, wave, toprock}
