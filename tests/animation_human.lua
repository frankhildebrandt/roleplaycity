local Figure = require("tests.animation_figure")
local Reference = require("tests.animation_reference")
local atan, cos, sin, pi, sqrt = math.atan2, math.cos, math.sin, math.pi, math.sqrt
local degrees, steps = 180 / pi, 40

-- Lean of the line between two joints against the vertical, positive when the lower end is ahead.
local function lean(a, b) return degrees * atan(b[3] - a[3], a[2] - b[2]) end

-- Turn and tilt of the line between a pair of joints, positive when the right one is ahead or higher.
local function pair(figure, name, root)
    local l, r = {figure:at(name .. "_l")}, {figure:at(name .. "_r")}
    return degrees * atan(l[3] - r[3], r[1] - l[1]), degrees * atan(r[2] - l[2], r[1] - l[1])
end

-- Read one moment of a walk along -z in the same way as scripts/characters/gait_reference.py reads a recording.
local function read(figure)
    local function at(joint)
        local x, y, z = figure:at(joint)
        return {x - figure.player.x, y, figure.player.z - z}
    end
    local seen, pelvis, neck = {}, at("pelvis"), at("neck_01")
    seen.pelvisYaw, seen.pelvisRoll = pair(figure, "thigh")
    seen.shoulderYaw = pair(figure, "upperarm")
    seen.trunk, seen.hipUp, seen.hipSide = -lean(neck, pelvis), 100 * pelvis[2], 100 * pelvis[1]
    local hip, knee, ankle = at("thigh_l"), at("calf_l"), at("foot_l")
    local shoulder, elbow, hand = at("upperarm_l"), at("lowerarm_l"), at("hand_l")
    seen.thigh, seen.arm = lean(hip, knee), lean(shoulder, elbow)
    seen.knee, seen.elbow = seen.thigh - lean(knee, ankle), lean(elbow, hand) - seen.arm
    return seen
end

-- Sample one full cycle that starts as the left heel lands.
local function cycle(body, speed)
    local figure = Figure.new(body)
    figure.player.speed = speed
    figure:run(3, 120)
    local gait, rows = figure.motion.gait, {}
    local period = gait.length * figure.motion.scale / speed
    figure:step((1 - gait.phase) * period)
    for i = 1, steps do
        rows[i] = read(figure)
        for _ = 1, 10 do figure:step(period / steps / 10) end
    end
    return rows
end

-- Describe a curve by its mean and by the size and moment of its first or second harmonic.
local function describe(rows, name, wave)
    local mean, c, s = 0, 0, 0
    for i, row in ipairs(rows) do
        local angle = 2 * pi * wave * (i - 1) / steps
        mean, c, s = mean + row[name] / steps, c + row[name] * cos(angle) * 2 / steps, s + row[name] * sin(angle) * 2 / steps
    end
    return mean, sqrt(c * c + s * s), atan(s, c) / (2 * pi * wave) % (1 / wave)
end

-- Each movement has the size of the recorded people, happens at their moment of the stride and around their posture.
for body = 1, 2 do
    for _, gait in ipairs(Reference) do
        local rows = cycle(body, gait.speed)
        for name, goal in pairs(gait.curves) do
            local mean, size, peak = describe(rows, name, goal.wave)
            local late = math.abs((peak - goal.peak + 0.5 / goal.wave) % (1 / goal.wave) - 0.5 / goal.wave)
            local text = ("%s, rig %d, %s: mean %.1f, size %.1f at %.2f instead of %.1f, %.1f at %.2f"):format(
                gait.name, body, name, mean, size, peak, goal.mean or mean, goal.size, goal.peak)
            assert(math.abs(size - goal.size) <= goal.within, text)
            assert(late <= 0.07, text)
            assert(not goal.mean or math.abs(mean - goal.mean) <= goal.around, text)
        end
    end
end
