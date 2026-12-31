local Figure = require("tests.animation_figure")
local Emotes = require("games.linden.character.animation.emotes")
local sin, cos, min, max, abs, sqrt = math.sin, math.cos, math.min, math.max, math.abs, math.sqrt
local arms = {"upperarm_l", "lowerarm_l", "hand_l", "middle_03_l", "upperarm_r", "lowerarm_r", "hand_r", "middle_03_r"}

local function begin(figure, emote)
    figure.player.state.wave, figure.player.state.emote = 2, emote
    return figure
end

local function spots(figure, joints)
    local list = {}
    for i, joint in ipairs(joints) do list[i] = {figure:near(joint)} end
    return list
end

-- Largest distance between two lists of joint positions.
local function apart(a, b)
    local worst = 0
    for i = 1, #a do
        worst = max(worst, sqrt((a[i][1] - b[i][1])^2 + (a[i][2] - b[i][2])^2 + (a[i][3] - b[i][3])^2))
    end
    return worst
end

-- Largest way of an arm joint between two frames.
local function pace(figure, seconds)
    local before, worst = spots(figure, arms), 0
    for _ = 1, seconds * 60 do
        local now = spots(figure:run(1 / 60), arms)
        worst, before = max(worst, apart(now, before)), now
    end
    return worst
end

-- Another choice at any time continues from the pose it interrupts, even in quick succession.
local function switches(body)
    for first in ipairs(Emotes) do
        for second in ipairs(Emotes) do
            local figure = begin(Figure.new(body):run(0.5), first):run(0.15 * (1 + (first + second) % 5))
            assert(pace(begin(figure, second), 0.1) < 0.16, "A gesture jumped")
            assert(pace(begin(figure, first), 0.5) < 0.16, "A gesture jumped")
        end
    end
end

-- A handset keeps its hand and moves one-handed gestures to the other side. A tablet leaves only the head free.
local function devices(body)
    local function compare(device, emote)
        local idle, figure = Figure.new(body, {device = device}):run(1.5), Figure.new(body, {device = device}):run(0.5)
        begin(figure, emote):run(1)
        local a, b = spots(idle, arms), spots(figure, arms)
        return apart({unpack(a, 1, 4)}, {unpack(b, 1, 4)}), apart({unpack(a, 5, 8)}, {unpack(b, 5, 8)}),
               apart({{idle:near("head", nil, -0.1)}}, {{figure:near("head", nil, -0.1)}})
    end
    for _, device in ipairs({1, 3}) do
        local left, right = compare(device, 4)
        assert(left > 0.3 and right < 0.02, "The thumb belongs to the free hand")
        left, right = compare(device, 9)
        assert(left < 0.02 and right < 0.02, "Clapping with a phone")
        left, right = compare(device, 6)
        assert(left > 0.3 and right < 0.05, "A shrug works with one arm")
    end
    local left, right = compare(2, 1)
    assert(left < 0.02 and right < 0.02, "Waving with a tablet")
    local _, _, head = compare(2, 3)
    assert(head > 0.01, "The head stays free")
end

-- A load rests on level forearms in front of the chest, whether standing or walking. Only the head still gestures.
local function carries(body)
    local figure, size = Figure.new(body, {carry = 7}):run(1), body == 1 and 1 or 0.9
    local function held()
        local left, right = {figure:near("hand_l")}, {figure:near("hand_r")}
        local _, elbow = figure:near("lowerarm_r")
        assert(abs(left[2] - right[2]) < 0.03 and abs(left[3] - right[3]) < 0.03, "The load tilts")
        assert(abs(right[2] - elbow) < 0.08 and min(left[3], right[3]) > 0.26 * size, "The forearms are not level")
        local gap = figure:distance("middle_01_l", "middle_01_r")
        assert(gap > 0.34 * size and gap < 0.40 * size, "The hands lost the load")
        return right[2]
    end
    local height = held()
    local x, y, z = figure.motion:grasp()
    local ax, ay, az = figure:at("middle_01_l")
    local bx, by, bz = figure:at("middle_01_r")
    figure.motion.ground = figure.ground
    assert(apart({{x, y, z}}, {{(ax + bx) / 2, (ay + by) / 2, (az + bz) / 2}}) < 0.001, "The load floats beside the hands")
    figure.player.speed = 1.55
    for _ = 1, 90 do
        figure:step(1 / 60)
        assert(abs(held() - height) < 0.11, "The load bounces")
    end
    figure.player.speed = 0
    local before = spots(figure:run(1), arms)
    assert(apart(spots(begin(figure, 4):run(1), arms), before) < 0.03, "Let go of the load for a gesture")
end

-- The hands open to the width of a load across the chest in metres, whatever the height of the figure. They follow a
-- turned load without a jump and keep their distance until it stands on the ground.
local function spans(body)
    local load = {w = 0.60, d = 0.40, qy = sin(0.5), qw = cos(0.5)}
    local place = {dynamic = {list = {[7] = load}}, height = function() return 0 end}
    local figure = Figure.new(body, {carry = 7}, place, 9)
    figure.player.yaw = 1
    local function gap() return figure:distance("middle_01_l", "middle_01_r") end
    local function fits(width, message) assert(abs(gap() - 0.9 * width - 0.036) < 0.012, message) end
    figure:run(1)
    fits(0.60, "The hands miss the sides of the load")
    load.qy, load.qw = sin(0.5 + math.pi / 4), cos(0.5 + math.pi / 4)
    for _ = 1, 60 do
        local before = gap()
        figure:step(1 / 60)
        assert(abs(gap() - before) < 0.02, "The hands jumped as the load turned")
    end
    fits(0.40, "The hands ignore a turned load")
    figure.player.state.carry, figure.motion.carry = nil, 1
    figure:run(0.5)
    fits(0.40, "The hands let go of the load too early")
end

-- A factor from outside drives the same pose, and the built-in transition takes over from there. The twins breathe
-- in time with the figure.
local function lifts(body)
    local rest, load, figure = Figure.new(body), Figure.new(body, {carry = 7}), Figure.new(body, {carry = 7})
    for _, other in ipairs({rest, load, figure}) do other:run(0.5) end
    local function compare(factor)
        figure.motion.carry = factor
        local way, now = pace(figure, 1), spots(figure, arms)
        return apart(now, spots(rest:run(1), arms)), apart(now, spots(load:run(1), arms)), way
    end
    assert(compare(0) < 0.001, "A factor of zero moved the arms")
    assert(select(2, compare(1)) < 0.001, "A factor of one is not the full pose")
    local down, up = compare(0.5)
    assert(down > 0.1 and up > 0.1)
    local _, held, way = compare(nil)
    assert(held < 0.001 and way < 0.08, "The arms jumped as the factor ended")
end

-- A late joiner sees a running gesture and a load at once, without a transition.
local function joins(body)
    local late = Figure.new(body, {wave = 1.2, emote = 10}):run(1 / 60)
    assert(select(2, late:near("hand_l")) > select(2, late:near("eye_l")))
    late = Figure.new(body, {carry = 7}):run(1 / 60)
    assert(select(3, late:near("hand_l")) > 0.25)
    assert(not late.motion.gait.restless and late.motion.offset > -0.02)
end

local function joints()
    local names = {"pelvis", "spine_01", "spine_02", "spine_03", "neck_01", "head", "eye_l", "eye_r", "hair", "ends"}
    for _, side in ipairs({"l", "r"}) do
        for _, joint in ipairs({"clavicle", "upperarm", "lowerarm", "hand", "thigh", "calf", "foot", "ball"}) do
            names[#names + 1] = joint .. "_" .. side
        end
        for _, finger in ipairs({"thumb", "index", "middle", "ring", "pinky"}) do
            for i = 1, 3 do names[#names + 1] = ("%s_0%d_%s"):format(finger, i, side) end
        end
    end
    return names
end

-- Every joint is written in each frame, so nothing remains of a ragdoll, a bed or the seat of a car.
local function rewrites(body)
    local figure, twin = Figure.new(body), Figure.new(body)
    local names = joints()
    local changes = {[20] = {emote = 5, wave = 2}, [90] = {device = 1}, [150] = {device = 2}, [200] = {device = false},
                     [260] = {carry = 7}, [320] = {carry = false, sitting = true}, [400] = {sitting = false}}
    for frame = 1, 460 do
        for i, name in ipairs(names) do figure.pose:rotate(name, sin(frame + i), sin(3 * i), sin(2 * i + frame)) end
        for _, other in ipairs({figure, twin}) do
            for key, value in pairs(changes[frame] or {}) do other.player.state[key] = value or nil end
            other.player.speed = frame > 430 and 5.8 or frame < 60 and 3.25 or 0
            other:step(1 / 60)
        end
        for _, name in ipairs(names) do
            local a, b = {figure.pose:orientation(name)}, {twin.pose:orientation(name)}
            for k = 1, 4 do assert(a[k] == b[k], "Left over rotation of " .. name) end
        end
    end
end

for body = 1, 2 do
    switches(body)
    devices(body)
    carries(body)
    spans(body)
    lifts(body)
    joins(body)
    rewrites(body)
end
