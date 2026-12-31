local Figure = require("tests.animation_figure")
local last = require("games.linden.character.animation.soles")
local max, min, sin, cos = math.max, math.min, math.sin, math.cos
local rate, speed, stiletto = 120, 1.55, 29

-- Bend of the left knee in degrees, a few of which already belong to a straight leg of the rig.
local function knee(figure)
    local a, b, c = figure:distance("thigh_l", "calf_l"), figure:distance("calf_l", "foot_l"), figure:distance("thigh_l", "foot_l")
    return math.deg(math.pi - math.acos((a*a + b*b - c*c) / (2 * a * b)))
end

-- Keep the heading and move along another course, as somebody does who aims.
local function move(figure, course)
    local p, step = figure.player, speed / rate
    p.x, p.z, p.distance = p.x - sin(course) * step, p.z - cos(course) * step, p.distance + step
    figure:apply(1 / rate)
end

-- Walk two strides on firm ground. Every planted sole stays in place and none sinks in.
local function observe(body, cut, course)
    local figure = Figure.new(body, nil, nil, 5, cut and last(body, cut))
    figure.player.speed = speed
    figure:apply(1)
    for _ = 1, 3 * rate do move(figure, course) end
    local gait = figure.motion.gait
    local foot, seen = gait.feet[1], {length = gait.length, turn = 0, steps = 0}
    for _ = 1, 2 * rate do
        local before = foot.planted
        move(figure, course)
        for i = 1, 2 do
            local low, slip, planted = figure:contact(i)
            assert(low > -0.002, "Foot through the ground")
            assert(not planted or low < 0.006 and slip < 0.003, "Foot slid or floated")
        end
        if foot.planted and not before then
            seen.strike, seen.pitch, seen.steps = knee(figure), foot.pitch, seen.steps + 1
            seen.wide = -foot.at.x
        end
        seen.leave = min(seen.leave or 0, foot.pitch)
        seen.turn = max(seen.turn, figure.motion.torso.yaw)
    end
    return seen
end

-- In flat shoes the heel lands ahead of an almost straight leg.
local function flat(body)
    local straight = Figure.new(body)
    straight:apply(1)
    local rest = knee(straight)
    for _, cut in ipairs({false, 1, 2}) do
        local seen = observe(body, cut, 0)
        assert(seen.strike < rest + 11 and seen.pitch > 0.25, ("Lands on a bent knee: %.1f"):format(seen.strike))
    end
end

-- Every further bit of heel changes the walk a little more in the same direction.
local function heels(body)
    local cuts = {25, 27, 28, stiletto}
    local lower = observe(body, cuts[1], 0)
    for i = 2, #cuts do
        assert(last(body, cuts[i]).pitch > last(body, cuts[i-1]).pitch)
        local higher = observe(body, cuts[i], 0)
        assert(higher.length < lower.length and higher.steps >= lower.steps, "Steps did not get shorter and quicker")
        assert(higher.pitch < lower.pitch and higher.leave > lower.leave, "The sole did not land and roll flatter")
        assert(higher.turn > lower.turn and higher.wide < lower.wide, "Hips and track did not follow the heel")
        lower = higher
    end
    local bare = observe(body, false, 0)
    print(("rig %d, knee at the strike: barefoot %.1f, stilettos %.1f degrees"):format(body, bare.strike, lower.strike))
    assert(lower.strike > bare.strike + 4 and lower.strike < bare.strike + 16, "Knee ignores the heel")
    assert(lower.length < 0.92 * bare.length and lower.pitch < 0.5 * bare.pitch)
end

-- A platform lifts the whole foot without tilting it and hardly changes the walk.
local function platform(body)
    local bare, seen = observe(body, false, 0), observe(body, 38, 0)
    assert(last(body, 38).rise > 0.04 and seen.length > 0.98 * bare.length and seen.pitch > 0.9 * bare.pitch)
end

-- The toes reach the ground first on the way back, a side step lands flat. Both take shorter steps.
local function courses(body)
    for _, cut in ipairs({2, stiletto}) do
        local ahead, back = observe(body, cut, 0), observe(body, cut, math.pi)
        assert(back.pitch < -0.02 and back.length < 0.9 * ahead.length, "Walked backwards over the heel")
        for _, course in ipairs({math.pi / 2, -math.pi / 2}) do
            local side = observe(body, cut, course)
            assert(math.abs(side.pitch) < 0.03 and side.length < 0.7 * ahead.length, "Side step too long")
        end
    end
end

for body = 1, 2 do
    flat(body)
    heels(body)
    platform(body)
    courses(body)
end
