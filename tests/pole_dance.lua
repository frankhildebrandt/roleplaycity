local Body = require("tests.pole_body")
local Clear = require("tests.dance_body")
local Acts = require("games.linden.activities")
local Dance = require("games.linden.gestures.dance")
local Dances = require("games.linden.gestures.dances")
local Emotes = require("games.linden.character.animation.emotes")
local Poles = require("games.linden.poles")
local Path = require("games.linden.character.animation.pole.path")
local Ruby = require("games.linden.klint.clubs.ruby.plan")
local abs, min, sqrt = math.abs, math.min, math.sqrt
local dt, sides = 1 / 60, {"l", "r"}
local group

for i, style in ipairs(Dances.groups) do group = style.pole and i or group end
local routines = {}
for i, item in ipairs(Dances.groups[group]) do routines[i] = Emotes[item.id] end

local function guest(pole, x, z)
    return {id = x, x = pole.x + x, z = pole.z + z, speed = 0, state = {wave = 0}}
end

-- Both poles stand on the stage. Each one holds a single dancer, who keeps it until the dance ends.
local function occupancy()
    assert(#Poles == 2 and #routines == 9)
    for _, pole in ipairs(Ruby.poles) do assert(Ruby.ground(pole[1], pole[2]) == Ruby.stage.y) end
    local first, second, far = guest(Poles[1], 0.5, 0.3), guest(Poles[1], -0.6, 0.2), guest(Poles[2], 0.5, 0)
    local away = guest(Poles[1], 1.4, 0)
    local players = {first, second, far, away}
    local function start(player, id) return Acts.play(player, "emote:" .. id, 31.2, players) end
    assert(Dances.refuse(away, group, players):find("7 East Cut Avenue", 1, true) and not start(away, 38))
    assert(not Dances.refuse(away, 1, players) and start(away, 13))
    assert(not Dances.refuse(first, group, players) and start(first, 38))
    assert(Dances.refuse(second, group, players):find("schon jemand", 1, true))
    assert(not start(second, 39) and start(second, 14) and start(far, 38))
    assert(start(first, 40) and not Dances.refuse(first, group, players))
    assert(Acts.play(first, "dance:stop") and start(second, 39) and not start(first, 38))
    second.x = second.x + 0.1
    Acts.tick(second, dt, nil, 31.3)
    assert(not Dance.current(second.state) and start(first, 38))
    first.state.floor = 1
    assert(not Poles.near(first) and not Emotes[38].available(first))
end

-- The loop begins with the nearest beat of the world and then follows its clock.
local function beat()
    for _, dance in ipairs(routines) do
        local player, clock = guest(Poles[1], 0.5, 0), 100.37
        assert(Acts.play(player, "emote:" .. dance.id, clock, {player}))
        local function phase() return (2 - player.state.wave) / 2 * dance.beats end
        local start = (phase() + 1) % dance.beats - 1
        assert(abs(start) <= 0.5 and abs((phase() - clock * dance.rate + 0.5) % 1 - 0.5) < 1e-6)
        for i = 1, 200 do Acts.tick(player, dt, nil, clock + i * dt) end
        assert(abs((phase() - (clock + 200 * dt) * dance.rate + 0.5) % 1 - 0.5) < 1e-6)
    end
end

local function start(f, dance)
    f.player.state.emote, f.player.state.wave = dance.id, 2
    return f
end

-- A footprint stays where it is, and no shoe sinks into the stage.
local function feet(f, label, want, before)
    for i, side in ipairs(sides) do
        local base, sole = 1 + 7 * i, f:sole(side)
        local low, slip, flat = 9, 9, want[base + 6] == 0 and want[base + 3] < 1e-6
        local last = before[i]
        for k, p in ipairs(sole) do
            low = min(low, p[2])
            if last then slip = min(slip, sqrt((p[1] - last[k][1])^2 + (p[3] - last[k][3])^2)) end
        end
        assert(low > -0.001, label .. ": foot below the stage")
        if flat then assert(low < 0.006, label .. ": foot off the ground") end
        if flat and last and last.flat then assert(slip < 0.001, label .. ": foot slides") end
        sole.flat, before[i] = flat, sole
    end
end

-- A closed hand lies on the pole, and trunk, head and legs keep their distance from it.
local function grip(f, label, want)
    local gaps = {trunk = Body.clearance(f, "pelvis", "neck_01"), head = Body.away(f, "eye_l")}
    for i, side in ipairs(sides) do
        if want[4 + 2 * i] > 0.999 and want[22 + i] == 0 then
            assert(abs(Body.away(f, "middle_01_" .. side) - 0.05) < 0.02, label .. ": hand off the pole")
        end
        gaps["thigh " .. side] = Body.clearance(f, "thigh_" .. side, "calf_" .. side) + 0.11
        gaps["calf " .. side] = Body.clearance(f, "calf_" .. side, "foot_" .. side) + 0.14
    end
    for part, gap in pairs(gaps) do assert(gap > 0.17 * f.motion.scale, label .. ": pole in the " .. part) end
end

local function perform(body, size, cut, dance)
    local f = start(Body.dancer(body, size, cut), dance)
    local label, want, before, last = ("%s, body %d, size %d"):format(dance.label, body, size), {}, {}, nil
    for frame = 1, math.ceil(2 * dance.period / dt) do
        f:step(dt)
        if frame * dt > 1.35 then
            local beat = f.motion.act.time * dance.rate % dance.beats
            local at = ("%s (beat %.2f)"):format(label, beat)
            Path.sample(dance.pole, beat, want)
            feet(f, at, want, before)
            grip(f, at, want)
            Clear.clear(f, at)
        end
        last = Clear.smooth(f, last, dt, label)
    end
end

-- Joints on the way to the pole, between two dances and back to the place beside it never jump.
local function transitions(body, yaw)
    local f, last = Body.dancer(body, 5, nil, yaw), {}
    local home = {f:at("foot_l")}
    local function run(seconds, label)
        for _ = 1, seconds / dt do
            f:step(dt)
            for _, joint in ipairs({"pelvis", "foot_l", "foot_r", "hand_l", "hand_r"}) do
                local now, old = {f:at(joint)}, last[joint]
                if old then
                    local way = sqrt((now[1] - old[1])^2 + (now[2] - old[2])^2 + (now[3] - old[3])^2)
                    assert(way < 7.5 * dt, ("%s: %s jumps at %.1f m/s"):format(label, joint, way / dt))
                end
                last[joint] = now
            end
            assert(Body.clearance(f, "pelvis", "neck_01") > 0.16, label .. ": through the pole")
        end
    end
    for i, age in ipairs({0.7, 3.4, 5.1, 2.3, 4.4, 6}) do
        local dance = routines[i % #routines + 1]
        run(age, start(f, dance) and "Change to " .. dance.label)
    end
    f.player.state.wave = 0
    run(1.5, "Stop")
    local x, y, z = f:at("foot_l")
    assert(f.motion.pole.share == 0 and sqrt((x - home[1])^2 + (y - home[2])^2 + (z - home[3])^2) < 0.01)
end

-- Somebody who comes into view later sees the same pose.
local function join(body, dance)
    local first, second = start(Body.dancer(body, 5), dance), Body.dancer(body, 5)
    first:run(3.3)
    second.player.state.emote, second.player.state.wave = dance.id, first.player.state.wave
    second:apply(1)
    first:run(0.5)
    second:run(0.5)
    for _, joint in ipairs({"foot_l", "foot_r", "pelvis", "hand_l", "hand_r"}) do
        local ax, ay, az = first:at(joint)
        local bx, by, bz = second:at(joint)
        local d = sqrt((ax - bx)^2 + (ay - by)^2 + (az - bz)^2)
        assert(d < 0.03, ("%s: out of step at %s (%.4f m, t=%.3f vs %.3f)"):format(dance.label, joint, d, first.motion.act.time, second.motion.act.time))
    end
end

occupancy()
beat()
for body = 1, 2 do
    for _, dance in ipairs(routines) do
        perform(body, 5, nil, dance)
        perform(body, 9, 19, dance)
        perform(body, 1, 29, dance)
        join(body, dance)
    end
    for yaw = 0, 5 do transitions(body, yaw) end
end
