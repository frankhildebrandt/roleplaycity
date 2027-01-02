local Arms = require("games.linden.character.animation.dances.arms")
local Rhythm = require("games.linden.character.animation.dances.rhythm")
local Routine = require("games.linden.character.animation.dances.routine")
local sway, hit = Rhythm.sway, Rhythm.hit

local horns = {"upperarm_r", 0.19, 0.27, 0.20, fingers = {0.02, 0.97, 0.22}, palm = {-0.30, -0.1, 0.94}, elbow = {1, -0.55, 0.1}, raise = 0.15}
local hornsUp = {"upperarm_r", 0.17, 0.41, 0.15, fingers = {0.04, 0.99, 0.12}, palm = {-0.30, -0.1, 0.94}, elbow = {1, -0.3, 0.1}, raise = 0.24}

-- The chest throws the head forwards on the beat and the chin follows. Both whip back before the next one.
local headbang = Routine.new{
    id = 14, form = "low", label = "Headbangen", note = "Kopf und Oberkörper fliegen auf jeden Schlag nach vorn. Eine Hand hält die Hörner hoch.",
    beats = 4, shape = {l = "fist", r = "horns"},
    steps = {
        {1, 0.19, -0.10, turn = 0.25, heel = 0.16}, {1.5, 0.19, -0.10, turn = 0.25, heel = 0.02},
        {3, 0.19, -0.10, turn = 0.25, heel = 0.16}, {3.5, 0.19, -0.10, turn = 0.25, heel = 0.02},
        left = {{0, 0.17, 0.13, turn = 0.15, span = 1}},
    },
    arms = {{1, hornsUp}, {2, horns}, {3, hornsUp}, {4, horns},
            left = {{1, Arms.low}, {2, Arms.fore}, {3, Arms.low}, {4, Arms.fore}}},
    move = function(p, beat)
        local throw, whip = hit(beat, 0.02, 1.2), hit(beat, 0.13, 1.1)
        p.bow, p.pitch = 0.08 + 0.40 * throw, 0.22 - 0.86 * whip
        p.dip, p.push = 0.034 + 0.030 * throw, 0.020 - 0.045 * throw
        p.transfer, p.chest = -0.22 + 0.12 * sway(beat, 4), 0.09 * sway(beat, 4, 0.5)
        p.roll = 0.07 * sway(beat, 4, 1)
        p.smile, p.brow, p.squint = 0.10, -0.30 * throw, 0.45 + 0.25 * throw
    end,
}

local strumDown = {"upperarm_r", -0.05, -0.40, 0.24, fingers = {-0.72, -0.62, 0.30}, palm = {-0.25, 0, -0.97}, elbow = {1, -0.1, -0.35},
                   wide = {0.01, -0.36, 0.34, 1}}
local strumUp = {"upperarm_r", -0.06, -0.27, 0.27, fingers = {-0.93, -0.05, 0.36}, palm = {-0.25, 0, -0.97}, elbow = {1, -0.1, -0.35},
                 wide = {0, -0.24, 0.37, 1}}
local neckNear = {"upperarm_r", 0.16, -0.12, 0.33, fingers = {-0.20, 0.55, 0.80}, palm = {-0.45, 0.45, -0.77}, elbow = {0.5, -1, -0.1}}
local neckFar = {"upperarm_r", 0.33, -0.03, 0.28, fingers = {-0.02, 0.56, 0.82}, palm = {-0.60, 0.40, -0.70}, elbow = {0.35, -1, -0.1}}

-- Four beats of rhythm with the weight rocking over the guitar, then four beats of solo leaning back.
local solo = Rhythm.curve(8, {0.5, 0, 3.5, 0, 4.5, 1, 7, 1})
local guitar = Routine.new{
    id = 15, label = "Luftgitarre", note = "Die rechte Hand schlägt an, die linke greift am Hals. Auf das Solo folgt die Rücklage.",
    beats = 8, shape = {l = "grip", r = "pick"},
    steps = {
        {0.5, 0.20, -0.08, turn = 0.30, heel = 0.18, span = 0.4}, {1, 0.20, -0.08, turn = 0.30, span = 0.4},
        {2.5, 0.20, -0.08, turn = 0.30, heel = 0.18, span = 0.4}, {3, 0.20, -0.08, turn = 0.30, span = 0.4},
        left = {{4, 0.20, 0.17, turn = 0.20, span = 0.6}, {7.9, 0.17, 0.09, turn = 0.20, span = 0.6}},
    },
    arms = {
        {0, strumDown, span = 0.5}, {0.5, strumUp, span = 0.5}, {1, strumDown, span = 0.5}, {1.5, strumUp, span = 0.5},
        {2, strumDown, span = 0.5}, {2.5, strumUp, span = 0.5}, {3, strumDown, span = 0.5}, {3.5, strumUp, span = 0.5},
        {4, strumDown, span = 0.5}, {4.5, strumUp, span = 0.5}, {5, strumDown, span = 0.5}, {5.5, strumUp, span = 0.5},
        {6, strumDown, span = 0.5}, {6.5, strumUp, span = 0.5}, {7, strumDown, span = 0.5}, {7.5, strumUp, span = 0.5},
        left = {{0, neckFar, span = 0.4}, {2, neckNear, span = 0.4}, {3, neckFar, span = 0.4}, {4.5, neckNear, span = 0.5},
                {5.5, neckFar, span = 0.4}, {6.25, neckNear, span = 0.4}, {7, neckFar, span = 0.4}, {7.5, neckNear, span = 0.3}},
    },
    move = function(p, beat)
        local lean, rock, nod = solo(beat), sway(beat, 4, 0.2), hit(beat, 0.1)
        p.transfer = 0.35 * rock * (1 - lean) + 0.20 * lean
                     + 0.55 * (Rhythm.between(beat, 2.9, 3.9, 8) + Rhythm.between(beat, 6.9, 7.8, 8))
        p.bow, p.push = 0.20 + 0.09 * nod - 0.40 * lean, 0.05 * lean
        p.dip, p.chest = 0.036 + 0.020 * nod + 0.050 * lean, -0.20 + 0.10 * rock
        p.lean, p.roll = 0.05 + 0.03 * rock, 0.08 - 0.05 * rock
        p.pitch, p.yaw = -0.06 - 0.20 * nod * (1 - lean) + 0.24 * lean, 0.24 - 0.16 * lean
        p.smile, p.brow, p.squint = 0.16 - 0.20 * lean, 0.02 + 0.28 * lean + 0.10 * nod, 0.20 + 0.45 * lean
    end,
}

-- Both feet leave the ground together and land on the balls. The places differ a little from jump to jump.
local function bounce(places)
    local steps = {}
    for i, place in ipairs(places) do
        local beat = i - 1
        steps[2 * i - 1] = {beat, place[1], place[2], turn = 0.18, heel = 0.30, lift = 0.10, span = 0.5}
        steps[2 * i] = {beat + 0.22, place[1], place[2], turn = 0.18, heel = 0.03, span = 0.2}
    end
    return steps
end
local feet = bounce{{0.13, 0}, {0.16, 0.04}, {0.14, 0.02}, {0.12, -0.05}}
feet.left = bounce{{0.15, 0.03}, {0.12, -0.03}, {0.15, -0.05}, {0.13, 0.04}}

local pogo = Routine.new{
    id = 16, form = "open", label = "Pogo", note = "Springen auf der Stelle, mit beiden Füßen auf jeden Schlag. Die Fäuste gehen mit.",
    beats = 4, shape = "fist", steps = feet,
    arms = {{0.1, Arms.fist}, {0.6, Arms.bent}, {1.1, Arms.fist}, {2.5, Arms.low}, {3.5, Arms.low}, shift = 2},
    move = function(p, beat)
        local air = sway(beat, 1, 0.75)
        p.dip, p.bow = 0.034 - 0.088 * air, 0.13 - 0.05 * air
        p.chest, p.transfer = 0.16 * sway(beat, 4, 0.3), 0.10 * sway(beat, 4, 1.3)
        p.pitch, p.roll = 0.05 - 0.13 * sway(beat, 1, 0.15), 0.08 * sway(beat, 4, 1)
        p.smile, p.brow, p.squint = 0.55, 0.25 + 0.15 * air, 0.15
    end,
}

return {label = "Rock", tempo = 126, range = {108, 140}, accents = {41, 43}, headbang, guitar, pogo}
