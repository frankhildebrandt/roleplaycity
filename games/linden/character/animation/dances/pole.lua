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

return {label = "Poledance", tempo = 90, pole = true, around, spin, climb}
