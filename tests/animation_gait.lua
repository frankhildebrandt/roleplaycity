local Figure = require("tests.animation_figure")
local Walks = require("games.linden.character.animation.walks")
local min, max, abs, sqrt = math.min, math.max, math.abs, math.sqrt
local rate = 120

local function range() return {low = 1e9, high = -1e9} end

local function widen(r, value)
    r.low, r.high = min(r.low, value), max(r.high, value)
end

local function size(r) return r.high - r.low end

-- Angle at the middle of three joints, 0 when they form a straight line.
local function bend(figure, a, b, c)
    local ab, bc, ac = figure:distance(a, b), figure:distance(b, c), figure:distance(a, c)
    return math.pi - math.acos(max(-1, min(1, (ab^2 + bc^2 - ac^2) / (2 * ab * bc))))
end

-- Walk at a constant speed and collect what an observer would see.
local function observe(body, style, speed)
    local figure = Figure.new(body, {walk = style})
    figure.player.speed = speed
    figure:run(1.5, rate)
    local seen = {hips = range(), head = range(), hand = range(), reach = range(), elbow = range(), arm = range(), track = range(),
                  knee = 0, fold = 9, air = 0, both = 0, wide = 0, lean = 0, opposed = 0, frames = 0}
    local calf
    for _ = 1, 2 * rate * figure.motion.gait.length / speed do
        figure:step(1 / rate)
        local grounded = 0
        for i = 1, 2 do
            local low, slip, planted = figure:contact(i)
            assert(low > -0.002, "Foot through the ground")
            assert(not planted or low < 0.006 and slip < 0.003, "Foot slid or floated during contact")
            grounded = grounded + (planted and 1 or 0)
        end
        local kx, ky, kz = figure:at("calf_l")
        if calf then seen.knee = max(seen.knee, rate * sqrt((kx - calf[1])^2 + (ky - calf[2])^2 + (kz - calf[3])^2)) end
        calf = {kx, ky, kz}
        local hx, hy, hz = figure:near("hand_l")
        local _, hip = figure:near("pelvis")
        local _, shoulder, trunk = figure:near("spine_03")
        local _, _, elbow = figure:near("lowerarm_l")
        local fx, _, foot = figure:near("foot_l")
        local _, head, front = figure:near("head")
        widen(seen.hips, figure.motion.offset)
        widen(seen.head, head)
        widen(seen.hand, (hy - hip) / (shoulder - hip))
        widen(seen.reach, hz)
        widen(seen.elbow, elbow - trunk)
        widen(seen.arm, bend(figure, "upperarm_l", "lowerarm_l", "hand_l"))
        if figure.motion.gait.feet[1].planted then widen(seen.track, fx) end
        seen.fold = min(seen.fold, figure:distance("thigh_l", "foot_l"))
        seen.air, seen.both = seen.air + (grounded == 0 and 1 or 0), seen.both + (grounded == 2 and 1 or 0)
        seen.wide, seen.lean = seen.wide - hx, seen.lean + front
        seen.opposed, seen.frames = seen.opposed - hz * foot, seen.frames + 1
    end
    for _, name in ipairs({"air", "both", "wide", "lean"}) do seen[name] = seen[name] / seen.frames end
    seen.length, seen.leg = figure.motion.gait.length, 0.88 * figure.motion.gait.scale
    assert(seen.knee < 1.7 * speed + 4.8, "Knee snapped")
    assert(seen.opposed > 0, "The arm swings with its own leg")
    return seen
end

-- Every way of walking keeps firm contact at every speed. Walking always has a foot on the ground, running flies.
local function contacts(body)
    for style = 1, #Walks do
        for _, speed in ipairs({0.6, 1.55, 3.25, 5.8, 7.6}) do
            local seen = observe(body, style, speed)
            if speed < 2 then assert(seen.air == 0 and seen.both > 0.08, "Walking lost its double support") end
            if speed > 3 then assert(seen.air > 0.2 and seen.both == 0, "Running without a flight phase") end
            assert(size(seen.hips) < (speed > 2 and 0.115 or 0.085), "Hips bounce too much")
        end
    end
end

-- Observed on runners: the heel folds up towards the thigh, bent elbows pass well behind the trunk, the hands swing
-- between the hips and the chest, and the head hardly moves with the hips.
local function running(body)
    for _, speed in ipairs({3.25, 5.8, 7.6}) do
        local seen = observe(body, 1, speed)
        assert(seen.fold < (speed > 5 and 0.50 or 0.64) * seen.leg, "Heel stays far from the thigh")
        assert(seen.arm.low > 1.2 and seen.arm.high < 2.1, "Elbow opened or closed while running")
        assert(seen.elbow.low < -0.11, "Elbow stays beside the trunk")
        assert(seen.hand.low > 0.2 and seen.hand.high < 0.8 + 0.16 * speed and size(seen.hand) > 0.5, "Hand leaves its arc")
        assert(size(seen.head) < size(seen.hips) + 0.018, "Unsteady head")
    end
end

-- Each style differs from the neutral walk in its own characteristic measure.
local function styles(body)
    local seen = {}
    for style = 1, #Walks do seen[style] = observe(body, style, 1.55) end
    local neutral, casual, brisk, elegant, bouncy, heavy = unpack(seen)
    local function track(s) return abs(s.track.low + s.track.high) / 2 end
    assert(#Walks == 6 and casual.lean > neutral.lean + 0.02 and casual.reach.high < neutral.reach.high - 0.03)
    assert(brisk.length < 0.93 * neutral.length and brisk.arm.low > neutral.arm.high, "Brisk arms are not bent")
    assert(track(elegant) < 0.6 * track(neutral) and elegant.length > neutral.length)
    assert(size(bouncy.hips) > 1.3 * size(neutral.hips))
    assert(track(heavy) > 1.6 * track(neutral) and heavy.wide > neutral.wide + 0.06)
end

for body = 1, 2 do
    contacts(body)
    running(body)
    styles(body)
end
