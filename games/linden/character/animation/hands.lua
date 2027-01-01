local Rotation = require("games.linden.character.animation.rotation")

-- Curl of the index to the little finger, their spread, three angles at the thumb base and the thumb curl.
local Hands = {
    open = {-0.05, -0.06, -0.05, -0.02, -0.10, 0.02, 0.10, -0.16, 0.04},
    flat = {0.04, 0.05, 0.05, 0.04, -0.22, 0.10, -0.30, 0.20, 0.16},
    soft = {0.24, 0.30, 0.35, 0.40, -0.05, -0.02, -0.05, -0.06, 0.14},
    point = {0.02, 1.50, 1.55, 1.58, -0.05, 0.08, 0.20, 0.72, 2.20},
    fist = {1.50, 1.55, 1.58, 1.58, -0.05, 0.08, 0.20, 0.72, 2.20},
    thumb = {1.50, 1.55, 1.58, 1.58, -0.05, 0.72, 0.30, -0.62, -0.10},
    heart = {0.67, 0.67, 0.67, 0.67, -0.12, -0.84, 0.78, -0.33, 0.17},
    horns = {0.02, 1.50, 1.55, 0.02, -0.05, 0.08, 0.20, 0.72, 2.20},
    pick = {1.05, 1.20, 1.30, 1.38, -0.05, 0.10, 0.12, 0.10, 0.70},
    loose = {0.55, 0.66, 0.74, 0.80, -0.03, 0, 0.02, 0.02, 0.45},
    pole = {1.18, 1.26, 1.33, 1.38, -0.035, 0.08, 0.12, 0.34, 1.25},
    grip = {0.42, 0.46, 0.50, 0.54, -0.04, 0.10, 0.04, -0.22, 0.20},
}
local fingers = {"index", "middle", "ring", "pinky"}
local share = {0.75, 1, 0.57}
local joints = {l = {}, r = {}}
for side, names in pairs(joints) do
    for i, finger in ipairs(fingers) do
        for k = 1, 3 do names[3 * (i - 1) + k] = ("%s_0%d_%s"):format(finger, k, side) end
    end
    for k = 1, 3 do names[12 + k] = ("thumb_0%d_%s"):format(k, side) end
end

-- Tabulate the turn of the index to the little finger around their own knuckles. Those lines are not parallel, which
-- brings the tips together as a fist closes.
local hinges = {{-0.550, 0.627, -0.551}, {-0.423, 0.480, -0.768}, {-0.325, 0.367, -0.871}, {-0.248, 0.279, -0.927}}
local first, step, turns = -0.8, 0.04, {}
for i, hinge in ipairs(hinges) do
    local pitches, yaws, rolls, turn = {}, {}, {}, Rotation.new()
    for k = 1, 72 do
        Rotation.around(turn, hinge[1], hinge[2], hinge[3], first + (k - 1) * step)
        pitches[k], yaws[k], rolls[k] = Rotation.angles(turn)
    end
    turns[i] = {pitches, yaws, rolls}
end

local function bend(pose, joint, sign, turn, angle, spread)
    local place = math.max(1, math.min(71, (angle - first) / step + 1))
    local k, pitches, yaws, rolls = math.floor(place), turn[1], turn[2], turn[3]
    local t = place - k
    pose:rotate(joint, pitches[k] + (pitches[k + 1] - pitches[k]) * t + spread,
                sign * (yaws[k] + (yaws[k + 1] - yaws[k]) * t), sign * (rolls[k] + (rolls[k + 1] - rolls[k]) * t))
end

-- Hang loosely at low effort and close towards a fist while running. The little finger closes first.
function Hands.relax(shape, effort, spread)
    for i = 1, 4 do shape[i] = effort * (0.73 + 0.13 * i) end
    shape[5], shape[6], shape[7], shape[8], shape[9] = spread, -0.18 * effort, -0.19 * effort, 0, effort
end

function Hands.mix(shape, target, weight)
    for i = 1, 9 do shape[i] = shape[i] + (target[i] - shape[i]) * weight end
end

function Hands.apply(pose, side, sign, shape)
    local names, curl = joints[side], shape[9]
    for i = 1, 4 do
        for k = 1, 3 do
            bend(pose, names[3 * (i - 1) + k], sign, turns[i], shape[i] * share[k], k == 1 and (2.5 - i) * shape[5] or 0)
        end
    end
    pose:rotate(names[13], shape[6], sign * shape[7], sign * shape[8])
    pose:rotate(names[14], -0.31 * curl, sign * 0.16 * curl, 0)
    pose:rotate(names[15], -0.34 * curl, 0, 0)
end

return Hands
