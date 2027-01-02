local Figure = require("tests.animation_figure")
local Acts = require("games.linden.activities")
local State = require("games.linden.state")
local Look = require("games.linden.character.look")
local Shape = require("games.linden.character.figure")
local Last = require("games.linden.character.animation.soles")
local waist = require("games.linden.character.animation.idle.waist")
local abs, sqrt = math.abs, math.sqrt
local play = "emote:13"

-- Measure angles and sole contacts on the final skeleton, after inverse kinematics and shoe lift.
local function bend(f, a, b, c)
    local ab, bc, ac = f:distance(a, b), f:distance(b, c), f:distance(a, c)
    return math.deg(math.acos((ac^2 - ab^2 - bc^2) / (2 * ab * bc)))
end

local function step(f, before, rate, clearance, full)
    local scale, grounded = f.motion.scale, 0
    local tolerance = f.terrain and 0.002 or 0.0001
    local hx, hy, hz = f:near("pelvis")
    for i, side in ipairs({"l", "r"}) do
        local low, slip, down = f:contact(i)
        assert(low > -tolerance and low < 0.06 and slip < 0.0001, "Foot through the floor or sliding")
        if down then
            assert(low < tolerance)
            grounded = grounded + 1
        end
        local x, y, z = f:at("foot_" .. side)
        local last = before[i]
        if last then
            local speed = rate * sqrt((x - last[1])^2 + (y - last[2])^2 + (z - last[3])^2)
            assert(speed < 1.65, "Foot jumped")
        end
        before[i] = {x, y, z}
        assert(abs(x) < scale * 0.24 and abs(z) < scale * 0.16)
        local knee = bend(f, "thigh_" .. side, "calf_" .. side, "foot_" .. side)
        assert(knee > 10 and knee < 65)
        for _, name in ipairs({"hand_", "thumb_03_", "middle_03_", "pinky_01_"}) do
            local u, v, w = f:near(name .. side)
            if v - hy < scale * 0.15 then
                assert((u-hx)^2 + (w-hz)^2 > (clearance * scale)^2, "Hand crossed the waist")
            end
        end
        if full then
            local elbow = bend(f, "upperarm_" .. side, "lowerarm_" .. side, "hand_" .. side)
            assert(elbow > 68 and elbow < 125)
        end
    end
    assert(grounded > 0 and bend(f, "spine_03", "neck_01", "head") < 30)
    local _, shoulder = f:near("spine_03")
    assert(shoulder - hy > 0.97 * f:distance("pelvis", "spine_03"))
    return grounded
end

-- The observer receives 15 poses a second and misses the first wrap. Contacts alternate every
-- beat while both the support side and the higher hand change once a second.
local function watch(body, rate, walk, height, cut)
    local look = Look.neutral()
    look.body, look.height, look.build = body, height, height
    for _, field in ipairs(Shape.fields) do look[field] = height end
    local sole = cut and Last(body, cut)
    local f = Figure.new(body, {walk = walk}, nil, height, sole, look):run(0.5, rate)
    local source = {x = 0, z = 0, state = {look = Look.encode(look), walk = walk, mode = 1, floor = 6}}
    local start, scale, clearance = f:distance("foot_l", "foot_r"), f.motion.scale, waist(look)
    local act, before, last, rising, dips = f.motion.act, {}, 0, false, 0
    assert(Acts.play(source, play))
    for i = 0, rate * 4.7 do
        if i == 4 * rate then assert(Acts.play(source, "dance:stop")) end
        if i % (rate / 15) == 0 and i ~= 2 * rate then
            f.player.state = assert(State.decode(State.encode(source.state)))
        end
        f:apply(1 / rate)
        local full = i >= rate and i < 4 * rate
        local grounded = step(f, before, rate, clearance, full)
        if i == 0 then assert(act.weight == 0 and f:distance("foot_l", "foot_r") == start) end
        local x, y = f:at("pelvis")
        if full then
            assert(act.weight == 1 and abs(act.time - i / rate) < 0.004)
            if y > last and not rising then dips = dips + 1 end
            if i % (rate / 2) == 0 then
                local span = f:distance("foot_l", "foot_r") / (scale * f.motion.gait.scale)
                assert(grounded == 2)
                if i % rate == 0 then
                    local side = i % (rate * 2) == 0 and -1 or 1
                    local _, left = f:at("hand_l")
                    local _, right = f:at("hand_r")
                    assert(span > 0.14 and span < 0.27)
                    assert(x * side > 0.10 * scale and (left - right) * side > 0.14 * scale)
                else
                    assert(span > 0.34 and abs(x) < 0.025)
                end
            end
        end
        rising, last = y > last, y
        Acts.tick(source, 1 / rate)
    end
    assert(dips == 6 and not f.motion.gait.dancing and act.fade == 0 and act.weight == 0)
    assert(abs(f:distance("foot_l", "foot_r") - start) < 0.0001)
end

-- A late first packet can arrive while one heel is up in the narrowest idle stance.
local function delayed(body, age, grade)
    local ground = {height = function(_, x, z) return grade * x - 0.1 * z end}
    local f = Figure.new(body, {walk = 4}, ground):run(3.2, 30)
    local p, before = f.player, {{f:at("foot_l")}, {f:at("foot_r")}}
    for i = 1, 2 do f:contact(i) end
    assert(Acts.play(p, play))
    p.state.wave = 2 - age
    for i = 1, 140 do
        f:apply(1 / 60)
        step(f, before, 60, 0.14)
        assert(f:distance("foot_l", "foot_r") > 0.13 * f.motion.scale)
        Acts.tick(p, 1 / 60)
    end
end

-- Join at the wrap, on either side of the touch or mid-swing. No second wind-up on arrival.
local function leave(body, age, speed)
    local f = Figure.new(body, {emote = 13, wave = 2 - age})
    f:apply(1)
    local p, act, gait = f.player, f.motion.act, f.motion.gait
    assert(gait.dancing and act.weight == 1 and abs(act.time % 2 - age) < 0.001)
    p.speed = speed
    Acts.tick(p, 1 / 60)
    assert(p.state.wave == 0)
    f:step(1 / 60)
    assert(not gait.dancing and act.fade > 0.95 and act.weight == 0)
    f:run(0.6)
    assert(act.fade == 0 and act.dip == 0 and act.transfer == 0)
end

-- Both feet start on the platform or one on each level. Include the toe tip during
-- the swing and follow the supporting sole until the dancer has returned to idle.
local function ledge(body, x, z, yaw, options)
    options = options or {}
    local facing = options.facing or 1
    local platform = {height = function(_, u, v) return u < 0 and v * facing < 0 and 0.15 or 0 end}
    local sole = options.cut and Last(body, options.cut)
    local f = Figure.new(body, {walk = options.walk or 1}, platform, options.height, sole)
    local p, raised, travel = f.player, 0, 0
    -- Let the idle shift carry the pelvis over the edge before the first beat.
    p.id, p.x, p.z, p.yaw = 2, x, z or -1, yaw or 0
    f:run(options.wait or 3.2, 30)
    local start = f:distance("foot_l", "foot_r")
    assert(Acts.play(p, play))
    p.state.wave = p.state.wave - (options.age or 0)
    local stop = options.stop or 180
    for i = 0, stop + 41 do
        if i == stop then assert(Acts.play(p, "dance:stop")) end
        f:apply(i == 0 and options.gap or 1 / 60)
        travel = math.max(travel, abs(start - f:distance("foot_l", "foot_r")))
        local support = false
        for side = 1, 2 do
            local low, slip, down = f:contact(side)
            assert(low > -0.001 and slip < 0.0001, "Sole cut through the step or slid")
            if down then
                assert(low < 0.01, "Supporting leg fell short")
                support = true
            end
            if low > 0.015 then raised = raised + 1 end
        end
        assert(support, "Lost contact at the edge")
        Acts.tick(p, 1 / 60)
    end
    assert(raised > 30 and not f.motion.gait.dancing)
    return travel
end

for body = 1, 2 do
    watch(body, 30, 1, 1)
    watch(body, 60, 4, 5, 29)
    watch(body, 120, 6, 9, 46)
    delayed(body, 0.067, 0.06)
    delayed(body, 0.38, -0.06)
    assert(ledge(body, -1) > 0.08, "Shortened a step on a level platform")
    for _, x in ipairs({-0.19, -0.01, 0.01}) do
        local travel = ledge(body, x)
        assert(travel > 0.03 and travel < 0.07)
    end
    ledge(body, 0.2, -0.04, math.rad(60))
    ledge(body, 0.19, -1, math.rad(90), {cut = 1})
    leave(body, 0, 3.25)
    leave(body, 0.75, 1.55)
    leave(body, 1.03, 5.80)
    leave(body, 1.99, 7.60)
end

-- A relaxed heel can lie beyond the usual step. Approach the riser from both levels.
for _, age in ipairs({0, 0.067, 0.38}) do
    local late = {walk = 4, height = 1, age = age, stop = 114}
    ledge(2, -0.05, -1, math.rad(90), late)
    ledge(2, 0.05, -1, math.rad(270), late)
    -- Here the ball hangs over the edge and only the heel can take the weight.
    ledge(1, -0.08, -1, math.pi, late)
end

-- The flat footprint clears the step, but the rolling heel would clip it.
ledge(2, 0.05, -1, math.rad(270), {walk = 5, height = 1, age = 0.067, stop = 114})

-- After a break in visibility the normal stance fits. Discard stale footprints.
local resumed = {walk = 4, height = 1, age = 0.38, gap = 0.38, stop = 114}
assert(ledge(2, 0.05, -1, math.rad(270), resumed) > 0.08)

-- A figure seen for just one frame can already be transferring weight at either corner.
ledge(2, 0.11, -0.08, math.pi / 2, {walk = 4, age = 0.067, wait = 1 / 30})
ledge(1, -0.09, 0.06, math.pi, {walk = 4, age = 0.067, wait = 1 / 30, facing = -1})
