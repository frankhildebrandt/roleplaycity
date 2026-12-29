local Catalog = require("games.linden.influence.catalog")
local Figure = require("tests.animation_figure")
local Influence = require("games.linden.influence")
local last = require("games.linden.character.animation.soles")
local flat = {height = function() return 0 end}
local joints = {"head", "hand_l", "hand_r", "foot_l", "foot_r", "pelvis", "spine_03", "calf_l", "calf_r"}
local rate = 120

local function run(figure, seconds, visit)
    for _ = 1, seconds * rate do
        Influence.advance(figure.player, figure.time + 1 / rate)
        figure:step(1 / rate)
        if visit then visit() end
    end
    return figure
end

local function start(body, index, state, sole)
    state = state or {}
    state.influence = index
    return Figure.new(body, state, flat, nil, sole)
end

local function apart(a, b)
    local worst = 0
    for _, joint in ipairs(joints) do
        local ax, ay, az = a:at(joint)
        local bx, by, bz = b:at(joint)
        worst = math.max(worst, math.sqrt((ax - bx)^2 + (ay - by)^2 + (az - bz)^2))
    end
    return worst
end

-- Feet carry the staggering body without sliding or sinking, on flat soles and on heels, from standing to jogging.
local function contacts(body, index, sole)
    for _, speed in ipairs({0, 0.6, 1.55, 3.25, 4.2}) do
        local figure = start(body, index, {}, sole)
        figure.player.speed = speed
        run(figure, 1.5)
        for foot = 1, 2 do figure:contact(foot) end
        run(figure, 6, function()
            for foot = 1, 2 do
                local low, slip, planted = figure:contact(foot)
                assert(low > -0.004, "Foot through the ground")
                assert(not planted or low < 0.010 and slip < 0.004, "Foot slid or floated during contact")
            end
            local stagger = figure.motion.stagger
            assert(stagger.x^2 + stagger.z^2 < 0.1^2, "The body left its place on the server")
        end)
    end
end

-- Walk straight ahead and return how far the head swings to both sides of the path.
local function width(index)
    local figure, low, high = start(1, index), 9, -9
    figure.player.speed = 1.5
    run(run(figure, 2), 15, function()
        local x = figure:at("head")
        low, high = math.min(low, x), math.max(high, x)
    end)
    return high - low
end

-- Fade in and out on the move without a jerk and end with exactly the gait of a figure that stayed sober. Only the phase
-- of the steps differs, because strides of another length led there.
local function course(index)
    local sober, figure = start(1), start(1)
    sober.player.speed, figure.player.speed = 1.5, 1.5
    run(sober, 1)
    run(figure, 1)
    local x, y, z = figure:at("head")
    local function calm()
        local a, b, c = figure:at("head")
        assert(math.sqrt((a - x)^2 + (b - y)^2 + (c - z)^2) < 0.028, "The head jerked")
        x, y, z = a, b, c
    end
    figure.player.state.influence = index
    run(figure, 14, calm)
    assert(apart(figure, run(sober, 14)) > 0.02, "The effect does not show")
    figure.player.state.influence = nil
    run(figure, Influence.fall + 8, calm)
    run(sober, Influence.fall + 8)
    assert(figure.player.influence == false and figure.motion.stagger.weight == 0)
    for name, value in pairs(sober.motion.now) do
        assert(math.abs(figure.motion.now[name] - value) < 1e-6, "The gait kept a trace of the effect: " .. name)
    end
    for _, name in ipairs({"lie", "lean", "twist", "chin", "nod"}) do
        assert(math.abs(figure.motion.idle[name] - sober.motion.idle[name]) < 1e-6, "The posture kept a trace: " .. name)
    end
end

-- Exact poses stay exact: the seated, carrying, telephoning or gesturing figure looks the same as a sober one.
local function respected(index)
    for name, state in pairs({seat = {sitting = true}, load = {carry = 1}, phone = {device = 1}, bed = {bed = 1},
                              car = {car = 1, sitting = true}, emote = {wave = 2, emote = 4}}) do
        local copy = {}
        for key, value in pairs(state) do copy[key] = value end
        local figure, sober = start(2, index, state), start(2, nil, copy)
        run(figure, 1)
        run(sober, 1)
        assert(apart(figure, sober) < 1e-9, "The effect changed the pose of " .. name)
    end
end

for index in ipairs(Catalog) do
    for body = 1, 2 do
        contacts(body, index)
        contacts(body, index, last(body, 12))
    end
    course(index)
    respected(index)
end
local plain, tipsy, drunk = width(), width(1), width(2)
print(("Head swings %.1f cm sober, %.1f cm after beer, %.1f cm after spirit"):format(100 * plain, 100 * tipsy, 100 * drunk))
assert(tipsy > 1.3 * plain and drunk > 2 * plain and drunk > tipsy)
