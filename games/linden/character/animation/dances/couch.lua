local Arms = require("games.linden.character.animation.dances.arms")
local Rhythm = require("games.linden.character.animation.dances.rhythm")
local Routine = require("games.linden.character.animation.dances.routine")
local sway, rock, hit, between, awake = Rhythm.sway, Rhythm.rock, Rhythm.hit, Rhythm.between, Rhythm.awake

-- Slow whisper-close couch/booth hand goals, clear of torso and head on all builds.
local hipRest = {"upperarm_r", 0.31, -0.34, 0.16, fingers = {0.30, -0.88, 0.36}, palm = {-0.88, -0.18, 0.44}, elbow = {0.5, 0.1, -0.9},
                 wide = {0.37, -0.32, 0.20, 0.8}}
local softReach = {"upperarm_r", 0.20, -0.08, 0.36, fingers = {-0.14, 0.22, 0.96}, palm = {-0.70, 0.48, -0.52}, elbow = {0.6, -0.85, -0.2},
                   wide = {0.26, -0.06, 0.40, 0.9}}
local ribGlide = {"upperarm_r", 0.32, -0.14, 0.20, fingers = {0.20, -0.48, 0.85}, palm = {-0.88, -0.20, 0.42}, elbow = {0.55, -0.35, -0.75},
                  wide = {0.38, -0.12, 0.24, 0.8}}
local browFrame = {"upperarm_r", 0.28, 0.34, 0.18, fingers = {-0.20, 0.88, 0.42}, palm = {-0.52, -0.26, 0.80}, elbow = {0.85, -0.35, 0.1}, raise = 0.18}

-- Small forward step toward the couch, lingering hip sway with downward gaze, and slow step back.
local approach = Routine.new{
    id = 89, label = "Nähern", note = "Ein kleiner Schritt näher zur Couch, ruhiges Wiegen mit Blick nach unten und sanft zurück.",
    form = "open", cue = 4, beats = 8, flow = 0.9, shape = "soft", trail = 0.08,
    steps = {
        {0.6, 0.18, 0.12, turn = 0.24, heel = 0.10, lift = 0.05, span = 0.8},
        {2.2, 0.18, 0.12, turn = 0.24, heel = 0.22, span = 0.9},
        {3.6, 0.20, -0.04, turn = 0.26, lift = 0.05, span = 0.8},
    },
    arms = {{0.5, hipRest}, {2.6, softReach}, {5.0, Arms.sideLow}, {7.0, hipRest}, shift = 2},
    move = function(p, beat)
        local side = rock(beat, 8, 6.2)
        local close = between(beat, 1.0, 4.6, 8, 1.1)
        p.transfer, p.sway = 0.68 * side, 0.12 * side
        p.dip = 0.048 + 0.028 * close + 0.012 * hit(beat, 0.2)
        p.bow = 0.04 + 0.14 * close
        p.chest, p.twist, p.lean = -0.16 * side, 0.12 * side, 0.08 * side
        p.pitch = -0.06 - 0.12 * close
        p.yaw, p.roll = 0.14 * side, 0.06 * side
        p.smile, p.brow, p.squint = 0.38, 0.14 + awake(beat), 0.16
    end,
}

-- Soft alternating forward reaches with open palms, swaying close over the knees with warm teasing expression.
local flatter = Routine.new{
    id = 90, label = "Schmeicheln", note = "Weiche, abwechselnde Handbewegungen nach vorn mit ruhigem Wiegen über den Knien.",
    form = "open", cue = 4, beats = 8, flow = 0.9, shape = "soft", trail = 0.08,
    steps = {
        {0.5, 0.22, 0.03, turn = 0.28, span = 1.0},
        {3.5, 0.22, 0.03, turn = 0.28, heel = 0.22, span = 1.2},
        {6.5, 0.22, 0.03, turn = 0.28, span = 1.0},
    },
    arms = {{0.5, softReach}, {2.6, ribGlide}, {4.8, Arms.side}, {6.8, hipRest}, shift = 4},
    move = function(p, beat)
        local side = sway(beat, 8, 0.4)
        p.transfer, p.sway = 0.62 * side, 0.12 * side
        p.dip, p.bow = 0.052 + 0.016 * hit(beat, 0.2), 0.10
        p.chest, p.twist, p.lean = -0.18 * sway(beat, 4, 0.3), 0.14 * side, 0.08 * side
        p.pitch, p.yaw, p.roll = -0.12, 0.16 * side, 0.07 * side
        p.smile, p.brow, p.squint = 0.42, 0.16 + awake(beat), 0.16
    end,
}

-- Tight, slow pelvis circles with minimal footprint and low framing hands at the hips.
local tightCircle = Routine.new{
    id = 91, label = "Engkreis", note = "Kleine, langsame Beckenkreise auf der Stelle mit tief ruhenden Händen an den Seiten.",
    form = "open", cue = 4, beats = 4, flow = 0.9, shape = "soft", trail = 0.08,
    steps = {
        {0.5, 0.20, 0.01, turn = 0.26, heel = 0.16, span = 0.9},
        {2.0, 0.20, 0.01, turn = 0.26, heel = 0.04, span = 0.9},
    },
    arms = {{0, hipRest}, {1.2, ribGlide}, {2.4, hipRest}, {3.4, Arms.sideLow}},
    move = function(p, beat)
        local side = sway(beat, 4, 0.0)
        local front = sway(beat, 4, 1.0)
        p.transfer, p.sway = 0.68 * side, 0.15 * side
        p.push, p.twist = 0.044 * front, 0.18 * front
        p.tilt = -0.05 * front
        p.dip, p.bow = 0.054 + 0.014 * hit(beat, 0.2), 0.08 - 0.04 * front
        p.chest, p.lean = -0.18 * sway(beat, 4, 0.3), 0.09 * side
        p.pitch, p.yaw, p.roll = -0.10, 0.12 * side, 0.05 * side
        p.smile, p.brow, p.squint = 0.36, 0.14 + awake(beat), 0.18
    end,
}

-- Deep knee sink while leaning forward with steady eye contact, hands sweeping gently outward and back.
local lowGaze = Routine.new{
    id = 92, label = "Tiefblick", note = "Tief in die Knie sinken, vorgebeugt den Blick halten und die Arme ruhig öffnen.",
    form = "low", cue = 4, beats = 8, flow = 0.9, shape = "soft", trail = 0.08,
    steps = {
        {0.5, 0.26, 0.02, turn = 0.34, span = 1.0},
        {3.5, 0.26, 0.02, turn = 0.34, heel = 0.20, span = 1.2},
        {6.5, 0.26, 0.02, turn = 0.34, span = 1.2},
        left = {
            {0.5, 0.26, 0.02, turn = 0.34, span = 1.0},
            {3.5, 0.26, 0.02, turn = 0.34, heel = 0.20, span = 1.2},
            {6.5, 0.26, 0.02, turn = 0.34, span = 1.2},
        },
    },
    arms = {{0.5, hipRest}, {2.6, Arms.sideLow}, {5.0, Arms.side}, {7.0, hipRest}, shift = 0},
    move = function(p, beat)
        local low = between(beat, 1.2, 5.8, 8, 1.4)
        local side = sway(beat, 8, 0.4)
        p.transfer, p.sway = 0.48 * side, 0.10 * side
        p.dip = 0.048 + 0.102 * low
        p.bow = 0.06 + 0.14 * low
        p.tilt = -0.07 * low
        p.chest, p.twist, p.lean = -0.14 * side, 0.10 * side, 0.07 * side
        p.pitch = -0.08 - 0.10 * low
        p.yaw, p.roll = 0.14 * side, 0.05 * side
        p.smile, p.brow, p.squint = 0.38, 0.14 + awake(beat), 0.18
    end,
}

-- Slow alternating shoulder dip and head tilt toward the guest, stepping softly on the balls of the feet.
local shoulderTilt = Routine.new{
    id = 93, label = "Schulterneige", note = "Langsames Neigen von Schulter und Kopf zum Gast auf weichen Ballenschritten.",
    form = "open", cue = 4, beats = 8, flow = 0.9, shape = "soft", trail = 0.08,
    steps = {
        {0.5, 0.21, 0.02, turn = 0.26, heel = 0.18, span = 1.0},
        {3.5, 0.21, 0.02, turn = 0.26, heel = 0.06, span = 1.0},
        {6.0, 0.21, 0.02, turn = 0.26, heel = 0.20, span = 1.0},
    },
    arms = {{0.5, ribGlide}, {2.5, browFrame}, {4.5, hipRest}, {6.5, Arms.sideLow}, shift = 4},
    move = function(p, beat)
        local side = rock(beat, 8, 0.3)
        p.transfer, p.sway = 0.66 * side, 0.12 * side
        p.dip, p.bow = 0.046 + 0.016 * hit(beat, 0.2), 0.08
        p.chest, p.twist, p.lean = 0.18 * side, -0.10 * side, 0.12 * side
        p.pitch, p.yaw, p.roll = -0.08, -0.18 * side, 0.14 * side
        p.smile, p.brow, p.squint = 0.40, 0.16 + awake(beat), 0.16
    end,
}

-- Lingering low-mid hold with subtle breathing sway, one hand raised softly near shoulder level and the other low.
local holdMoment = Routine.new{
    id = 94, label = "Haltemoment", note = "Ruhiges Innehalten in halbtiefer Position mit leisem Atemwiegen und gehobenem Arm.",
    form = "open", cue = 4, beats = 8, flow = 0.9, shape = "soft", trail = 0.08,
    steps = {
        {0.5, 0.22, 0.02, turn = 0.28, heel = 0.18, span = 1.1},
        {4.5, 0.22, 0.02, turn = 0.28, heel = 0.18, span = 1.1},
        left = {
            {0.5, 0.22, -0.02, turn = 0.26, span = 1.1},
            {4.5, 0.22, -0.02, turn = 0.26, heel = 0.16, span = 1.1},
        },
    },
    arms = {
        {0.5, browFrame}, {4.5, Arms.sideHigh}, {7.0, ribGlide},
        left = {{0.5, hipRest}, {4.5, Arms.sideLow}, {7.0, hipRest}},
    },
    move = function(p, beat)
        local breath = sway(beat, 8, 0.5)
        p.transfer, p.sway = 0.42 * breath, 0.08 * breath
        p.dip, p.bow = 0.068 + 0.014 * breath, 0.07 - 0.04 * breath
        p.chest, p.twist, p.lean = -0.14 * breath, 0.08 * breath, 0.06 * breath
        p.pitch, p.yaw, p.roll = -0.08 + 0.04 * breath, 0.14 * breath, 0.06 * breath
        p.smile, p.brow, p.squint = 0.40, 0.16 + awake(beat), 0.16
    end,
}

-- Deep fluid drop-and-roll arc: sinking low, sweeping both arms out to the sides, and gliding back up into an arch.
local glideArc = Routine.new{
    id = 95, label = "Gleitbogen", note = "Tief absinken, beide Arme weich zur Seite öffnen und in einem Bogen wieder aufsteigen.",
    form = "low", cue = 4, beats = 8, flow = 0.9, shape = "soft", trail = 0.08,
    steps = {
        {0.5, 0.26, 0.02, turn = 0.34, span = 1.0},
        {3.5, 0.26, 0.02, turn = 0.34, heel = 0.24, span = 1.3},
        {6.6, 0.26, 0.02, turn = 0.34, span = 1.2},
        left = {
            {0.5, 0.26, 0.02, turn = 0.34, span = 1.0},
            {3.5, 0.26, 0.02, turn = 0.34, heel = 0.24, span = 1.3},
            {6.6, 0.26, 0.02, turn = 0.34, span = 1.2},
        },
    },
    arms = {{0.5, hipRest}, {2.6, Arms.sideLow}, {4.8, Arms.side}, {6.8, browFrame}, shift = 0},
    move = function(p, beat)
        local drop = between(beat, 1.0, 4.6, 8, 1.3)
        local arch = between(beat, 4.8, 7.6, 8, 1.1)
        local side = sway(beat, 8, 0.4)
        p.transfer, p.sway = 0.50 * side, 0.10 * side
        p.dip = 0.048 + 0.096 * drop - 0.018 * arch
        p.bow = 0.12 * drop - 0.16 * arch
        p.tilt = -0.07 * drop + 0.06 * arch
        p.chest, p.twist, p.lean = -0.14 * side, 0.10 * side, 0.07 * side
        p.pitch = -0.10 * drop + 0.14 * arch
        p.yaw, p.roll = 0.14 * side, 0.05 * side
        p.smile, p.brow = 0.38 + 0.12 * arch, 0.16 + 0.08 * arch + awake(beat)
    end,
}

-- Slow step back from the couch, lingering over-the-shoulder gaze and a final graceful arm sweep.
local partingGaze = Routine.new{
    id = 96, label = "Abschiedsblick", note = "Langsam einen Schritt zurücksetzen, über die Schulter blicken und den Arm ausklingen lassen.",
    form = "open", cue = 4, beats = 8, flow = 0.9, shape = "soft", trail = 0.08,
    steps = {
        {0.5, 0.20, -0.08, turn = 0.26, heel = 0.18, lift = 0.05, span = 0.8},
        {2.2, 0.20, -0.08, turn = 0.26, heel = 0.24, span = 0.9},
        {3.6, 0.18, 0.04, turn = 0.24, lift = 0.05, span = 0.8},
    },
    arms = {{0.5, ribGlide}, {2.8, Arms.side}, {5.2, Arms.sideLow}, {7.0, hipRest}, shift = 2},
    move = function(p, beat)
        local side = rock(beat, 8, 6.2)
        local glance = between(beat, 2.2, 5.8, 8, 1.1)
        p.transfer, p.sway = 0.66 * side, 0.12 * side
        p.dip, p.bow = 0.046 + 0.014 * hit(beat, 0.2), 0.02 - 0.06 * glance
        p.chest, p.twist, p.lean = -0.22 * glance - 0.10 * side, 0.14 * side, 0.08 * side
        p.pitch, p.yaw, p.roll = 0.02 - 0.06 * glance, -0.34 * glance + 0.10 * side, 0.08 * glance
        p.smile, p.brow, p.squint = 0.42, 0.16 + awake(beat), 0.14
    end,
}

return {label = "Sofa", tempo = 80, range = {64, 100}, accents = {41, 42},
        approach, flatter, tightCircle, lowGaze, shoulderTilt, holdMoment, glideArc, partingGaze}
