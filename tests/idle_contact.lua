local Figure = require("tests.animation_figure")
local Look = require("games.linden.character.look")
local last = require("games.linden.character.animation.soles")
local Styles = require("games.linden.character.animation.idle.styles")
local moment = require("tests.idle_moment")
local flat = {height = function() return 0 end}
local step = {height = function(_, u) return u < 0 and 0.15 or 0 end}

-- The hips can cross a riser without either shoe moving. Check the finished
-- pose, including the first few strides along the edge as idle lets go.
local function ledge(body, x, yaw, speed, terrain)
    local f = Figure.new(body, {walk = 4}, terrain or step)
    local p = f.player
    p.id, p.x, p.yaw, p.speed = 2, x, yaw, speed
    f:run(1, 30)
    local _, previous = f:at("pelvis")
    local crossed = false
    for _ = 1, 96 do
        f:apply(1 / 30)
        crossed = crossed or f.terrain:height(f.motion.x, f.motion.z) ~= f.motion.root.tread
        local _, y = f:at("pelvis")
        assert(math.abs(y - previous) < 0.01, "Idle sway changed the height of the whole body")
        previous = y
        for side = 1, 2 do
            local clearance, slip, planted = f:contact(side)
            assert(planted and math.abs(clearance) < 0.001 and slip < 0.001, "Idle sole missed the step")
        end
    end
    if yaw ~= 0 then return end
    assert(crossed, "The pelvis never crossed the edge")
    p.speed = 1.55
    for _ = 1, 90 do
        f:step(1 / 60)
        local _, y = f:at("pelvis")
        assert(math.abs(y - previous) < 0.05, "Lost the ground reference when setting off")
        previous = y
    end
end

ledge(2, 0.015, 0, 0)
ledge(1, 0.05, math.pi / 2, 0.0001) -- The smoothed speed of a remote figure tends to zero.
ledge(1, 0.20, math.pi / 2, 0) -- Only the toe reaches the upper level.

-- Klint's curb slopes down by 31 mm over the first 32 cm of pavement.
ledge(1, 0.005, 0, 0, {height = function(_, u)
    return u < 0 and 0.12 + 0.031 * math.max(0, 1 + u / 0.32) or 0
end})

-- Even at the foot of a ramp, a settled pose only samples the root and the avatar.
for _, grade in ipairs({0, 0.35}) do
    local probes = 0
    local ground = {height = function(_, x)
        probes = probes + 1
        return grade * math.max(x, 0)
    end}
    local f = Figure.new(1, {walk = 4}, ground):run(3.2, 30)
    probes = 0
    f:run(1, 30)
    assert(probes <= 60, "Idle checked the same footprint every frame")
    f.player.yaw, f.player.speed = -math.pi / 2, 3.25
    local feet = f.motion.gait.feet
    for _ = 1, 30 do
        f:step(1 / 30)
        assert(not (feet[1].onStep or feet[2].onStep), "Mistook a long stride up a ramp for a step")
    end
end

-- Both soles stay on their spot during a minute of weight shifts and gestures.
local function feet(body, walk, height, cut)
    local figure = Figure.new(body, {walk = walk}, flat, height, last(body, cut))
    figure.player.id, figure.time = walk + 10 * height, 100
    figure:run(4)
    local start, reach, eye = {}, 0, figure.motion.eyeY
    local gain = figure.motion.gait.gain * figure.motion.scale
    for index = 1, 2 do start[index] = figure.motion.gait.feet[index].planted end
    for _ = 1, 60 * 30 do
        figure:run(1 / 30, 30)
        for index = 1, 2 do
            local low, slip, planted = figure:contact(index)
            assert(planted and start[index], "A waiting foot left the ground")
            assert(math.abs(low) < 0.006, "A sole floats or sinks in")
            assert(slip < 0.0015, "A waiting foot slips")
        end
        assert(figure.motion.eyeY == eye)
        reach = math.max(reach, math.abs(figure.motion.offset - gain))
    end
    assert(reach < 0.03, "The hips bob")
end

local function acting(body, walk, act, hand, width)
    local id, time = moment(walk, act, hand)
    local figure = Figure.new(body, {walk = walk}, flat)
    figure.player.id, figure.time = id, time - 5
    figure.motion.idle:fit(width)
    figure:run(5)
    assert(not width or figure.motion.idle.hold > 0.95, "The act does not show")
    return figure
end

-- Read a joint from the hips: outwards on the side of the hand, upwards and forwards.
local function from(figure, base, joint, hand)
    local x, y, z = figure:near(base)
    local a, b, c = figure:near(joint .. hand)
    return (a - x) * (hand == "l" and -1 or 1), b - y, c - z
end

-- Knuckles touch the hip, both hands meet in front of the body and the forearm lies before the waist, however wide.
local function hands(body, width)
    for _, hand in ipairs({"l", "r"}) do
        local out, up = from(acting(body, 1, "hip", hand, width), "pelvis", "middle_01_", hand)
        assert(math.abs(out - width) < 0.035 and up > 0.03, "The hand misses the hip")
        local wrist, _, ahead = from(acting(body, 4, "forearm", hand, width), "pelvis", "hand_", hand)
        assert(wrist > 0.1 and ahead > 0.82 * width - 0.01, "The forearm cuts through the waist")
        local side, over = from(acting(body, 2, "neck", hand, width), "neck_01", "middle_01_", hand)
        assert(side > 0.05 and math.abs(over) < 0.06, "The hand misses the neck")
    end
    local figure = acting(body, 1, "clasp", "r", width)
    local left, _, inner = from(figure, "pelvis", "middle_01_", "l")
    local right, _, outer = from(figure, "pelvis", "middle_01_", "r")
    assert(math.abs(left) < 0.05 and math.abs(right) < 0.05 and outer - inner > 0.015, "The hands do not meet")
    assert(inner > 0.09 + 0.45 * width, "The hands sink into the body")
end

for body = 1, 2 do
    for walk = 1, #Styles do
        for _, height in ipairs({1, 5, Look.limits.height}) do feet(body, walk, height) end
        feet(body, walk, 5, 29)
        feet(body, walk, 5, 46)
    end
    for _, width in ipairs({0.14, 0.18, 0.24, 0.30}) do hands(body, width) end
    assert(not acting(body, 2, "neck", "r").motion.idle.act.arm, "The hand reaches through bulky clothes")
end
