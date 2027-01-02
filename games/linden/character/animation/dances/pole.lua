local Arms = require("games.linden.character.animation.dances.arms")
local Dance = require("games.linden.gestures.dance")
local Path = require("games.linden.character.animation.pole.path")
local Poles = require("games.linden.poles")
local Rhythm = require("games.linden.character.animation.dances.rhythm")
local Routine = require("games.linden.character.animation.dances.routine")
local curve, sway, between = Rhythm.curve, Rhythm.sway, Rhythm.between
local beats, side = 12, -math.pi / 2

-- A dance at the pole brings a way around it, see pole/path.lua. It starts with its first beat instead of joining the
-- loop, so nobody jumps into the middle of a spin.
local function routine(data)
    data.form = data.form or "pole"
    data.cue = data.cue or 4
    local dance = Routine.new(data)
    dance.pole, Poles.dances[data.id] = Path.new(data.pole, beats), true
    function dance.available(player, move) return Dance.available(player, move) and Poles.near(player) ~= nil end
    dance.lasts, dance.form = dance.available, "pole"
    return dance
end

local function body(turns, turn, radius, face, rise)
    turn, radius, face, rise = curve(beats, turn, turns), curve(beats, radius), curve(beats, face), curve(beats, rise)
    return function(p, beat)
        p.turn, p.radius, p.face, p.rise = turn(beat), radius(beat), face(beat), rise(beat)
    end
end

-- Eight steps around the pole on a stretched arm, then lean away from it and come back.
local around = routine{
    id = 38, label = "Umrunden", note = "Mit langem Arm um die Stange gehen und sich nach außen lehnen.",
    beats = beats, flow = 0.8, shape = "soft", trail = 0.08, span = 0.6,
    pole = {
        turns = 1,
        body = body(1, {0, 0, 1, 0.08, 2, 0.205, 4.5, 0.515, 7, 0.83, 8, 0.945, 9, 1, 10.5, 1},
                    {0, 0.60, 8, 0.60, 9.2, 0.60, 10.2, 0.63, 10.8, 0.625},
                    {0, side, 8.6, side, 10.2, side + 0.34, 11, side + 0.2},
                    {0, 0, 1, -0.055, 8, -0.055, 9, -0.01, 10.3, -0.05}),
        hands = {l = {{0, 0.30}}, r = {{0, 0, 0}}},
        feet = {
            r = {
                {0.9, turn = 0.125, radius = 0.665, heel = 0.05}, {2.8, turn = 0.375, radius = 0.665, heel = 0.05},
                {4.8, turn = 0.625, radius = 0.665, heel = 0.05}, {6.8, turn = 0.875, radius = 0.665, heel = 0.05},
                {8.7, turn = 1, radius = 0.665},
            },
            l = {
                {1.8, turn = 0.25, radius = 0.525, heel = 0.05}, {3.8, turn = 0.5, radius = 0.525, heel = 0.05},
                {5.8, turn = 0.75, radius = 0.525, heel = 0.05}, {7.8, turn = 1, radius = 0.525, heel = 0.05},
            },
        },
    },
    arms = {{0, Arms.sideLow}, {3, Arms.side}, {6, Arms.sideLow}, {8, Arms.side}, {10.2, Arms.sideHigh}, shift = 0},
    move = function(p, beat)
        local out = between(beat, 9, 11, beats, 0.9)
        local step = (1 - out) * sway(beat, 2, 0.9)
        p.sway, p.twist, p.tilt = 0.06 * step - 0.05 * out, 0.06 * step, -0.03
        p.bow, p.chest, p.lean = -0.05 - 0.16 * out, -0.08 - 0.16 * out, -0.07 - 0.03 * step - 0.20 * out
        p.pitch, p.yaw, p.roll = 0.05 + 0.10 * out, 0.16 - 0.34 * out, -0.03 * step - 0.14 * out
        p.smile, p.brow = 0.26 + 0.12 * out, 0.14
    end,
}

-- Two steps of run-up, then the inner shin leans on the pole and the outer leg swings wide. The spin sinks to the
-- ground and ends on both feet.
local spin = routine{
    id = 39, label = "Drehschwung", note = "Anlauf, das Schienbein an die Stange legen und im Schwung um sie kreisen.",
    beats = beats, flow = 0.7, shape = "soft", trail = 0.06, span = 0.6,
    pole = {
        turns = 2,
        body = body(2, {0, 0, 1, 0.07, 2, 0.20, 3, 0.47, 5.5, 1.24, 7.4, 1.78, 8.5, 1.96, 9.4, 2, 11, 2},
                    {0, 0.50, 1.4, 0.46, 2.6, 0.35, 5, 0.34, 7.6, 0.35, 9, 0.50, 10.5, 0.50},
                    {0, side, 1.5, side, 2.9, -0.75, 5, -0.70, 7.4, -0.75, 9, side, 10.5, side},
                    {0, 0, 0.9, -0.04, 1.6, -0.04, 2.2, -0.02, 3.1, 0.21, 5, 0.18, 7, 0.10, 8.4, 0, 9.5, 0}),
        hands = {l = {{0, 0.34}}, r = {{3, 0.06, 1, 1.5}, {7.9, -0.08, 1, 4}, {9.4, -0.08, 0, 1.2}}},
        feet = {
            r = {
                {0.9, turn = 0.135, radius = 0.57, heel = 0.05, span = 0.7}, {2, turn = 0.30, radius = 0.52, heel = 0.15, span = 0.7},
                {3.3, out = 0.44, up = 0.30, hem = 0.22, ahead = -0.50, knee = 0.25, span = 1}, {6, out = 0.24, up = 0.42, hem = 0.30, ahead = -0.42, knee = 0.10, span = 1.5},
                {8.2, turn = 1.97, radius = 0.56, heel = 0.25, span = 1.1}, {9.7, turn = 2, radius = 0.585},
            },
            l = {
                {1.4, turn = 0.235, radius = 0.415, heel = 0.1, span = 0.7},
                {2.9, out = -0.145, up = 0.33, hem = 0.17, ahead = 0.17, knee = -0.12, span = 0.9}, {9, turn = 2, radius = 0.415, span = 1.1},
            },
        },
    },
    arms = {{0, Arms.sideLow}, {1.1, Arms.side, 0.9}, {3, Arms.fore}, {8.4, Arms.fore}, {10.4, Arms.side}, shift = 0},
    move = function(p, beat)
        local fly = between(beat, 2.2, 8, beats, 0.9)
        local pose = between(beat, 9.2, 11, beats, 0.7)
        p.tilt, p.sway = -0.04 + 0.10 * fly, 0.10 * pose - 0.05 * fly
        p.bow, p.chest, p.lean = -0.05 + 0.10 * fly, 0.20 * fly - 0.12 * pose, -0.24 * fly - 0.12 * pose
        p.pitch, p.yaw, p.roll = 0.06 + 0.10 * fly, 0.12 - 0.34 * fly - 0.20 * pose, -0.08 * fly
        p.smile, p.brow = 0.30 + 0.12 * fly, 0.18 + 0.10 * fly
    end,
}

-- Both ankles close on the pole like scissors: one on the near side, one beyond it.
local inner, outer = {0, 0.08}, {0.05, -0.06}

-- Climb in three pulls: the hands reach up in turn while the feet hold, then the legs push. At the top one arm opens
-- during a slow round, before the dancer slides down.
local climb = routine{
    id = 40, label = "Klettern", note = "In drei Zügen hinauf, oben einen Arm öffnen und wieder hinuntergleiten.",
    beats = beats, flow = 0.7, shape = "soft", span = 0.6,
    pole = {
        turns = 1,
        body = body(1, {0, 0, 6, 0, 7, 0.10, 8, 0.45, 9, 0.84, 10, 1, 11, 1},
                    {0, 0.50, 1.2, 0.44, 2.2, 0.36, 6, 0.36, 7.6, 0.41, 9, 0.37, 10.4, 0.37, 11.6, 0.50},
                    {0, side, 1.3, -1.0, 2.2, -0.80, 10.4, -0.80, 11.7, side},
                    {0, 0, 1.5, -0.02, 2.3, 0.12, 2.7, 0.14, 3.3, 0.33, 3.8, 0.35, 4.6, 0.55, 5.1, 0.57, 6, 0.76, 7, 0.78, 8.6, 0.78,
                     10.4, 0.02, 11, 0}),
        hands = {
            l = {{3.9, 0.60, 1, 0.6}, {6.6, 1.02, 1, 0.6}, {10.5, 0.30, 1, 1.9}},
            r = {{1.5, 0.12, 1, 0.8}, {2.8, 0.42, 1, 0.5}, {5.3, 0.84, 1, 0.6}, {7.5, 0.84, 0, 0.9}, {8.6, 0.80, 1, 1}, {10.4, 0.06, 1, 1.8},
                 {11.4, 0.06, 0, 0.7}},
        },
        feet = {
            l = {
                {2.3, clamp = inner, up = 0.42, knee = -0.25, span = 0.8}, {3.9, clamp = inner, up = 0.67, knee = -0.25, span = 0.6},
                {5.3, clamp = inner, up = 0.90, knee = -0.25, span = 0.6}, {6.9, clamp = inner, up = 1, knee = -0.25, span = 0.6},
                {10.3, clamp = inner, up = 0.16, knee = -0.25, span = 1.7}, {11.1, turn = 1, radius = 0.415, span = 0.7},
            },
            r = {
                {2.4, clamp = outer, up = 0.42, knee = 0.25, span = 0.8}, {3.95, clamp = outer, up = 0.67, knee = 0.25, span = 0.6},
                {5.35, clamp = outer, up = 0.90, knee = 0.25, span = 0.6}, {6.95, clamp = outer, up = 1, knee = 0.25, span = 0.6},
                {10.35, clamp = {0.09, -0.02}, up = 0.16, knee = 0.25, span = 1.7}, {11.7, turn = 1, radius = 0.585, span = 0.8},
            },
        },
    },
    arms = {{0, Arms.sideLow}, {1.5, Arms.fore}, {7.8, Arms.side, 1.4}, {9.2, Arms.fore}, {11, Arms.fore}, shift = 0},
    move = function(p, beat)
        local open = between(beat, 6.8, 8.8, beats, 0.8)
        p.tilt, p.bow, p.chest = 0.04 * between(beat, 2, 10, beats, 0.8), 0.02 - 0.24 * open, 0.38 * between(beat, 1.2, 11, beats, 0.9) - 0.55 * open
        p.lean = -0.16 * open
        p.pitch = 0.10 + 0.20 * between(beat, 2, 5.4, beats, 0.8) - 0.20 * between(beat, 8.8, 10.4, beats, 0.6)
        p.yaw, p.roll = -0.42 * open, -0.06 * open
        p.smile, p.brow = 0.14 + 0.30 * open, 0.12 + 0.12 * open
    end,
}

-- Deep squat and body wave with both hands on the pole, then release one arm while rising into an arch.
local wave = routine{
    id = 50, label = "Stangenwelle", note = "Mit beiden Händen an der Stange tief in die Knie gehen und in einer Welle wieder aufrichten.",
    beats = beats, flow = 0.85, shape = "soft", trail = 0.08, span = 0.6,
    pole = {
        turns = 0,
        body = body(0, {0, 0, 2.5, 0.02, 5.5, -0.02, 8.5, 0.02, 10.5, 0},
                    {0, 0.41, 2.5, 0.40, 5.5, 0.40, 8.2, 0.46, 10.5, 0.41},
                    {0, -0.82, 3, -0.78, 6, -0.80, 8.5, -0.95, 10.8, -0.82},
                    {0, 0, 1.5, -0.04, 3.5, -0.14, 5.5, -0.22, 7.2, -0.12, 9, -0.02, 10.8, 0}),
        hands = {
            l = {{0, 0.26, 1, 0.8}, {3.5, 0.14, 1, 2.5}, {5.8, 0.06, 1, 2.0}, {9.2, 0.26, 1, 2.5}},
            r = {{0, 0.04, 1, 0.8}, {3.5, -0.08, 1, 2.5}, {5.8, -0.16, 1, 2.0}, {7.2, -0.06, 0, 1.0}, {9.8, 0.04, 1, 1.4}},
        },
        feet = {
            l = {
                {0.5, turn = -0.04, radius = 0.37, yaw = 0.72, heel = 0.04, lift = 0, span = 0.8},
                {5.5, turn = -0.04, radius = 0.37, yaw = 0.72, heel = 0.18, lift = 0, span = 2.0},
                {9.5, turn = -0.04, radius = 0.37, yaw = 0.72, heel = 0.04, lift = 0, span = 2.0},
            },
            r = {
                {0.5, turn = 0.04, radius = 0.50, yaw = 0.72, heel = 0.04, lift = 0, span = 0.8},
                {5.5, turn = 0.04, radius = 0.50, yaw = 0.72, heel = 0.18, lift = 0, span = 2.0},
                {9.5, turn = 0.04, radius = 0.50, yaw = 0.72, heel = 0.04, lift = 0, span = 2.0},
            },
        },
    },
    arms = {{0, Arms.fore}, {6.4, Arms.fore}, {8.2, Arms.sideHigh, span = 1.4}, {9.5, Arms.side, span = 1.1}, {10.8, Arms.fore}, shift = 0},
    move = function(p, beat)
        local low = between(beat, 2.8, 6.6, beats, 1.4)
        local arch = between(beat, 6.8, 9.6, beats, 1.0)
        local hip = sway(beat, 4, 0.3)
        p.sway, p.twist = 0.08 * hip + 0.05 * low, 0.10 * hip
        p.tilt = -0.06 * low + 0.05 * arch
        p.bow = 0.02 * low - 0.16 * arch
        p.chest = 0.24 * (1 - arch) - 0.24 * arch + 0.06 * hip
        p.lean = 0.04 * hip - 0.14 * arch
        p.pitch = -0.04 * low + 0.16 * arch
        p.yaw, p.roll = 0.08 * hip - 0.36 * arch, 0.04 * hip - 0.08 * arch
        p.smile, p.brow = 0.32 + 0.16 * arch, 0.14 + 0.10 * arch
    end,
}

-- Two steps into a high two-hand grip, hook both ankles around the pole and spiral down into a low crouch, then open
-- one arm before rising back to standing.
local fireman = routine{
    id = 51, label = "Feuerwehr", note = "Mit beiden Händen hoch greifen, die Beine um die Stange kreuzen und tief hinunterkreisen.",
    beats = beats, flow = 0.75, shape = "soft", trail = 0.06, span = 0.6,
    pole = {
        turns = 2,
        body = body(2, {0, 0, 1, 0.08, 2, 0.18, 2.7, 0.28, 4.5, 0.96, 6.2, 1.62, 7.3, 1.94, 8.2, 2, 11, 2},
                    {0, 0.50, 1.4, 0.44, 2.4, 0.37, 6.8, 0.37, 8.2, 0.46, 9.8, 0.48, 11.2, 0.50},
                    {0, side, 1.5, -1.05, 2.4, -0.82, 7.4, -0.82, 8.8, -0.95, 11, side},
                    {0, 0, 1.3, -0.04, 1.85, -0.03, 2.6, 0.16, 3.4, 0.20, 5.2, 0.04, 7.2, -0.18, 8.8, -0.18, 10.6, 0}),
        hands = {
            l = {{0, 0.34, 1, 0.8}, {2.4, 0.42, 1, 1.2}, {5.4, 0.24, 1, 2.4}, {7.5, 0.08, 1, 1.8}, {10.6, 0.34, 1, 2.0}},
            r = {{1.5, 0.14, 1, 0.9}, {2.6, 0.18, 1, 0.9}, {5.4, 0.0, 1, 2.4}, {7.3, -0.14, 1, 1.6}, {8.3, -0.14, 0, 0.9}, {10.6, 0.06, 0, 1.2}},
        },
        feet = {
            l = {
                {1.2, turn = 0.14, radius = 0.42, heel = 0.08, span = 0.7},
                {2.5, clamp = inner, up = 0.36, knee = -0.26, span = 0.9},
                {7.0, clamp = inner, up = 0.16, knee = -0.26, span = 3.5},
                {8.0, turn = 2, radius = 0.42, heel = 0.14, span = 0.9},
                {10.6, turn = 2, radius = 0.42, heel = 0.04, lift = 0, span = 1.4},
            },
            r = {
                {0.8, turn = 0.09, radius = 0.57, heel = 0.06, span = 0.7},
                {1.8, turn = 0.19, radius = 0.52, heel = 0.12, span = 0.7},
                {2.6, clamp = {0.09, -0.02}, up = 0.36, knee = 0.28, span = 0.8},
                {7.1, clamp = {0.09, -0.02}, up = 0.16, knee = 0.28, span = 3.5},
                {8.2, turn = 2, radius = 0.585, heel = 0.14, span = 0.9},
                {10.6, turn = 2, radius = 0.585, heel = 0.04, lift = 0, span = 1.4},
            },
        },
    },
    arms = {{0, Arms.sideLow}, {1.5, Arms.fore}, {7.8, Arms.fore}, {9.1, Arms.sideHigh, span = 1.2}, {10.6, Arms.side, span = 1.2}, shift = 0},
    move = function(p, beat)
        local spinNow = between(beat, 2.2, 7.2, beats, 0.9)
        local lowPose = between(beat, 7.6, 10.2, beats, 0.9)
        p.tilt = 0.04 * spinNow - 0.06 * lowPose
        p.sway = -0.06 * spinNow + 0.08 * lowPose
        p.bow = 0.06 * spinNow - 0.16 * lowPose
        p.chest = 0.24 * spinNow - 0.20 * lowPose
        p.lean = -0.18 * spinNow - 0.16 * lowPose
        p.pitch = 0.08 * spinNow + 0.14 * lowPose
        p.yaw, p.roll = -0.26 * spinNow - 0.32 * lowPose, -0.06 * spinNow - 0.08 * lowPose
        p.smile, p.brow = 0.28 + 0.16 * lowPose, 0.16 + 0.10 * lowPose
    end,
}

-- Pull up into a pole sit, clamp both legs tightly around the pole, release both hands to open wide during a slow
-- turn, then catch the pole again and slide down.
local sit = routine{
    id = 52, label = "Stangensitz", note = "Hochziehen, die Stange mit den Beinen halten und sich freihändig mit offenen Armen drehen.",
    beats = beats, flow = 0.8, shape = "soft", span = 0.6,
    pole = {
        turns = 1,
        body = body(1, {0, 0, 5.2, 0, 6.4, 0.16, 7.8, 0.54, 9.2, 0.88, 10.0, 1, 11, 1},
                    {0, 0.50, 1.2, 0.42, 2.4, 0.36, 5.6, 0.36, 7.4, 0.39, 9.2, 0.36, 10.5, 0.38, 11.6, 0.50},
                    {0, side, 1.4, -1.0, 2.4, -0.82, 9.2, -0.82, 10.6, -0.90, 11.6, side},
                    {0, 0, 1.4, -0.03, 2.8, 0.20, 4.6, 0.46, 7.2, 0.44, 9.0, 0.36, 10.4, 0.02, 11.2, 0}),
        hands = {
            l = {{0, 0.32, 1, 0.8}, {2.8, 0.56, 1, 1.0}, {4.8, 0.70, 1, 1.0}, {6.2, 0.70, 0, 0.9}, {9.0, 0.62, 1, 1.0}, {10.5, 0.30, 1, 1.4}},
            r = {{1.5, 0.14, 1, 0.8}, {3.0, 0.38, 1, 0.9}, {4.9, 0.50, 1, 1.0}, {6.2, 0.50, 0, 0.9}, {9.0, 0.40, 1, 1.0}, {10.4, 0.08, 1, 1.3},
                 {11.4, 0.08, 0, 0.7}},
        },
        feet = {
            l = {
                {2.4, clamp = inner, up = 0.44, knee = -0.25, span = 0.9},
                {4.6, clamp = inner, up = 0.68, knee = -0.25, span = 1.2},
                {9.0, clamp = inner, up = 0.58, knee = -0.25, span = 3.2},
                {10.4, clamp = inner, up = 0.16, knee = -0.25, span = 1.4},
                {11.3, turn = 1, radius = 0.415, span = 0.7},
            },
            r = {
                {2.5, clamp = outer, up = 0.44, knee = 0.25, span = 0.9},
                {4.7, clamp = outer, up = 0.68, knee = 0.25, span = 1.2},
                {9.05, clamp = outer, up = 0.58, knee = 0.25, span = 3.2},
                {10.45, clamp = {0.09, -0.02}, up = 0.16, knee = 0.25, span = 1.4},
                {11.6, turn = 1, radius = 0.585, span = 0.8},
            },
        },
    },
    arms = {{0, Arms.sideLow}, {1.6, Arms.fore}, {6.4, Arms.side, span = 1.2}, {7.8, Arms.sideHigh, span = 1.4}, {9.0, Arms.fore, span = 1.1}, {10.8, Arms.fore}, shift = 0},
    move = function(p, beat)
        local held = between(beat, 2, 10.2, beats, 0.8)
        local open = between(beat, 6.0, 8.8, beats, 0.9)
        p.tilt = 0.04 * held - 0.06 * open
        p.bow = 0.02 - 0.22 * open
        p.chest = 0.30 * held - 0.48 * open
        p.lean = -0.14 * open
        p.pitch = 0.08 + 0.16 * open - 0.16 * between(beat, 9.0, 10.5, beats, 0.6)
        p.yaw, p.roll = -0.30 * open, -0.06 * open
        p.smile, p.brow = 0.18 + 0.30 * open, 0.14 + 0.14 * open
    end,
}

-- Four upright steps half around the pole on a long arm. Then the outer leg holds the weight, the hips stay near the
-- pole while the chest opens away from it, the trunk comes back last and four more steps close the round.
local archWalk = routine{
    id = 53, label = "Bogenlauf", note = "Auf langem Arm um die Stange schreiten, sich im Bogen weit zurücklehnen und weitergehen.",
    beats = beats, flow = 0.6, shape = "soft", trail = 0.08, span = 0.6,
    pole = {
        turns = 1,
        body = body(1, {0, 0, 1, 0.10, 2, 0.22, 3, 0.35, 4, 0.47, 4.8, 0.51, 7.3, 0.51, 8.2, 0.58, 9.2, 0.71, 10.2, 0.85, 11.2, 0.97},
                    {0, 0.58, 4, 0.58, 5.6, 0.595, 6.8, 0.595, 8, 0.58, 10.5, 0.58},
                    {0, side, 4.0, side, 5.5, side + 0.50, 6.8, side + 0.46, 8.0, side, 11, side},
                    {0, -0.03, 1, -0.05, 4.2, -0.05, 5.0, -0.07, 5.9, -0.055, 7.0, -0.06, 8.2, -0.05, 10.8, -0.05}),
        hands = {
            l = {{0, 0.34, 1, 0.8}, {5.6, 0.22, 1, 1.6}, {8.2, 0.34, 1, 1.6}},
            r = {{0, 0, 0}},
        },
        feet = {
            r = {
                {0.8, turn = 0.135, radius = 0.65, lift = 0.08, span = 0.9}, {2.8, turn = 0.385, radius = 0.65, lift = 0.08, span = 0.95},
                {4.7, turn = 0.53, radius = 0.67, yaw = -0.30, lift = 0.07, span = 0.9}, {8.9, turn = 0.735, radius = 0.64, lift = 0.08, span = 0.95},
                {10.8, turn = 1, radius = 0.65, lift = 0.08, span = 0.95},
            },
            l = {
                {1.8, turn = 0.26, radius = 0.53, lift = 0.07, span = 0.95}, {3.8, turn = 0.48, radius = 0.53, lift = 0.07, span = 0.95},
                {5.6, turn = 0.44, radius = 0.50, heel = 0.50, lift = 0.05, span = 0.8}, {7.9, turn = 0.60, radius = 0.53, lift = 0.07, span = 0.9},
                {9.9, turn = 0.86, radius = 0.53, lift = 0.08, span = 0.95}, {11.7, turn = 1, radius = 0.53, lift = 0.05, span = 0.75},
            },
        },
    },
    arms = {{0.2, Arms.drift}, {2.2, Arms.open, span = 1.2}, {4.0, Arms.waist, span = 1.1}, {4.8, Arms.waist}, {6.2, Arms.high, span = 1.2}, {6.8, Arms.high},
            {8.2, Arms.open, span = 1.2}, {10.4, Arms.drift, span = 1.2}, shift = 0},
    move = function(p, beat)
        local hips, out, last = between(beat, 4.5, 7.3, beats, 0.9), between(beat, 4.8, 7.5, beats, 1.0), between(beat, 5.1, 7.8, beats, 1.0)
        local step = (1 - hips) * sway(beat, 2, 1.1)
        p.sway, p.twist = 0.07 * step - 0.07 * hips, 0.10 * step
        p.tilt, p.arch = -0.02 + 0.05 * hips, 0.05 + 0.24 * out
        p.bow, p.chest = -0.02 - 0.20 * out, -0.06 - 0.07 * step - 0.16 * out
        p.lean = -0.04 - 0.05 * step - 0.20 * out
        p.pitch, p.yaw, p.roll = 0.03 + 0.14 * last, 0.14 - 0.36 * last, -0.02 * step - 0.12 * last
        p.smile, p.brow = 0.26 + 0.16 * last, 0.14 + 0.10 * last
    end,
}

-- High-altitude two-turn carousel spin with the inner leg tucked close and the outer leg swept back, ending in a
-- sweeping one-arm pose on both feet.
local carousel = routine{
    id = 61, label = "Karussell", note = "Mit Schwung hoch an der Stange abheben, angewinkelt zweimal kreisen und weich landen.",
    beats = beats, flow = 0.75, shape = "soft", trail = 0.06, span = 0.6,
    pole = {
        turns = 2,
        body = body(2, {0, 0, 1, 0.08, 2, 0.22, 3.2, 0.54, 5.5, 1.30, 7.4, 1.82, 8.6, 1.98, 9.5, 2, 11, 2},
                    {0, 0.50, 1.4, 0.44, 2.6, 0.36, 5.2, 0.35, 7.6, 0.36, 9, 0.50, 10.6, 0.50},
                    {0, side, 1.5, side, 2.8, -0.78, 5.2, -0.72, 7.4, -0.78, 9, side, 10.6, side},
                    {0, 0, 0.9, -0.04, 1.6, -0.04, 2.35, -0.02, 3.3, 0.28, 5.2, 0.26, 7.0, 0.14, 8.5, 0, 9.6, 0}),
        hands = {
            l = {{0, 0.36, 1, 0.8}, {3.2, 0.48, 1, 1.2}, {7.6, 0.36, 1, 1.6}},
            r = {{2.8, 0.18, 1, 1.2}, {7.6, 0.04, 1, 3.2}, {9.2, -0.04, 0, 1.1}},
        },
        feet = {
            r = {
                {0.9, turn = 0.135, radius = 0.57, heel = 0.05, span = 0.7},
                {2.0, turn = 0.30, radius = 0.52, heel = 0.15, span = 0.7},
                {3.4, out = 0.32, up = 0.46, hem = 0.26, ahead = -0.36, knee = 0.28, span = 1.0},
                {6.2, out = 0.28, up = 0.48, hem = 0.28, ahead = -0.44, knee = 0.18, span = 1.6},
                {8.3, turn = 1.98, radius = 0.56, heel = 0.22, span = 1.1},
                {9.7, turn = 2, radius = 0.585},
            },
            l = {
                {1.4, turn = 0.235, radius = 0.415, heel = 0.10, span = 0.7},
                {3.0, out = -0.14, up = 0.44, hem = 0.20, ahead = 0.14, knee = -0.16, span = 0.9},
                {6.2, out = -0.14, up = 0.40, hem = 0.18, ahead = 0.16, knee = -0.16, span = 1.6},
                {9.0, turn = 2, radius = 0.415, span = 1.1},
            },
        },
    },
    arms = {{0, Arms.sideLow}, {1.2, Arms.side, span = 0.9}, {3.0, Arms.fore}, {8.4, Arms.fore}, {10.4, Arms.sideHigh, span = 1.2}, shift = 0},
    move = function(p, beat)
        local fly = between(beat, 2.4, 8.0, beats, 0.9)
        local pose = between(beat, 9.2, 11.2, beats, 0.8)
        p.tilt, p.sway = -0.04 + 0.12 * fly, 0.12 * pose - 0.06 * fly
        p.bow, p.chest = -0.06 + 0.08 * fly - 0.14 * pose, 0.22 * fly - 0.18 * pose
        p.lean = -0.22 * fly - 0.14 * pose
        p.pitch, p.yaw, p.roll = 0.06 + 0.12 * fly + 0.08 * pose, 0.10 - 0.36 * fly - 0.24 * pose, -0.08 * fly - 0.06 * pose
        p.smile, p.brow = 0.34 + 0.14 * fly, 0.18 + 0.12 * fly
    end,
}

-- Grounded sensual pole lean: one hand holds high while the dancer leans far away from the pole, sways the hips
-- slowly and sweeps the free arm in a wide vertical arc.
local leanBack = routine{
    id = 62, label = "Stangenlehne", note = "Mit gestrecktem Arm weit von der Stange weglehnend wiegen und den freien Arm hochführen.",
    beats = beats, flow = 0.85, shape = "soft", trail = 0.08, span = 0.6,
    pole = {
        turns = 0,
        body = body(0, {0, 0, 3, 0.025, 6, 0, 9, -0.025, 11, 0},
                    {0, 0.54, 2.5, 0.57, 6, 0.58, 9.5, 0.57, 11.2, 0.54},
                    {0, side, 3, side + 0.24, 6, side + 0.32, 9, side + 0.20, 11.2, side},
                    {0, 0, 2.5, -0.06, 6, -0.14, 9.5, -0.06, 11.2, 0}),
        hands = {
            l = {{0, 0.28, 1, 0.8}, {6, 0.16, 1, 3.0}, {10.5, 0.28, 1, 2.5}},
            r = {{0, 0, 0}},
        },
        feet = {
            l = {
                {0.5, turn = -0.02, radius = 0.48, heel = 0.04, lift = 0, span = 0.8},
                {6.0, turn = -0.02, radius = 0.48, heel = 0.20, lift = 0, span = 2.5},
                {10.5, turn = -0.02, radius = 0.48, heel = 0.04, lift = 0, span = 2.0},
            },
            r = {
                {0.5, turn = 0.02, radius = 0.61, heel = 0.04, lift = 0, span = 0.8},
                {6.0, turn = 0.02, radius = 0.61, heel = 0.24, lift = 0, span = 2.5},
                {10.5, turn = 0.02, radius = 0.61, heel = 0.04, lift = 0, span = 2.0},
            },
        },
    },
    arms = {{0, Arms.sideLow}, {2.8, Arms.side}, {5.8, Arms.sideHigh}, {8.2, Arms.high}, {10.5, Arms.side}, shift = 0},
    move = function(p, beat)
        local out = between(beat, 1.8, 9.8, beats, 1.6)
        local hip = sway(beat, 4, 0.4)
        p.sway, p.twist = 0.09 * hip - 0.08 * out, 0.10 * hip
        p.tilt = -0.04 - 0.05 * out
        p.bow = -0.04 - 0.16 * out
        p.chest = -0.08 - 0.20 * out + 0.08 * hip
        p.lean = -0.06 - 0.16 * out + 0.05 * hip
        p.pitch = 0.06 + 0.14 * out
        p.yaw, p.roll = 0.12 - 0.36 * out + 0.10 * hip, -0.14 * out + 0.05 * hip
        p.smile, p.brow = 0.34 + 0.14 * out, 0.16 + 0.08 * out
    end,
}

return {label = "Poledance", tempo = 90, range = {72, 114}, accents = {41, 42}, pole = true,
        around, spin, climb, wave, fireman, sit, archWalk, carousel, leanBack}
