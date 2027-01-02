local Arms = require("games.linden.character.animation.dances.arms")
local Rhythm = require("games.linden.character.animation.dances.rhythm")
local Routine = require("games.linden.character.animation.dances.routine")
local sway, rock, hit, awake = Rhythm.sway, Rhythm.rock, Rhythm.hit, Rhythm.awake

local reach = {"upperarm_r", 0.43, 0.24, 0.10, fingers = {0.86, 0.50, 0.10}, palm = {-0.15, -0.35, 0.92}, elbow = {0.3, -0.5, -0.8}, raise = 0.18}
local behind = {"upperarm_r", 0.28, -0.35, 0.02, fingers = {0.55, -0.82, 0.10}, palm = {-0.50, -0.3, 0.8}, elbow = {0.3, 0.1, -1}}
local over = {"upperarm_r", 0.03, 0.47, 0.13, fingers = {-0.48, 0.86, 0.15}, palm = {-0.30, -0.30, 0.9}, elbow = {1, 0, 0.1}, raise = 0.26}

-- The hips drive far to one side and the opposite arm stretches the other way, with the chest turning against them.
local hips = Routine.new{
    id = 29, form = "low", label = "Hüftschwung", note = "Breiter Stand, die Hüfte weit zur Seite. Der Arm gegenüber zieht in die Länge.",
    beats = 4, flow = 0.7, shape = "flat", trail = 0.06,
    steps = {{0.6, 0.27, 0.02, turn = 0.34, span = 0.8}, {2, 0.27, 0.02, turn = 0.30, heel = 0.42, span = 0.9}},
    arms = {{0, behind}, {1, Arms.side}, {2, reach}, {3.1, over}},
    move = function(p, beat)
        local side, accent = rock(beat, 4, 0.1), hit(beat, 0.1)
        p.transfer, p.sway = 1.05 * side, 0.15 * side
        p.twist, p.chest = 0.16 * sway(beat, 4, 0.4), -0.24 * sway(beat, 4, 0.2)
        p.lean, p.bow = 0.15 * side, 0.03 + 0.03 * accent
        p.dip = 0.050 + 0.022 * accent
        p.roll, p.yaw, p.pitch = 0.05 * side, 0.20 * side, 0.05 - 0.04 * accent
        p.smile, p.brow, p.squint = 0.30, 0.16 - 0.10 * accent, 0.12
    end,
}

local guard = {"upperarm_r", 0.10, -0.12, 0.27, fingers = {-0.35, 0.50, 0.79}, palm = {-0.90, -0.1, -0.35}, elbow = {0.8, -0.9, -0.2},
               wide = {0.14, -0.10, 0.33, 0.9}}

-- Step, kick, step, kick. The arms open wide against the kicking leg.
local kick = Routine.new{
    id = 30, label = "Kickschritt", note = "Schritt und Kick im Wechsel, die Arme weit offen.",
    beats = 4, shape = "fist", trail = 0.03,
    steps = {
        {0, 0.16, 0, turn = 0.20, span = 0.45}, {2.45, 0.15, 0.10, turn = 0.12, up = 0.20, heel = 0.30, lift = 0, span = 0.45},
        {3, 0.13, 0.42, turn = 0.10, up = 0.27, heel = 0.62, lift = 0, span = 0.45}, {3.5, 0.15, 0.10, turn = 0.12, up = 0.17, heel = 0.30, lift = 0, span = 0.45},
    },
    arms = {{0, guard, span = 0.8}, {1, Arms.sideHigh, span = 0.8}, {2, guard, span = 0.8}, {3, Arms.side, span = 0.8}},
    move = function(p, beat)
        local side, strike = rock(beat, 4, 0.75), hit(beat / 2, 0.5)
        p.transfer, p.sway = 0.72 * side, -0.04 * side
        p.dip, p.bow = 0.040 - 0.032 * strike + 0.012 * hit(beat, 0.2), 0.10 - 0.16 * strike
        p.chest, p.twist, p.push = 0.22 * side, -0.10 * side, -0.030 * strike
        p.pitch, p.roll = 0.02 + 0.06 * strike, 0.04 * side
        p.smile, p.brow, p.squint = 0.48, 0.16 + 0.12 * strike, 0.08
    end,
}

local down = {"upperarm_r", 0.16, -0.46, 0.16, fingers = {0.25, -0.92, 0.25}, palm = {-0.90, -0.15, 0.3}, elbow = {0.6, 0, -0.8}, wide = {0.24, -0.43, 0.20, 0.8}}
local through = {"upperarm_r", -0.03, -0.10, 0.42, fingers = {-0.45, 0.25, 0.86}, palm = {-0.50, -0.85, 0}, elbow = {0.9, -0.6, 0},
                 wide = {0, -0.07, 0.44, 1}}

-- Lunges from side to side under two full arm circles, then both arms shoot up twice.
local lunge = Rhythm.curve(8, {0.3, 0.85, 1, 0.95, 1.55, 0.55, 2.3, -0.85, 3, -0.95, 3.8, -0.2, 4.5, 0.62, 5.3, 0, 6.5, 0, 7.4, -0.55})
local burst = Rhythm.curve(8, {0.5, 0, 5, 0, 6, 1, 7, 1, 7.7, 0.2})
local circles = Routine.new{
    id = 31, form = "low", label = "Große Kreise", note = "Ausfallschritte zur Seite mit großen Armkreisen, dann zweimal nach oben strecken.",
    beats = 8, cue = 8, span = 0.62, release = 0.47, flow = 1, shape = "open", trail = 0.05,
    steps = {
        {0, 0.33, 0, turn = 0.45, span = 0.8}, {3, 0.15, 0, turn = 0.25, span = 0.8}, {5.1, 0.15, 0, turn = 0.25, heel = 0.02, span = 0.6},
        {6, 0.15, 0, turn = 0.25, heel = 0.40, span = 0.45}, {6.5, 0.15, 0, turn = 0.25, span = 0.45}, {7, 0.15, 0, turn = 0.25, heel = 0.40, span = 0.45},
        left = {{1, 0.15, 0, turn = 0.25, heel = 0.10, span = 0.6}, {2, 0.33, 0, turn = 0.45, span = 0.8}, {5, 0.15, 0, turn = 0.25, span = 0.8},
                {6, 0.15, 0, turn = 0.25, heel = 0.40, span = 0.45}, {6.5, 0.15, 0, turn = 0.25, span = 0.45}, {7, 0.15, 0, turn = 0.25, heel = 0.40, span = 0.45}},
    },
    arms = {
        {0.5, Arms.side}, {1.25, Arms.high}, {2, through}, {2.75, down}, {3.5, Arms.side}, {4.25, Arms.high}, {5, guard}, {6, Arms.high, span = 0.85},
        {6.5, Arms.bent, span = 0.5}, {7, Arms.high, span = 0.5}, {7.75, down},
        shift = 0,
    },
    move = function(p, beat)
        local up = burst(beat)
        local side = lunge(beat)
        p.transfer, p.sway = side, 0.06 * side
        p.dip, p.bow = 0.050 + 0.020 * math.abs(side) - 0.062 * up * hit(beat, 0, 0.7), 0.06 - 0.10 * up
        p.lean, p.chest, p.twist = 0.06 * side, -0.14 * side, 0.08 * side
        p.pitch, p.yaw, p.roll = 0.02 + 0.14 * up, 0.14 * side, 0.03 * side
        p.smile, p.brow = 0.42 + 0.20 * up, 0.20 + 0.15 * up - 0.10 * hit(beat, 0.1)
    end,
}

-- Fast energetic podium hip-bounce on alternating heels with pumping side-high arms.
local podiumBounce = Routine.new{
    id = 74, label = "Podestwippe", note = "Schnelles Hüftwippen auf den Ballen, die Arme ziehen rhythmisch seitlich hoch.",
    form = "open", cue = 4, beats = 4, flow = 0.7, shape = "open", trail = 0.04,
    steps = {
        {0.5, 0.24, 0.02, turn = 0.30, span = 0.7},
        {2.0, 0.24, 0.02, turn = 0.30, heel = 0.38, span = 0.7},
    },
    arms = {{0, Arms.side}, {1, Arms.sideHigh}, {2, reach}, {3, Arms.sideLow}},
    move = function(p, beat)
        local side, bounce = rock(beat, 4, 0.1), hit(beat, 0.1)
        p.transfer, p.sway = 0.96 * side, 0.14 * side
        p.dip, p.bow = 0.052 + 0.028 * bounce, 0.02 - 0.04 * bounce
        p.chest, p.twist, p.lean = -0.22 * side, 0.14 * side, 0.12 * side
        p.pitch, p.yaw, p.roll = 0.04 + 0.04 * bounce, 0.18 * side, 0.06 * side
        p.smile, p.brow = 0.44, 0.18 + 0.08 * bounce
    end,
}

-- Snappy club cross-step on the spot with wide open arms and crisp shoulder counter-twist.
local crossStep = Routine.new{
    id = 75, label = "Kreuzschritt", note = "Flotte Schritte im Wechsel vor und zurück mit weit geöffneten Armen.",
    form = "open", cue = 4, beats = 8, flow = 0.7, shape = "flat", trail = 0.04,
    steps = {
        {0.5, 0.14, 0.14, turn = 0.24, heel = 0.08, lift = 0.05, span = 0.7},
        {2.0, 0.24, -0.06, turn = 0.30, heel = 0.20, lift = 0.05, span = 0.7},
        {3.5, 0.18, 0.02, turn = 0.26, lift = 0.05, span = 0.7},
    },
    arms = {{0.5, Arms.side}, {2.0, Arms.sideHigh}, {4.0, guard}, {6.0, Arms.side}},
    move = function(p, beat)
        local side, pulse = rock(beat, 8, 6.0), hit(beat, 0.15)
        p.transfer, p.sway = 0.78 * side, 0.12 * side
        p.dip, p.bow = 0.046 + 0.022 * pulse, 0.04 - 0.04 * pulse
        p.chest, p.twist, p.lean = -0.24 * side, 0.16 * side, 0.09 * side
        p.pitch, p.yaw, p.roll = 0.04, 0.16 * side, 0.05 * side
        p.smile, p.brow = 0.46, 0.18 + awake(beat)
    end,
}

-- High-energy double-arm overhead pump with bouncy knee dips and alternating heel accents.
local highPump = Routine.new{
    id = 76, label = "Hochzug", note = "Beide Arme im Takt nach oben pumpen, dazu federnde Knie und Fersenakzente.",
    form = "high", cue = 4, beats = 4, flow = 0.75, shape = "open", trail = 0.04, release = 0.47,
    steps = {
        {0.5, 0.22, 0.02, turn = 0.28, span = 0.65},
        {2.0, 0.22, 0.02, turn = 0.28, heel = 0.36, span = 0.65},
    },
    arms = {{0.2, Arms.bent}, {1.2, Arms.high}, {2.2, Arms.sideHigh}, {3.2, Arms.high}, shift = 0},
    move = function(p, beat)
        local side, up = sway(beat, 4, 0.1), hit(beat, 0.15)
        p.transfer, p.sway = 0.68 * side, 0.10 * side
        p.dip, p.bow = 0.048 - 0.032 * up, 0.04 - 0.10 * up
        p.chest, p.twist, p.lean = -0.16 * side, 0.10 * side, 0.08 * side
        p.pitch, p.yaw, p.roll = 0.04 + 0.10 * up, 0.12 * side, 0.04 * side
        p.smile, p.brow = 0.50, 0.20 + 0.10 * up
    end,
}

-- Low club bounce in a wide athletic stance, pulsing on every beat with low guard and sweep arms.
local lowPulse = Routine.new{
    id = 77, label = "Tiefpuls", note = "Breiter, tiefer Stand mit sattem Wippen auf jedem Schlag und tief geführten Armen.",
    form = "low", cue = 4, beats = 4, flow = 0.75, shape = "fist", trail = 0.04,
    steps = {
        {0.5, 0.28, 0.02, turn = 0.36, span = 0.7},
        {2.0, 0.28, 0.02, turn = 0.36, heel = 0.22, span = 0.7},
    },
    arms = {{0, down}, {1, guard}, {2, Arms.sideLow}, {3, through}},
    move = function(p, beat)
        local side, beatHit = sway(beat, 4, 0.1), hit(beat, 0.15)
        p.transfer, p.sway = 0.72 * side, 0.12 * side
        p.dip, p.bow = 0.105 + 0.030 * beatHit, 0.10 + 0.04 * beatHit
        p.chest, p.twist, p.lean = -0.20 * side, 0.14 * side, 0.09 * side
        p.pitch, p.yaw, p.roll = -0.02 - 0.04 * beatHit, 0.14 * side, 0.05 * side
        p.smile, p.brow, p.squint = 0.36, 0.14 + awake(beat), 0.14
    end,
}

-- Alternating fast high-to-low arm fans above the shoulders with energetic side lunges.
local fanSway = Rhythm.curve(8, {0.1, -0.82, 1.6, 0.84, 3.6, -0.82, 5.4, 0.84, 7.2, -0.50})
local armFan = Routine.new{
    id = 78, label = "Armfächer", note = "Abwechselnd große Armbögen über die Schultern zu kräftigen Ausfallschritten.",
    form = "high", cue = 4, beats = 8, flow = 0.85, shape = "open", trail = 0.05,
    steps = {
        {0.5, 0.30, 0.02, turn = 0.40, span = 0.75},
        {4.0, 0.16, 0.02, turn = 0.26, span = 0.75},
        left = {
            {2.0, 0.30, 0.02, turn = 0.40, span = 0.75},
            {5.8, 0.16, 0.02, turn = 0.26, span = 0.75},
        },
    },
    arms = {
        {0.5, Arms.sideHigh}, {2.0, Arms.high}, {3.5, over}, {5.0, Arms.side}, {6.5, reach},
        shift = 2,
    },
    move = function(p, beat)
        local side, pulse = fanSway(beat), hit(beat, 0.1)
        p.transfer, p.sway = side, 0.10 * side
        p.dip, p.bow = 0.050 + 0.022 * math.abs(side) - 0.014 * pulse, 0.02 - 0.08 * pulse
        p.chest, p.twist, p.lean = -0.18 * side, 0.12 * side, 0.09 * side
        p.pitch, p.yaw, p.roll = 0.04 + 0.08 * pulse, 0.16 * side, 0.05 * side
        p.smile, p.brow = 0.46, 0.20 + awake(beat)
    end,
}

-- Showgirl double-kick and pose combination: step, low kick, step, high side-arm pose on raised heels.
local stageKick = Routine.new{
    id = 79, label = "Bühnenkick", note = "Schritt, lockerer Kick und hohe Seitenpose auf den Ballen im Wechsel.",
    form = "open", cue = 4, beats = 8, flow = 0.7, shape = "open", trail = 0.04,
    steps = {
        {0.5, 0.18, 0, turn = 0.24, span = 0.6},
        {2.2, 0.15, 0.12, turn = 0.16, up = 0.18, heel = 0.28, lift = 0, span = 0.55},
        {2.8, 0.14, 0.34, turn = 0.14, up = 0.22, heel = 0.50, lift = 0, span = 0.55},
        {3.5, 0.18, 0.02, turn = 0.24, span = 0.6},
    },
    arms = {{0.5, guard}, {2.2, Arms.sideHigh}, {4.0, Arms.side}, {6.2, Arms.high}},
    move = function(p, beat)
        local side = rock(beat, 8, 6.2)
        local strike = hit(beat / 4, 0.65)
        p.transfer, p.sway = 0.74 * side, 0.08 * side
        p.dip, p.bow = 0.046 - 0.024 * strike + 0.014 * hit(beat, 0.15), 0.06 - 0.14 * strike
        p.chest, p.twist, p.lean = -0.20 * side, 0.12 * side, 0.07 * side
        p.pitch, p.yaw, p.roll = 0.04 + 0.08 * strike, 0.14 * side, 0.04 * side
        p.smile, p.brow = 0.48, 0.18 + 0.10 * strike
    end,
}

return {label = "Gogo", tempo = 128, range = {108, 140}, accents = {41, 43},
        hips, kick, circles, podiumBounce, crossStep, highPump, lowPulse, armFan, stageKick}
