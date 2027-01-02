local Figure = require("tests.animation_figure")
local Body = require("tests.dance_body")
local Acts = require("games.linden.activities")
local Dance = require("games.linden.gestures.dance")
local Emotes = require("games.linden.character.animation.emotes")
local Shape = require("games.linden.character.figure")
local Look = require("games.linden.character.look")
local Styles = require("games.linden.character.animation.dances")
local Travel = require("games.linden.dancing.travel")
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

-- Every style has at least three dances. Together with the links their gesture IDs follow one another without a gap.
local function catalogue()
    local names, seen, count = {}, {}, 0
    for _, style in ipairs(Styles) do
        assert(#style >= 3 and #style <= 9 and style.tempo >= 60 and style.tempo <= 180)
        for _, dance in ipairs(style) do
            assert(not names[dance.label] and not seen[dance.id] and Emotes[dance.id] == dance)
            assert(abs(dance.period * style.tempo / 60 - dance.beats) < 1e-9 and dance.period <= 8)
            names[dance.label], seen[dance.id], count = true, true, count + 1
        end
    end
    for _, link in ipairs(Styles.links) do
        assert(not names[link.label] and not seen[link.id] and Emotes[link.id] == link and link.once)
        names[link.label], seen[link.id], count = true, true, count + 1
    end
    for id = Dance.first, Dance.first + count - 1 do assert(seen[id]) end
    assert(#Emotes == Dance.first + count - 1)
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

-- Both feet leave the ground only in these dances.
local jumps = {Pogo = true, Shuffle = true}

-- Watch two full loops. Only jumps leave the ground, and a figure on one leg carries its hips above that foot.
local function perform(body, size, cut, dance, tempo)
    local f, before, last = start(dancer(body, size, cut), dance.id), {}, nil
    f.player.state.tempo = tempo
    local label, lean, single = ("%s, body %d, size %d"):format(dance.label, body, size), 0, 0
    for frame = 1, math.ceil(2 * dance.period / dt) do
        f:step(dt)
        local grounded = steps(f, label, before)
        assert(grounded > 0 or jumps[dance.label], label .. ": floats")
        if grounded == 1 and frame * dt > 1 then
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

-- Every link between two dances of the right form, as the server plays them. Nothing may slide, jump or pass through
-- the body on the way in or out.
local function connect(body, size, cut, link, first, second, tempo)
    local f, before, last = dancer(body, size, cut), {}, nil
    local label = ("%s, %s, %s at %d, body %d, size %d"):format(first.label, link.label, second.label, tempo, body, size)
    local state = f.player.state
    for k, part in ipairs({{first, first.cue}, {link, link.beats}, {second, 4}}) do
        local move, length = part[1], part[2] * 60 / tempo
        state.emote, state.tempo = move.id, tempo ~= move.tempo and tempo or nil
        for frame = 1, math.floor(length / dt + 0.5) do
            -- Hold the very end of a link, as the next state needs a moment to arrive.
            local beat = frame * dt * tempo / 60
            state.wave = 2 - 2 * (move.once and math.min(0.998, beat / move.beats) or beat / move.beats % 1)
            f:apply(dt)
            steps(f, label, before)
            if k > 1 or frame * dt > 0.6 then
                Body.clear(f, label)
                last = Body.smooth(f, last, dt, label)
            end
        end
    end
end

-- Cross the floor in every direction while the figure keeps looking ahead, then dance on the spot again. Backwards a
-- short leg may give way by a few millimetres at the end of its stride.
local function cross(body, dance, angle)
    local f, before, last = start(dancer(body, 5), dance.id):run(1.5), {}, nil
    local player, pace = f.player, Travel.pace(dance.tempo)
    local label, walked = ("%s on the way, %d degrees"):format(dance.label, math.deg(angle)), 0
    for frame = 1, 330 do
        player.speed = frame <= 240 and min(pace, 9 * frame * dt) or 0
        local way = player.speed * dt
        player.x, player.z = player.x - math.sin(angle) * way, player.z - math.cos(angle) * way
        player.distance, player.state.wave = player.distance + way, 2 - (2 - player.state.wave + 2 * dt / dance.period) % 2
        f:apply(dt)
        for i, side in ipairs({"l", "r"}) do
            local low, slip, down = f:contact(i)
            assert(low > -0.001 and slip < 0.007, label .. ": foot slides")
            if down and before[side] == false and frame <= 240 then walked = walked + 1 end
            before[side] = down
        end
        last = Body.smooth(f, last, dt, label)
    end
    assert(walked >= 4 and f.motion.gait.dancing and f.motion.act.weight > 0.99, label .. ": no steps")
end

-- The server starts every dance on the beat of the world.
local function serve()
    local player = {state = {look = Look.encode(Look.neutral()), mode = 1}}
    for _, dance in ipairs(ground) do
        local id, clock = dance.id, 12.3 + dance.id
        assert(Acts.play(player, "emote:" .. id, clock) and Dance.current(player.state) == id)
        assert(abs(player.state.wave - 2 + 2 * (clock / Emotes[id].period % 1)) < 1e-6, "Started off the beat")
        assert(not Acts.play(player, "emote:" .. id, clock))
        assert(Acts.play(player, "dance:stop") and not Dance.current(player.state))
    end
end

-- Each link with every dance in front of it, at its usual tempo and both ends of the range.
local function links()
    local turn = 0
    for _, link in ipairs(Styles.links) do
        for _, first in ipairs(ground) do
            local after = {}
            for _, second in ipairs(ground) do
                local fits = link.from == "any" and first == second or first.form == link.from and second.form == link.to
                if fits then after[#after + 1] = second end
            end
            for shift = 0, after[1] and 2 or -1 do
                turn = turn + 1
                local second, kind = after[turn % #after + 1], turn % 4
                local low, high = max(first.range[1], second.range[1]), min(first.range[2], second.range[2])
                local tempo = shift == 0 and low or shift == 1 and high or first.tempo
                if low <= tempo and tempo <= high then
                    connect(kind % 2 + 1, kind == 2 and 9 or kind == 3 and 1 or 5, kind == 2 and 19 or kind == 3 and 29 or nil,
                        link, first, second, tempo)
                end
            end
        end
    end
end

catalogue()
serve()
links()
for body = 1, 2 do
    change(body)
    for _, dance in ipairs(ground) do
        perform(body, 5, nil, dance)
        perform(body, 9, 19, dance)
        perform(body, 1, 29, dance)
        for _, tempo in ipairs(dance.range) do perform(body, 5, nil, dance, tempo) end
        together(body, dance)
        edge(body, dance, -0.01, 0)
        edge(body, dance, 0.05, math.rad(270))
        leave(body, dance)
        cross(body, dance, (dance.id + body) % 8 * math.pi / 4)
    end
end
change(2, 19)
