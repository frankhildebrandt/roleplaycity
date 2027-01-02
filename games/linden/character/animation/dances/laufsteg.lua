local Arms = require("games.linden.character.animation.dances.arms")
local Rhythm = require("games.linden.character.animation.dances.rhythm")
local Routine = require("games.linden.character.animation.dances.routine")
local ease = require("games.linden.ease")
local rock, hit, between, awake = Rhythm.rock, Rhythm.hit, Rhythm.between, Rhythm.awake

local ahead = {"upperarm_r", 0.05, -0.44, 0.22, fingers = {0.02, -0.72, 0.70}, palm = {-0.95, -0.1, 0.1}, elbow = {0.45, -0.2, -0.9},
               wide = {0.18, -0.38, 0.26, 0.7}}
local back = {"upperarm_r", 0.10, -0.49, -0.10, fingers = {0.05, -0.98, 0.1}, palm = {-0.95, -0.1, 0.2}, elbow = {0.45, -0.2, -0.9},
              wide = {0.22, -0.42, -0.06, 0.7}}

-- Sideways and forward way of the hips and the turn of the pelvis that lengthens each step.
local hips = Rhythm.curve(8, {0.1, -0.55, 1.0, 0.50, 2.0, -0.60, 2.8, -0.95, 4.1, -0.95, 5.3, 0.50, 6.3, -0.60, 7.0, -0.95})
local way = Rhythm.curve(8, {0.1, -0.07, 1.0, 0.11, 2.0, 0.22, 2.8, 0.25, 4.2, 0.24, 5.3, 0.06, 6.3, -0.06, 7.0, -0.08})
local stride = Rhythm.curve(8, {0, 0, 0.7, 0.15, 1.7, -0.15, 2.8, -0.05, 4.2, 0, 5.0, -0.12, 5.9, 0.12, 7.0, 0.04})

-- Two steps ahead on a line, a pose over the front leg, two steps back and a pose again.
local walk = Routine.new{
    id = 104, form = "open", cue = 4, label = "Laufschritt",
    note = "Zwei Schritte vor auf einer Linie, Pose mit der Hand an der Hüfte, zwei Schritte zurück.",
    beats = 8, flow = 0.45, shape = "soft", trail = 0.05, span = 0.48,
    steps = {
        {0.6, 0.06, 0.12, turn = 0.08, span = 0.75}, {2.6, 0.17, 0.16, turn = 0.34, heel = 0.45, span = 0.7},
        {5.0, 0.06, 0.06, turn = 0.10, span = 0.8}, {6.9, 0.16, 0.02, turn = 0.34, heel = 0.45, span = 0.7},
        left = {{1.65, 0.06, 0.26, turn = 0.10, span = 0.8}, {5.95, 0.06, -0.08, turn = 0.12, span = 0.8}},
    },
    arms = {
        {0.6, back}, {1.6, ahead}, {2.7, Arms.waist}, {4.1, Arms.waist}, {5.0, ahead}, {5.9, back}, {7.0, Arms.drift},
        left = {{0.6, ahead}, {1.6, back}, {2.7, Arms.drift}, {4.1, Arms.drift}, {5.0, back}, {5.9, ahead}, {7.0, Arms.waist}, {7.9, Arms.waist}},
    },
    move = function(p, beat)
        local pose = between(beat, 2.3, 4.2, 8, 0.6) + between(beat, 6.6, 8.1, 8, 0.6)
        local glance = between(beat, 2.7, 4.3, 8, 0.5) - between(beat, 6.9, 8.1, 8, 0.5)
        p.transfer, p.push = hips(beat), way(beat)
        p.sway = 0.05 * hips(beat) - 0.03 * pose
        p.twist, p.chest = stride(beat), -0.9 * stride(beat - 0.15) + 0.10 * pose
        p.dip, p.arch = 0.016 * (1 - pose), 0.05 + 0.06 * pose
        p.lean = -0.05 * hips(beat - 0.2)
        p.pitch, p.yaw, p.roll = 0.05, 0.32 * glance, 0.04 * glance
        p.smile, p.brow, p.squint = 0.22 + 0.14 * pose, 0.12 + 0.08 * pose + awake(beat), 0.08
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
    arms = {{0.1, Arms.drift}, {1.2, Arms.low}, {2.1, Arms.drift}, {3.2, Arms.low}, shift = 0},
    move = function(p, beat)
        local side, sink = rock(beat, 4, 0.20), hit(beat, 0.08)
        local pop = hit(beat, 0.24)
        p.transfer, p.sway = 0.36 * side, 0.05 * side
        p.dip = 0.068 + 0.038 * sink
        p.bow, p.arch = 0.12 + 0.08 * sink, 0.12 * pop - 0.12 * sink
        p.lean, p.twist = -0.06 * side, 0.08 * side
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
    carry = {out = 0.146, turn = 0.26},
    arms = {
        {0.2, Arms.drift}, {1.5, Arms.open}, {3.0, Arms.rise}, {4.6, Arms.high}, {6.2, Arms.rise}, {7.6, Arms.open},
        shift = 0,
    },
    move = function(p, beat)
        local side = rock(beat, 8, 0.30)
        local up = between(beat, 2.4, 7.2, 8, 1.0)
        p.transfer, p.sway = 0.52 * side * (1 - 0.35 * up), 0.06 * side
        p.dip = 0.052 - 0.028 * up
        p.bow, p.arch = 0.08 - 0.12 * up, 0.22 * up
        p.lean, p.twist = -0.06 * side, 0.06 * side
        p.pitch = 0.04 + 0.12 * up
        p.yaw, p.roll = 0.10 * side, 0.03 * side
        p.smile, p.brow = 0.46 + 0.10 * up, 0.14 + 0.18 * up - 0.10 * hit(beat, 0.12)
    end,
}

-- Each push lasts this long and lands a little after its beat. The turn ends just before the foot carries again.
local push, land, still = 0.62, 0.12, 0.09

-- Quarters of the turn done at a beat, one for every push.
local function quarters(beat)
    local count = 0
    for i = 1, 4 do count = count + ease((beat - 1 - i - land + push) / (push - still)) end
    return count
end

local paddle = {}
for i = 1, 4 do paddle[i] = {i + 1 + land, 0.20, 0.03, turn = 0.20, heel = 0.10, lift = 0.05, span = push} end
paddle[4].heel = 0

-- A whole turn to the left on the ball of the right foot. The left one pushes off four times and the figure turns only
-- while it is in the air. Then the weight settles on the left leg for a look back.
local turn = Routine.new{
    id = 107, form = "open", cue = 8, label = "Drehstand",
    note = "In vier kleinen Abstößen einmal um sich selbst drehen, dann auf einem Bein ankommen.",
    beats = 8, flow = 0.6, shape = "soft", trail = 0.05, span = 0.50, release = 0.37,
    steps = {
        {1.3, 0, 0, axis = 1, turn = 0, heel = 0.14, span = 0.6}, {5.3, 0, 0, axis = 1, turn = 0, heel = 0.14, span = 0.4},
        {6.4, 0.15, 0.06, turn = 0.34, heel = 0.42, span = 0.8},
        left = paddle,
    },
    arms = {
        {0.4, Arms.drift}, {2.0, Arms.fore}, {3.4, Arms.high, span = 1.4}, {5.2, Arms.high}, {6.8, Arms.open},
        left = {{0.2, Arms.waist}, {2.0, Arms.open}, {3.4, Arms.fore}, {5.2, Arms.fore}, {6.6, Arms.waist}},
    },
    move = function(p, beat)
        local round, pose = between(beat, 1.6, 5.4, 8, 0.6), between(beat, 5.9, 8.7, 8, 0.9)
        p.spin = math.pi / 2 * quarters(beat)
        p.transfer = -1.05 * pose
        p.sway, p.twist = -0.05 * pose, -0.08 * pose
        p.dip = 0.020 * round * hit(beat, 0.05) + 0.030 * between(beat, 5.4, 6.2, 8, 0.4)
        p.arch, p.lean = 0.07 * round + 0.05 * pose, 0.06 * pose
        p.chest = 0.10 * round + 0.12 * pose
        p.pitch, p.yaw, p.roll = 0.05 * round, 0.26 * round - 0.34 * between(beat, 6.4, 8.6, 8, 0.7), 0.05 * pose
        p.smile, p.brow = 0.34 + 0.10 * pose, 0.16 + 0.10 * pose
    end,
}

-- The hips swing like a pendulum, each beat a tap of the free heel.
local swing = Routine.new{
    id = 108, form = "open", cue = 2, label = "Pendel",
    note = "Die Hüfte pendelt weit, auf jeden Schlag tippt die freie Ferse.",
    beats = 4, flow = 0.60, shape = "soft", trail = 0.04, span = 0.48,
    carry = {out = 0.138, turn = 0.24},
    arms = {{0.1, Arms.drift}, {1.1, Arms.open}, {2.1, Arms.drift}, {3.1, Arms.open}, shift = 2},
    move = function(p, beat)
        local side = rock(beat, 4, 0.10)
        p.transfer, p.sway = 0.80 * side, 0.08 * side
        p.dip = 0.036 + 0.020 * hit(beat, 0.10)
        p.bow, p.chest = 0.04, 0.10 * side
        p.lean, p.twist = -0.10 * side, 0.08 * side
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
    carry = {out = 0.154, turn = 0.28},
    arms = {
        {0.2, Arms.sideLow}, {1.6, Arms.side}, {3.2, Arms.sideHigh}, {4.2, Arms.sideLow}, {5.6, Arms.side}, {7.2, Arms.sideHigh},
        left = {{0.2, Arms.side}, {1.6, Arms.sideHigh}, {3.2, Arms.side}, {4.2, Arms.sideLow}, {5.6, Arms.sideHigh}, {7.2, Arms.side}},
    },
    move = function(p, beat)
        local side = rock(beat, 8, 0.20)
        local offer = between(beat, 0.5, 3.4, 8, 0.8) - between(beat, 4.5, 7.4, 8, 0.8)
        p.transfer, p.sway = 0.70 * side, 0.08 * side
        p.arch = 0.14 * math.abs(offer)
        p.bow, p.dip = -0.02 * math.abs(offer), 0.038 + 0.014 * hit(beat, 0.10)
        p.lean, p.twist = -0.14 * side, 0.10 * side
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
    carry = {out = 0.13, turn = 0.2},
    arms = {{0.1, crossLow}, {1.1, Arms.open}, {2.1, crossHigh}, {3.1, Arms.open}, shift = 2},
    move = function(p, beat)
        local side, shut = rock(beat, 4, 0.15), hit(beat, 0.20)
        p.transfer, p.sway = 0.52 * side, 0.05 * side
        p.dip = 0.034 + 0.016 * hit(beat, 0.10)
        p.bow, p.arch = 0.06, -0.16 * shut
        p.lean, p.twist = -0.06 * side, 0.12 * side
        p.pitch = 0.03 - 0.05 * shut
        p.yaw, p.roll = 0.10 * side, 0.04 * side
        p.smile, p.brow = 0.36, 0.14 + 0.12 * shut - 0.08 * hit(beat, 0.12)
    end,
}

return {label = "Laufsteg", tempo = 96, range = {88, 112}, accents = {41, 43}, walk, squat, rise, turn, swing, display, cross}
