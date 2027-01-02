local Arms = require("games.linden.character.animation.dances.arms")
local Rhythm = require("games.linden.character.animation.dances.rhythm")
local Routine = require("games.linden.character.animation.dances.routine")
local sway, hit, between = Rhythm.sway, Rhythm.hit, Rhythm.between

local thumb = {"upperarm_r", 0.10, -0.20, 0.27, fingers = {-0.45, 0.14, 0.88}, palm = {-0.85, 0, -0.5}, elbow = {0.9, -0.5, -0.6}, raise = 0.10,
               wide = {0.16, -0.16, 0.33, 0.9}}
local thumbUp = {"upperarm_r", 0.08, -0.06, 0.28, fingers = {-0.45, 0.14, 0.88}, palm = {-0.85, 0, -0.5}, elbow = {1, -0.3, -0.5}, raise = 0.18,
                 wide = {0.13, -0.04, 0.33, 1}}

-- Elbows out, thumbs up and stiff hips. The head pecks along, always a little late.
local dad = Routine.new{
    id = 32, label = "Papa-Tanz", note = "Daumen hoch, Ellenbogen raus, und der Kopf nickt etwas zu spät.",
    beats = 4, shape = "thumb",
    steps = {{0.3, 0.19, 0.02, turn = 0.42, lift = 0.05, span = 0.5}, {1.35, 0.13, 0.02, turn = 0.42, heel = 0.10, lift = 0.05, span = 0.5}},
    arms = {{0.2, thumbUp, span = 0.7}, {1.2, thumb, span = 0.6}, {2.2, thumbUp, span = 0.7}, {3.2, thumb, span = 0.6}, shift = 1},
    move = function(p, beat)
        local side, peck = Rhythm.rock(beat, 4, 0.6), hit(beat, 0.38, 2)
        p.transfer, p.dip = -0.42 * side, 0.034 + 0.030 * hit(beat, 0.22)
        p.bow, p.push = 0.10 - 0.04 * peck, -0.015
        p.twist, p.chest = 0.10 * side, 0.10 * side
        p.pitch, p.roll = 0.10 - 0.26 * peck, 0.05 * side
        p.smile, p.brow, p.squint = 0.85, 0.32 + 0.14 * peck, 0.22
    end,
}

-- Two claps miss the beat, a look down at the feet, a step the wrong way and a hasty correction.
local doubt = Rhythm.curve(8, {0, 0, 2.4, 0.05, 3.4, 1, 5.2, 1, 6.2, 0.1, 7, 0})
local off = Routine.new{
    id = 33, label = "Neben dem Takt", note = "Klatscht daneben, schaut auf die Füße, verbessert sich und strahlt.",
    beats = 8, shape = "flat",
    steps = {
        {0.4, 0.18, 0, turn = 0.20, span = 0.5}, {3.3, 0.10, 0.02, turn = 0.05, heel = 0.12, span = 0.7}, {4.6, 0.20, 0.07, turn = 0.35, span = 0.4},
        {5.5, 0.13, 0, turn = 0.15, lift = 0.05, span = 0.35},
        left = {{1.9, 0.12, 0.03, turn = 0.05, heel = 0.15, span = 0.6}, {3.9, 0.12, 0.03, turn = 0.05, span = 0.3},
                {5.05, 0.15, -0.04, turn = 0.10, span = 0.4}, {6.6, 0.17, 0, turn = 0.20, span = 0.5}},
    },
    arms = {
        {0.55, Arms.clapOpen}, {0.85, Arms.clap}, {1.3, Arms.clapOpen}, {2.35, Arms.clap, span = 0.5}, {3.3, Arms.fore}, {5, Arms.fore}, {5.9, Arms.clapOpen},
        {6.3, Arms.clap}, {6.8, Arms.clapOpen}, {7.15, Arms.clap}, {7.7, Arms.clapOpen},
        left = {
            {0.55, Arms.catchOpen}, {0.85, Arms.catch}, {1.3, Arms.catchOpen}, {2.35, Arms.catch, span = 0.5}, {3.5, Arms.low}, {5, Arms.fore}, {5.9, Arms.catchOpen},
            {6.3, Arms.catch}, {6.8, Arms.catchOpen}, {7.15, Arms.catch}, {7.7, Arms.catchOpen},
        },
    },
    move = function(p, beat)
        local lost = doubt(beat)
        local side = sway(beat, 4, 0.9)
        p.transfer = 0.26 * side * (1 - lost) + 0.25 * between(beat, 4.5, 5.2, 8, 0.4) - 0.42 * between(beat, 2.5, 4.1, 8, 0.5)
        p.dip, p.bow = 0.026 + 0.018 * hit(beat, 0.4) * (1 - lost), 0.05 + 0.10 * lost
        p.chest, p.lean = 0.07 * side * (1 - lost), 0.04 * side
        p.pitch, p.yaw, p.roll = 0.06 - 0.56 * lost, 0.14 * between(beat, 3.4, 5, 8, 0.6), 0.09 * side
        p.smile, p.brow, p.squint = 0.70 - 0.62 * lost, 0.25 + 0.45 * lost, 0.05 + 0.20 * lost
    end,
}

local nape = {"eye_r", 0.13, 0.035, -0.11, along = 0.9, fingers = {-0.50, 0.95, -0.28}, palm = {-0.80, -0.45, 0.35}, elbow = {1, 0.05, 0.25}, raise = 0.18}
local function spray(angle)
    local s, c = math.sin(angle), math.cos(angle)
    return {"upperarm_r", 0.47 * s, -0.02, 0.06 + 0.44 * c, fingers = {s, 0.04, c}, palm = {-c, -0.2, s}, elbow = {0.5, -1, -0.5}, forward = 0.08 * c}
end
local start, one, two, three, last = spray(-0.25), spray(0.15), spray(0.55), spray(0.95), spray(1.35)

-- One hand behind the head, the other arm ticks outwards and whirrs back like a lawn sprinkler.
local turning = Rhythm.curve(8, {0, 1, 5.5, -1, 6, -1, 7.4, 1})
local sprinkler = Routine.new{
    id = 34, label = "Rasensprenger", note = "Eine Hand am Hinterkopf, der andere Arm ruckt nach außen und schnurrt zurück.",
    beats = 8, shape = {l = "soft", r = "flat"},
    steps = {
        {3, 0.17, 0, turn = 0.30, heel = 0.16, lift = 0, span = 0.5}, {4, 0.17, 0, turn = 0.30, span = 0.5},
        left = {{1, 0.17, 0, turn = 0.20, heel = 0.16, span = 0.5}, {2, 0.17, 0, turn = 0.20, span = 0.5},
                {6.6, 0.17, 0, turn = 0.20, heel = 0.16, span = 0.6}, {7.4, 0.17, 0, turn = 0.20, span = 0.5}},
    },
    arms = {
        {1, one, span = 0.3}, {2, two, span = 0.3}, {3, three, span = 0.3}, {4, last, span = 0.3}, {7.6, start, span = 2.2},
        left = {{0, nape}},
    },
    move = function(p, beat)
        local way, tick = turning(beat), hit(beat, 0.1, 2) * between(beat, 0.5, 4.6, 8, 0.5)
        p.chest, p.twist, p.yaw = 0.30 * way, 0.08 * way, 0.12 * way
        p.transfer, p.dip = -0.30 * way, 0.028 + 0.026 * tick
        p.bow, p.pitch = 0.03 + 0.04 * tick, 0.05 - 0.12 * tick
        p.roll, p.smile, p.brow = -0.06 * way, 0.78, 0.30 + 0.20 * tick
    end,
}

return {label = "Unbeholfen", tempo = 112, range = {92, 136}, accents = {41, 42}, dad, off, sprinkler}
