local Arms = require("games.linden.character.animation.dances.arms")
local Rhythm = require("games.linden.character.animation.dances.rhythm")
local Routine = require("games.linden.character.animation.dances.routine")
local sway, rock, hit, between, awake = Rhythm.sway, Rhythm.rock, Rhythm.hit, Rhythm.between, Rhythm.awake

-- Close, intimate hand goals kept safely clear of the trunk and head on both rigs and all body builds.
local flankLow = {"upperarm_r", 0.30, -0.34, 0.16, fingers = {0.28, -0.88, 0.38}, palm = {-0.88, -0.18, 0.44}, elbow = {0.5, 0.1, -0.9},
                  wide = {0.36, -0.32, 0.20, 0.8}}
local flankMid = {"upperarm_r", 0.32, -0.16, 0.20, fingers = {0.18, -0.54, 0.82}, palm = {-0.88, -0.22, 0.42}, elbow = {0.55, -0.3, -0.8},
                  wide = {0.38, -0.14, 0.24, 0.8}}
local invite = {"upperarm_r", 0.18, -0.06, 0.36, fingers = {-0.18, 0.28, 0.94}, palm = {-0.75, 0.42, -0.50}, elbow = {0.6, -0.85, -0.2},
                wide = {0.24, -0.04, 0.40, 0.9}}
local frameHigh = {"upperarm_r", 0.26, 0.36, 0.16, fingers = {-0.22, 0.90, 0.36}, palm = {-0.52, -0.25, 0.82}, elbow = {0.85, -0.3, 0.1}, raise = 0.20}

-- Slow forward lean toward the seated guest with downward gaze, gentle hip sway and low flank-tracing hands.
local leanIn = Routine.new{
    id = 81, label = "Vorlehnen", note = "Langsam zum Sitzenden vorlehnen, den Blick senken und die Hüfte weich wiegen.",
    form = "open", cue = 4, beats = 8, flow = 0.9, shape = "soft", trail = 0.08,
    steps = {
        {0.5, 0.20, 0.04, turn = 0.26, span = 1.0},
        {3.5, 0.20, 0.04, turn = 0.26, heel = 0.20, span = 1.2},
        {6.5, 0.20, 0.04, turn = 0.26, span = 1.2},
        left = {
            {0.5, 0.20, -0.02, turn = 0.24, span = 1.0},
            {4.5, 0.20, -0.02, turn = 0.24, heel = 0.20, span = 1.2},
            {7.2, 0.20, -0.02, turn = 0.24, span = 1.2},
        },
    },
    arms = {{0.5, flankLow}, {2.6, flankMid}, {5.0, Arms.sideLow}, {7.0, flankLow}, shift = 0},
    move = function(p, beat)
        local near = between(beat, 1.4, 5.6, 8, 1.4)
        local side = sway(beat, 8, 0.5)
        p.transfer, p.sway = 0.56 * side, 0.12 * side
        p.dip = 0.046 + 0.044 * near + 0.012 * hit(beat, 0.2)
        p.bow = 0.04 + 0.16 * near
        p.chest, p.twist, p.lean = -0.14 * side, 0.12 * side, 0.08 * side
        p.pitch = -0.04 - 0.14 * near
        p.yaw, p.roll = 0.12 * side, 0.06 * side
        p.smile, p.brow, p.squint = 0.36, 0.14 + awake(beat), 0.16
    end,
}

-- Narrow, intimate hip cradle on alternating raised heels with subtle shoulder counter-sway and warm low gaze.
local hipCradle = Routine.new{
    id = 82, label = "Hüftwiege", note = "Enger Stand auf wechselnden Ballen, die Hüfte wiegt langsam vor dem Platz.",
    form = "open", cue = 4, beats = 4, flow = 0.9, shape = "soft", trail = 0.08,
    steps = {
        {0.5, 0.19, 0.02, turn = 0.24, span = 0.9},
        {2.0, 0.19, 0.02, turn = 0.24, heel = 0.24, span = 0.9},
    },
    arms = {{0, flankLow}, {1.2, flankMid}, {2.4, Arms.sideLow}, {3.4, flankLow}},
    move = function(p, beat)
        local side = rock(beat, 4, 0.15)
        p.transfer, p.sway = 0.72 * side, 0.14 * side
        p.dip, p.bow = 0.046 + 0.016 * hit(beat, 0.2), 0.07
        p.chest, p.twist, p.lean = -0.18 * sway(beat, 4, 0.4), 0.14 * side, 0.10 * side
        p.pitch, p.yaw, p.roll = -0.10, 0.14 * side, 0.06 * side
        p.smile, p.brow, p.squint = 0.38, 0.14 + awake(beat), 0.18
    end,
}

-- Direct downward eye contact with a slow beckoning hand weave forward toward the seated guest and back.
local gazeDraw = Routine.new{
    id = 83, label = "Augenspiel", note = "Ruhiger Blick nach unten und eine langsame, lockende Handbewegung nach vorn.",
    form = "open", cue = 4, beats = 8, flow = 0.9, shape = "soft", trail = 0.08,
    steps = {
        {0.5, 0.21, 0.03, turn = 0.26, span = 1.0},
        {3.0, 0.21, 0.03, turn = 0.26, heel = 0.22, span = 1.1},
        {5.5, 0.21, 0.03, turn = 0.26, span = 1.0},
    },
    arms = {{0.4, flankLow}, {2.2, invite}, {4.4, flankMid}, {6.4, Arms.sideLow}, shift = 3},
    move = function(p, beat)
        local side = sway(beat, 8, 0.4)
        local draw = between(beat, 1.4, 4.4, 8, 1.0)
        p.transfer, p.sway = 0.62 * side, 0.11 * side
        p.dip = 0.048 + 0.024 * draw + 0.012 * hit(beat, 0.2)
        p.bow = 0.06 + 0.10 * draw
        p.chest, p.twist, p.lean = -0.16 * side, 0.12 * side, 0.08 * side
        p.pitch, p.yaw, p.roll = -0.12 - 0.06 * draw, 0.16 * side, 0.07 * side
        p.smile, p.brow, p.squint = 0.40, 0.16 + awake(beat), 0.18
    end,
}

-- Hands framing the waist and gliding slowly upward along the flanks while the hips trace tight circles.
local waistTrace = Routine.new{
    id = 84, label = "Taillenzug", note = "Die Hände fahren langsam an Taille und Schultern entlang, während die Hüfte eng kreist.",
    form = "open", cue = 4, beats = 8, flow = 0.9, shape = "soft", trail = 0.08,
    steps = {
        {0.5, 0.22, 0.02, turn = 0.28, span = 1.0},
        {3.5, 0.22, 0.02, turn = 0.28, heel = 0.22, span = 1.2},
        {6.5, 0.22, 0.02, turn = 0.28, span = 1.0},
    },
    arms = {{0.5, flankLow}, {2.6, flankMid}, {4.8, frameHigh}, {6.8, Arms.sideLow}, shift = 0},
    move = function(p, beat)
        local side = sway(beat, 4, 0.0)
        local circle = sway(beat, 4, 1.0)
        local up = between(beat, 3.8, 6.6, 8, 1.0)
        p.transfer, p.sway = 0.68 * side, 0.14 * side
        p.push, p.twist = 0.040 * circle, 0.16 * circle
        p.dip = 0.052 - 0.018 * up + 0.014 * hit(beat, 0.2)
        p.bow = 0.05 - 0.12 * up
        p.chest, p.lean = -0.18 * sway(beat, 4, 0.3), 0.10 * side
        p.pitch, p.yaw, p.roll = -0.06 + 0.10 * up, 0.14 * side, 0.05 * side
        p.smile, p.brow = 0.38, 0.15 + awake(beat)
    end,
}

-- Drops low in front of the couch, holds the low crouch with slow micro-sway and forward lean, then rises smoothly.
local lowHold = Routine.new{
    id = 85, label = "Tiefhalt", note = "Tief vor der Couch einsinken, die tiefe Haltung ruhig wiegend halten und wieder aufsteigen.",
    form = "low", cue = 4, beats = 8, flow = 0.9, shape = "soft", trail = 0.07,
    steps = {
        {0.5, 0.26, 0.02, turn = 0.34, span = 1.0},
        {3.2, 0.26, 0.02, turn = 0.34, heel = 0.20, span = 1.2},
        {6.2, 0.26, 0.02, turn = 0.34, span = 1.2},
        left = {
            {0.5, 0.26, 0.02, turn = 0.34, span = 1.0},
            {3.2, 0.26, 0.02, turn = 0.34, heel = 0.20, span = 1.2},
            {6.2, 0.26, 0.02, turn = 0.34, span = 1.2},
        },
    },
    arms = {{0.5, flankLow}, {2.8, Arms.sideLow}, {5.2, flankMid}, {7.2, flankLow}, shift = 0},
    move = function(p, beat)
        local low = between(beat, 1.4, 5.8, 8, 1.3)
        local side = sway(beat, 4, 0.3)
        p.transfer, p.sway = 0.50 * side, 0.10 * side
        p.dip = 0.050 + 0.098 * low
        p.bow = 0.06 + 0.12 * low
        p.tilt = -0.08 * low
        p.chest, p.twist, p.lean = -0.14 * side, 0.12 * side, 0.07 * side
        p.pitch = -0.08 - 0.08 * low
        p.yaw, p.roll = 0.12 * side, 0.05 * side
        p.smile, p.brow, p.squint = 0.36, 0.14 + awake(beat), 0.16
    end,
}

-- Slow lean-in with tilted head as if whispering, then peeling back into a soft chest-open arch.
local whisperArch = Routine.new{
    id = 86, label = "Flüsterbogen", note = "Mit geneigtem Kopf kurz nah heranlehnen und sich dann weich zurückbiegen.",
    form = "open", cue = 4, beats = 8, flow = 0.9, shape = "soft", trail = 0.08,
    steps = {
        {0.5, 0.20, 0.06, turn = 0.26, span = 0.9},
        {2.6, 0.20, -0.02, turn = 0.26, heel = 0.20, span = 0.9},
        {3.5, 0.20, 0.02, turn = 0.26, span = 0.8},
    },
    arms = {{0.5, flankMid}, {2.4, invite}, {4.8, Arms.side}, {6.8, flankLow}, shift = 2},
    move = function(p, beat)
        local near = between(beat, 0.8, 3.8, 8, 1.0)
        local back = between(beat, 4.2, 7.2, 8, 1.0)
        local side = rock(beat, 8, 6.0)
        p.transfer, p.sway = 0.68 * side, 0.11 * side
        p.dip = 0.046 + 0.032 * near - 0.016 * back
        p.bow = 0.16 * near - 0.14 * back
        p.chest, p.twist, p.lean = -0.16 * side, 0.14 * side, 0.08 * side
        p.pitch = -0.14 * near + 0.14 * back
        p.yaw, p.roll = 0.18 * near - 0.10 * back, 0.14 * near - 0.06 * back
        p.smile, p.brow, p.squint = 0.40, 0.16 + awake(beat), 0.14
    end,
}

-- Intimate low knee pulse right in front of the seat with gentle alternating heel lifts and close low arms.
local kneePulse = Routine.new{
    id = 87, label = "Kniewippe", note = "Tiefes, weiches Wippen in den Knien mit kleinen Fersenakzenten dicht vor dem Platz.",
    form = "low", cue = 2, beats = 4, flow = 0.85, shape = "soft", trail = 0.06,
    steps = {
        {0.5, 0.24, 0.02, turn = 0.30, span = 0.8},
        {2.0, 0.24, 0.02, turn = 0.30, heel = 0.22, span = 0.8},
    },
    arms = {{0, flankLow}, {1.2, Arms.sideLow}, {2.4, flankMid}, {3.4, flankLow}},
    move = function(p, beat)
        local side, pulse = sway(beat, 4, 0.15), hit(beat, 0.15)
        p.transfer, p.sway = 0.60 * side, 0.11 * side
        p.dip = 0.095 + 0.030 * pulse
        p.bow = 0.10 + 0.03 * pulse
        p.tilt = -0.06
        p.chest, p.twist, p.lean = -0.16 * side, 0.12 * side, 0.08 * side
        p.pitch, p.yaw, p.roll = -0.10, 0.12 * side, 0.05 * side
        p.smile, p.brow, p.squint = 0.34, 0.14 + awake(beat), 0.16
    end,
}

-- Starts deep in the knees and ripples slowly upward through hips, waist and chest while both hands glide up.
local slowRise = Routine.new{
    id = 88, label = "Aufstieg", note = "Aus der tiefen Hocke Wirbel für Wirbel hochrollen, die Hände ziehen weich mit nach oben.",
    form = "open", cue = 4, beats = 8, flow = 0.9, shape = "soft", trail = 0.08,
    steps = {
        {0.5, 0.24, 0.02, turn = 0.32, span = 1.0},
        {3.5, 0.24, 0.02, turn = 0.32, heel = 0.26, span = 1.2},
        {6.8, 0.24, 0.02, turn = 0.32, span = 1.1},
        left = {
            {0.5, 0.24, 0.02, turn = 0.32, span = 1.0},
            {3.5, 0.24, 0.02, turn = 0.32, heel = 0.26, span = 1.2},
            {6.8, 0.24, 0.02, turn = 0.32, span = 1.1},
        },
    },
    arms = {{0.5, flankLow}, {2.4, flankMid}, {4.6, frameHigh}, {6.8, Arms.sideLow}, shift = 0},
    move = function(p, beat)
        local low = between(beat, 0.2, 3.4, 8, 1.2)
        local tall = between(beat, 3.6, 6.8, 8, 1.2)
        local side = sway(beat, 8, 0.5)
        p.transfer, p.sway = 0.52 * side, 0.10 * side
        p.dip = 0.044 + 0.092 * low - 0.020 * tall
        p.push = 0.036 * low - 0.024 * tall
        p.bow = 0.12 * low - 0.14 * tall
        p.tilt = -0.07 * low + 0.06 * tall
        p.chest, p.twist, p.lean = -0.14 * side, 0.12 * side, 0.07 * side
        p.pitch = -0.10 * low + 0.14 * tall
        p.yaw, p.roll = 0.14 * side, 0.05 * side
        p.smile, p.brow = 0.38 + 0.12 * tall, 0.16 + 0.08 * tall + awake(beat)
    end,
}

return {label = "Privat", tempo = 84, range = {68, 106}, accents = {41, 42},
        leanIn, hipCradle, gazeDraw, waistTrace, lowHold, whisperArch, kneePulse, slowRise}
