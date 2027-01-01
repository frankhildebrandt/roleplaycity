local Figure = require("tests.animation_figure")
local Body = require("tests.dance_body")
local Acts = require("games.linden.activities")
local Dance = require("games.linden.gestures.dance")
local Emotes = require("games.linden.character.animation.emotes")
local Shape = require("games.linden.character.figure")
local Look = require("games.linden.character.look")
local Styles = require("games.linden.character.animation.dances")
local Last = require("games.linden.character.animation.soles")
local abs, min, max, sqrt = math.abs, math.min, math.max, math.sqrt
local dt = 1 / 60

-- The dances at the pole have a suite of their own.
local ground = {}
for _, style in ipairs(Styles) do
    for _, dance in ipairs(style) do
        if not dance.pole then ground[#ground + 1] = dance end
    end
end

-- Thirteen styles with at least three dances each. IDs 41–49 are reserved for Choreography API transitions and accents.
local function catalogue()
    local names, seen, count = {}, {}, 0
    assert(#Styles == 13)
    for _, style in ipairs(Styles) do
        assert(#style >= 3 and #style <= 9 and style.tempo >= 60 and style.tempo <= 180)
        for _, dance in ipairs(style) do
            assert(not names[dance.label] and not seen[dance.id] and Emotes[dance.id] == dance)
            assert(abs(dance.period * style.tempo / 60 - dance.beats) < 1e-9 and dance.period <= 8)
            names[dance.label], seen[dance.id], count = true, true, count + 1
        end
    end
    local base = 40 - Dance.first + 1
    for id = Dance.first, 40 do assert(seen[id]) end
    for id = 41, 49 do assert(not seen[id]) end
    for id = 50, 50 + count - base - 1 do assert(seen[id]) end
end

local function dancer(body, size, cut, terrain)
    local look = Look.neutral()
    look.body, look.height, look.build = body, size, size
    for _, field in ipairs(Shape.fields) do look[field] = size end
    return Figure.new(body, {}, terrain, size, cut and Last(body, cut), look):run(0.5, 30)
end

local function start(f, id, age)
    f.player.state.emote, f.player.state.wave = id, 2 - 2 * (age or 0) / Emotes[id].period
    return f
end

-- No planted sole slides, floats or sinks, and no foot jumps between two frames.
local function steps(f, label, before)
    local grounded = 0
    for i, side in ipairs({"l", "r"}) do
        local low, slip, down = f:contact(i)
        assert(low > -0.001 and (not down or low < 0.001), label .. ": sole off the ground")
        assert(slip < 0.0001, label .. ": foot slides")
        local x, y, z = f:at("foot_" .. side)
        local last = before[i]
        if last then
            local speed = sqrt((x - last[1])^2 + (y - last[2])^2 + (z - last[3])^2) / dt
            assert(speed < 4, ("%s: foot jumps at %.1f m/s"):format(label, speed))
        end
        before[i], grounded = {x, y, z}, grounded + (down and 1 or 0)
    end
    return grounded
end

-- Watch two full loops. Only jumps leave the ground, and a figure on one leg carries its hips above that foot.
local function perform(body, size, cut, dance)
    local f, before, last = start(dancer(body, size, cut), dance.id), {}, nil
    local label, lean, single = ("%s, body %d, size %d"):format(dance.label, body, size), 0, 0
    for frame = 1, math.ceil(2 * dance.period / dt) do
        f:step(dt)
        if steps(f, label, before) == 1 and frame * dt > 1 then
            local foot = f.motion.gait.feet[1].planted and "ball_l" or "ball_r"
            lean, single = lean + abs((f:near("pelvis")) - f:near(foot)), single + 1
        end
        if frame * dt > 0.6 then
            Body.clear(f, label)
            last = Body.smooth(f, last, dt, label)
        end
    end
    assert(lean / max(1, single) < 0.235, label .. ": hips fall away from the standing foot")
end

-- Whoever comes into view later sees the same pose, and two dancers on one floor move as one.
local function together(body, dance)
    local first, second = start(dancer(body, 5), dance.id), dancer(body, 5)
    first:run(1.1)
    second.player.state.emote, second.player.state.wave = dance.id, first.player.state.wave
    second:apply(1)
    for _ = 1, 20 do
        first:step(dt)
        second:step(dt)
    end
    first:run(dance.period)
    second:run(dance.period)
    for _, joint in ipairs({"foot_l", "foot_r", "pelvis", "hand_l", "hand_r"}) do
        local ax, ay, az = first:near(joint)
        local bx, by, bz = second:near(joint)
        assert(sqrt((ax - bx)^2 + (ay - by)^2 + (az - bz)^2) < 0.03, dance.label .. ": out of step at " .. joint)
    end
end

-- Pass through every dance without standing still in between, then return to the first footprints.
local function change(body, cut)
    local f, before, last = dancer(body, 5, cut), {}, nil
    local home = f:distance("foot_l", "foot_r")
    for _, dance in ipairs(ground) do
        start(f, dance.id, 0.37 * dance.id % dance.period)
        for _ = 1, 70 do
            f:step(dt)
            steps(f, "Change to " .. dance.label, before)
            last = Body.smooth(f, last, dt, "Change to " .. dance.label)
        end
    end
    f.player.state.wave = 0
    for _ = 1, 90 do
        f:step(dt)
        steps(f, "Stop", before)
    end
    assert(not f.motion.gait.dancing and abs(f:distance("foot_l", "foot_r") - home) < 0.0001)
end

-- On a step both footprints stay where they are and one foot always stands.
local function edge(body, dance, x, yaw)
    local platform = {height = function(_, u, v) return u < 0 and v < 0 and 0.15 or 0 end}
    local f = dancer(body, 5, nil, platform)
    f.player.id, f.player.x, f.player.z, f.player.yaw = 2, x, -1, yaw
    f:run(1.5, 30)
    start(f, dance.id, 0.4)
    for i = 1, math.ceil(1.4 * dance.period / dt) do
        if i == math.ceil(dance.period / dt) then f.player.state.wave = 0 end
        f:step(dt)
        local planted = 0
        for side = 1, 2 do
            local low, slip, down = f:contact(side)
            assert(low > -0.001 and slip < 0.0001 and (not down or low < 0.01), dance.label .. ": lost the edge")
            planted = planted + (down and 1 or 0)
        end
        assert(planted > 0, dance.label .. ": jumped at the edge")
    end
end

-- Walking off ends the dance at once and lifts the next foot from where it is.
local function leave(body, dance)
    local f = start(dancer(body, 5), dance.id):run(0.9 + 0.13 * (dance.id % 7))
    f.player.speed, f.player.state.wave = 1.55, 0
    f:step(dt)
    assert(not f.motion.gait.dancing)
    f:run(0.8)
    assert(f.motion.act.fade == 0 and f.motion.act.transfer == 0 and f.motion.act.push == 0)
end

-- The server starts every dance on the beat of the world and replaces it without a pause.
local function serve()
    local player = {state = {look = Look.encode(Look.neutral()), mode = 1}}
    for _, dance in ipairs(ground) do
        local id, clock = dance.id, 12.3 + dance.id
        assert(Acts.play(player, "emote:" .. id, clock) and Dance.current(player.state) == id)
        assert(abs(player.state.wave - 2 + 2 * (clock / Emotes[id].period % 1)) < 1e-6, "Started off the beat")
        assert(not Acts.play(player, "emote:" .. id, clock))
    end
    assert(Acts.play(player, "dance:stop") and not Dance.current(player.state))
end

catalogue()
serve()
for body = 1, 2 do
    change(body)
    for _, dance in ipairs(ground) do
        perform(body, 5, nil, dance)
        perform(body, 9, 19, dance)
        perform(body, 1, 29, dance)
        together(body, dance)
        edge(body, dance, -0.01, 0)
        edge(body, dance, 0.05, math.rad(270))
        leave(body, dance)
    end
end
change(2, 19)
