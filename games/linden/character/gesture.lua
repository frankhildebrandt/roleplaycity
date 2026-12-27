local Gesture = {}
local sin, cos, pi = math.sin, math.cos, math.pi
local fingers = {"index", "middle", "ring", "pinky"}

-- Left arm in local space, with the palm facing the thigh. Mirror yaw and roll on the right.
local rest = {
    {{-0.11, 0.07, 0.55}, {-0.41, 0.17, 0.10}, {-0.04, 0.24, 0.11}},
    {{-0.13, 0.08, 0.52}, {-0.32, 0.17, 0.13}, {0.04, 0.31, 0.04}},
}
local lap = {
    {{0.00, -0.43, 0.52}, {0.08, -0.40, -0.37}, {0.13, -0.05, -0.60}},
    {{0.05, -0.43, 0.52}, {0.04, -0.37, -0.35}, {0.09, -0.08, -0.59}},
}

local function bend(pose, name, sign, angle, spread)
    pose:rotate(name, -0.39 * angle + spread, sign * 0.47 * angle, -sign * 0.79 * angle)
end

-- Bend along the knuckle line in the model's bind pose. The little finger closes first.
local function hand(pose, side, sign, grip, spread, wave, hold, tap)
    spread = hold:finger(sign, 5, spread)
    for i, name in ipairs(fingers) do
        local amount = hold:finger(sign, i, grip * (0.73 + i * 0.13))
        bend(pose, name .. "_01_" .. side, sign, amount * 0.75, (2.5 - i) * spread)
        bend(pose, name .. "_02_" .. side, sign, amount, 0)
        bend(pose, name .. "_03_" .. side, sign, amount * 0.57, 0)
    end
    pose:rotate("thumb_01_" .. side, hold:finger(sign, 6, -0.18 * grip) + tap, sign * hold:finger(sign, 7, -0.19 * grip),
                sign * hold:finger(sign, 8, -0.20 * wave))
    grip = hold:finger(sign, 9, grip)
    pose:rotate("thumb_02_" .. side, -0.31 * grip, sign * 0.16 * grip, 0)
    pose:rotate("thumb_03_" .. side, -0.34 * grip, 0, 0)
end

local function arm(pose, side, sign, body, gait, seated, wave, elapsed, breath, hold)
    local weight = sign == 1 and hold.amount or hold.tablet
    wave = wave * (1 - weight)
    local phase = 2 * pi * gait.phase
    local swing = sign * cos(phase + 0.26) * gait.move
    local follow = sign * cos(phase - 0.31) * gait.move
    local arc = sin(elapsed * 12.2)
    local function joint(name, i, pitch, yaw, roll, x, y, z)
        local a, b = rest[body][i], lap[body][i]
        local function mix(k, delta, raised)
            local idle = a[k] + (b[k] - a[k]) * seated + delta
            return idle + (raised - idle) * wave
        end
        pose:rotate(name .. side, hold:arm(sign, i, mix(1, pitch, x), -sign * mix(2, yaw, y), -sign * mix(3, roll, z)))
    end
    pose:rotate("clavicle_" .. side, 0, -swing * 0.058 * (1 - weight), sign * (0.096 * wave + 0.009 * breath))
    joint("upperarm_", 1, swing * (0.43 + 0.24 * gait.run) + breath * 0.014,
          -0.08 * gait.move - 0.16 * gait.run, -0.052 * gait.move, 0.16, -0.13, -0.53)
    joint("lowerarm_", 2, 0.16 * gait.move + 0.57 * gait.run + 0.17 * follow, -0.09 * gait.move,
          -0.065 * gait.move, 0.77 - 0.04 * arc, -0.19 - 0.06 * arc, -1.38 - 0.27 * arc)
    joint("hand_", 3, 0.061 * follow, -0.17 * gait.run, 0,
          0.19 - 0.05 * arc, 0.45 + 0.08 * arc, 0.05 - 0.30 * sin(elapsed * 12.2 - 0.74))
    local grip = 0.36 + 0.09 * gait.move + 0.44 * gait.run - 0.16 * seated + 0.021 * breath
    local spread = (body == 1 and -0.16 or -0.12) * (1 - wave)
    local tap = sign == 1 and (hold.phone + hold.tablet) * 0.065 * math.max(0, sin(5 * breath)) or 0
    hand(pose, side, sign, grip * (1 - wave) + 0.03 * wave, spread, wave, hold, tap)
end

function Gesture.apply(pose, body, gait, seated, wave, elapsed, breath, hold)
    arm(pose, "l", -1, body, gait, seated, wave, elapsed, breath, hold)
    arm(pose, "r", 1, body, gait, seated, 0, elapsed, breath, hold)
end

return Gesture
