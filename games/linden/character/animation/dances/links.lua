local Arms = require("games.linden.character.animation.dances.arms")
local Rhythm = require("games.linden.character.animation.dances.rhythm")
local Routine = require("games.linden.character.animation.dances.routine")
local between, curve, hit = Rhythm.between, Rhythm.curve, Rhythm.hit

-- Short moves that play once. An accent fits in front of every dance and leads back to the same form. The others lead
-- from one form to the next, so arms, hips and feet arrive where the following dance picks them up.

local wound = {"upperarm_r", 0.36, -0.14, 0.20, fingers = {0.70, 0.05, 0.60}, palm = {-0.45, -0.75, 0.3}, elbow = {0.4, -0.5, -0.8}}
local gathered = {"upperarm_r", 0.03, -0.20, 0.32, fingers = {-0.55, 0.30, 0.78}, palm = {-0.60, -0.45, -0.66}, elbow = {0.8, -0.9, -0.1},
                  wide = {0.07, -0.16, 0.38, 1}}
local gatheredLow = {"upperarm_r", 0.05, -0.30, 0.30, fingers = {-0.53, -0.10, 0.84}, palm = {-0.60, -0.45, -0.66}, elbow = {0.8, -0.9, -0.1},
                     wide = {0.10, -0.27, 0.36, 1}}

-- One full turn to the left on the ball of the right foot, which stands right below the axis. The other foot waits at
-- the calf. The arms wind up, close to gain speed and open to stop.
local function way(beat)
    local t = math.max(0, math.min(1, (beat - 1) / 2.2))
    return t * t * (3 - 2 * t)
end

local turn = Routine.new{
    id = 41, from = "any", to = "any", label = "Drehung", note = "Einmal um die eigene Achse.",
    beats = 4, span = 0.42, release = 0.40, shape = "soft", trail = 0.03,
    steps = {
        {0.5, 0, 0, axis = 1, turn = 0, heel = 0.16, span = 0.5}, {3.2, 0, 0, axis = 1, turn = 0, span = 0.3},
        {3.7, 0.13, 0, turn = 0.16, span = 0.42},
        left = {{1, 0.05, -0.02, turn = 0.1, up = 0.13, heel = 0.30, lift = 0, span = 0.45}, {3.25, 0.13, 0, turn = 0.16, lift = 0, span = 0.45}},
    },
    arms = {{1, wound}, {1.8, gathered}, {2.8, gathered}, {3.5, Arms.sideLow}, {4, Arms.low},
            left = {{1.3, gatheredLow}, {2.8, gatheredLow}, {3.5, Arms.sideLow}, {4, Arms.low}}},
    move = function(p, beat)
        local up = between(beat, 0.7, 3.1, 4, 0.6)
        p.spin = 2 * math.pi * way(beat)
        p.transfer = -0.10 * (1 - up)
        p.dip, p.bow = 0.040 - 0.052 * up + 0.030 * between(beat, 3.2, 3.7, 4, 0.4), 0.03 - 0.05 * up
        p.chest, p.twist = -0.16 * between(beat, 0.2, 1, 4, 0.5) + 0.12 * up, 0
        p.pitch, p.roll = 0.05 * up, 0.03 * up
        p.smile, p.brow = 0.40 + 0.20 * up, 0.18 + 0.14 * up
    end,
}

local clap = Routine.new{
    id = 42, from = "any", to = "any", label = "Klatschen", note = "Zweimal auf den Schlag in die Hände klatschen.",
    beats = 4, span = 0.42, release = 0.40, shape = "flat",
    steps = {{0.8, 0.15, 0, turn = 0.18, span = 0.6}, left = {{1.8, 0.15, 0, turn = 0.18, span = 0.6}}},
    arms = {{1.3, Arms.clapOpen}, {2, Arms.clap}, {2.5, Arms.clapOpen}, {3, Arms.clap}, {4, Arms.clapOpen},
            left = {{1.3, Arms.catchOpen}, {2, Arms.catch}, {2.5, Arms.catchOpen}, {3, Arms.catch}, {4, Arms.catchOpen}}},
    move = function(p, beat)
        local strike = math.max(between(beat, 1.7, 2.1, 4, 0.3), between(beat, 2.7, 3.1, 4, 0.3))
        p.dip, p.bow = 0.016 + 0.020 * strike, 0.02 + 0.03 * strike
        p.chest, p.pitch, p.roll = 0.05 * strike, 0.05 - 0.07 * strike, 0.04
        p.smile, p.brow = 0.66, 0.30 - 0.10 * strike
    end,
}

-- Sink on the first beat, land on the second and settle on the third.
local jump = curve(4, {0, 0.02, 0.85, 0.085, 1.25, -0.02, 1.6, -0.055, 2, 0.02, 2.4, 0.085, 3.2, 0.03, 3.6, 0.02})
local hop = Routine.new{
    id = 43, from = "any", to = "any", label = "Sprung", note = "In die Knie, hoch und auf den Schlag landen.",
    beats = 4, shift = 0, span = 0.42, release = 0.40, shape = "fist",
    steps = {{0.5, 0.15, 0, turn = 0.18, span = 0.5}, {2, 0.17, 0, turn = 0.20, heel = 0.20, lift = 0.15, span = 0.72},
             {2.3, 0.17, 0, turn = 0.20, span = 0.3}},
    arms = {{0.8, Arms.sideLow}, {1.55, Arms.high, span = 0.7}, {2.3, Arms.fist}, {3.4, Arms.low}, shift = 0},
    move = function(p, beat)
        local air, low = between(beat, 1.2, 1.7, 4, 0.4), between(beat, 0.3, 0.8, 4, 0.4) + between(beat, 1.95, 2.4, 4, 0.4)
        p.dip, p.bow = jump(beat), 0.03 + 0.15 * low - 0.06 * air
        p.pitch = 0.02 - 0.10 * low + 0.14 * air
        p.smile, p.brow = 0.34 + 0.34 * air, 0.12 + 0.24 * air
    end,
}

local flare = {"upperarm_r", 0.33, -0.22, 0.20, fingers = {0.45, -0.35, 0.82}, palm = {-0.62, -0.75, 0.1}, elbow = {0.6, 0, -0.8}}

local fall = curve(2, {0, -0.25, 0.7, 0.45, 1.5, -0.15})

-- Into the knees with one wide step, the shoulders follow a little later.
local down = Routine.new{
    id = 44, from = "open", to = "low", label = "Runter", note = "Ein breiter Schritt und tief in die Knie.",
    beats = 2, span = 0.34, release = 0.40, shape = "loose", trail = 0.05,
    steps = {{0.8, 0.20, 0.01, turn = 0.24, span = 0.6}, left = {{1.7, 0.20, 0.01, turn = 0.24, span = 0.6}}},
    arms = {{0.8, flare}, {1.8, Arms.low}, shift = 0},
    move = function(p, beat)
        local low = math.min(1, beat / 1.3)
        low = low * low * (3 - 2 * low)
        p.transfer = fall(beat)
        p.dip, p.bow = 0.015 + 0.065 * low, 0.02 + 0.15 * low
        p.chest, p.lean = -0.12 * low, 0.04 * low
        p.pitch, p.roll = 0.02 - 0.06 * low, 0.05 * low
        p.smile, p.brow, p.squint = 0.20, 0.10, 0.10 * low
    end,
}

local push = curve(2, {0, -0.22, 0.8, -0.36, 1.6, 0.27})

-- Push off the floor, the hands travel up in front of the body and open.
local up = Routine.new{
    id = 45, from = "low", to = "open", label = "Hoch", note = "Aus den Knien zurück in den aufrechten Stand.",
    beats = 2, span = 0.34, release = 0.40, shape = "loose", trail = 0.05,
    steps = {{0.9, 0.13, 0, turn = 0.20, span = 0.6}, left = {{1.8, 0.13, 0, turn = 0.20, span = 0.6}}},
    arms = {{0.6, Arms.fore}, {1.3, Arms.side}, {2, Arms.sideLow}, shift = 0},
    move = function(p, beat)
        local rise = math.min(1, beat / 1.4)
        rise = rise * rise * (3 - 2 * rise)
        p.transfer = push(beat)
        p.dip, p.bow = 0.080 - 0.072 * rise, 0.15 - 0.16 * rise
        p.chest, p.pitch = 0.06 * rise, -0.05 + 0.12 * rise
        p.smile, p.brow = 0.20 + 0.25 * rise, 0.08 + 0.20 * rise
    end,
}

local reachUp = Routine.new{
    id = 46, from = "open", to = "high", label = "Arme hoch", note = "Beide Arme wandern vor dem Körper nach oben.",
    beats = 2, span = 0.50, release = 0.48, shape = "open", trail = 0.05,
    steps = {{0.8, 0.16, 0.02, turn = 0.20, span = 0.6}, left = {{1.6, 0.16, -0.02, turn = 0.20, span = 0.6}}},
    arms = {{0.6, Arms.fist}, {1.2, Arms.bent}, {2, Arms.high}, shift = 0},
    move = function(p, beat)
        local lift = math.min(1, beat / 1.8)
        lift = lift * lift * (3 - 2 * lift)
        p.dip, p.bow = 0.034 - 0.022 * lift + 0.014 * hit(beat, 0.2), 0.05 - 0.07 * lift
        p.transfer, p.pitch = 0.22 * Rhythm.sway(beat, 2, 0.9), 0.14 * lift
        p.smile, p.brow = 0.35 + 0.15 * lift, 0.16 + 0.16 * lift
    end,
}

local reachDown = Routine.new{
    id = 47, from = "high", to = "open", label = "Arme runter", note = "Die Arme öffnen sich über die Seiten nach unten.",
    beats = 2, span = 0.36, release = 0.42, flow = 0.6, shape = "soft", trail = 0.06,
    steps = {{0.8, 0.14, 0, turn = 0.20, span = 0.6}, left = {{1.6, 0.14, 0, turn = 0.20, span = 0.6}}},
    arms = {{0.4, Arms.sideHigh}, {1.1, Arms.side}, {1.8, Arms.sideLow}, shift = 0},
    move = function(p, beat)
        local fall = math.min(1, beat / 1.8)
        fall = fall * fall * (3 - 2 * fall)
        p.dip, p.bow = 0.012 + 0.020 * hit(beat, 0.3), -0.02 + 0.05 * fall
        p.transfer, p.pitch = 0.22 * Rhythm.sway(beat, 2, 0.9), 0.12 - 0.12 * fall
        p.smile, p.brow = 0.46, 0.26 - 0.08 * fall
    end,
}

local offer = {"upperarm_r", 0.16, -0.16, 0.42, fingers = {0.02, 0.18, 0.98}, palm = {-0.25, 0.95, -0.15}, elbow = {0.6, -1, -0.2}, forward = 0.05}
local back = {"upperarm_r", 0.20, -0.40, 0.04, fingers = {0.10, -0.90, 0.35}, palm = {-0.95, -0.1, 0.1}, elbow = {0.5, 0, -1}}
local hold = {"upperarm_r", 0.05, -0.05, 0.36, fingers = {-0.70, 0.12, 0.68}, palm = {-0.35, -0.20, -0.9}, elbow = {1, -0.10, 0.1}, raise = 0.06,
              wide = {0.08, -0.02, 0.41, 1}}
local lead = {"upperarm_r", 0.40, 0.00, 0.22, fingers = {0.55, 0.45, 0.70}, palm = {-0.55, -0.35, 0.75}, elbow = {0.3, -0.45, -1}, raise = 0.05}

-- Ask for the dance with an open hand and a small bow, then take up the hold.
local invite = Routine.new{
    id = 48, from = "open", to = "hold", label = "Auffordern", note = "Eine offene Hand, eine kleine Verbeugung, dann in die Tanzhaltung.",
    beats = 4, span = 0.40, release = 0.44, shape = "flat", trail = 0.04,
    steps = {{0.7, 0.12, 0.05, turn = 0.22, span = 0.6}, {3.6, 0.12, 0, turn = 0.16, span = 0.6},
             left = {{1.5, 0.11, -0.13, turn = 0.40, heel = 0.30, span = 0.6}, {2.8, 0.13, 0, turn = 0.16, span = 0.6}}},
    arms = {{1.1, offer, span = 0.9}, {2.3, offer}, {3.6, hold}, left = {{1.1, back, span = 0.9}, {2.3, back}, {3.6, lead}}},
    move = function(p, beat)
        local bend = between(beat, 0.5, 2.1, 4, 0.9)
        p.transfer, p.push = 0.45 * bend, 0.02 * bend
        p.dip, p.bow = 0.008 + 0.020 * bend, -0.02 + 0.28 * bend
        p.chest, p.pitch, p.roll = 0.08 * bend, 0.03 - 0.05 * bend, 0.05 * bend
        p.smile, p.brow = 0.40 + 0.15 * bend, 0.22 + 0.10 * bend
    end,
}

-- Let go to one side, the free hand follows the way out.
local release = Routine.new{
    id = 49, from = "hold", to = "open", label = "Lösen", note = "Aus der Tanzhaltung zur Seite öffnen.",
    beats = 2, span = 0.36, release = 0.42, flow = 0.5, shape = "soft", trail = 0.06,
    steps = {{0.8, 0.19, 0, turn = 0.26, span = 0.6}, left = {{1.7, 0.11, 0, turn = 0.20, span = 0.6}}},
    arms = {{0.9, Arms.side}, {1.9, Arms.sideLow}, left = {{0.9, back}, {1.9, Arms.sideLow}}},
    move = function(p, beat)
        local out = between(beat, 0.1, 1.5, 2, 0.5)
        p.transfer, p.lean = 0.55 * out, 0.05 * out
        p.dip, p.bow = 0.012 + 0.012 * hit(beat, 0.2), 0
        p.chest, p.yaw, p.roll = -0.14 * out, -0.20 * out, -0.04 * out
        p.smile, p.brow = 0.42, 0.20 + 0.08 * out
    end,
}

return {label = "Übergänge", tempo = 112, range = {60, 186}, turn, clap, hop, down, up, reachUp, reachDown, invite, release}
