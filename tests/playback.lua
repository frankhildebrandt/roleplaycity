local Actors = require("engine.client.actors")
local abs, max, min, sin, cos, pi = math.abs, math.max, math.min, math.sin, math.cos, math.pi

-- Send a simulated walk to a client. "route" gives position, heading, speed and state for a time in seconds, "late"
-- the delay of a snapshot in seconds or false if it is lost. Calls "watch" for each frame.
local function play(route, seconds, fps, late, watch, snap, interval)
    interval = interval or 3
    local period = interval / 60
    local actors, queue, latest, last = Actors.new(snap), {}, nil, -1
    for frame = 0, seconds * fps do
        local now = frame / fps
        while (last + 1) * period <= now do
            last = last + 1
            local delay = late(last)
            if delay then queue[#queue + 1] = {due = last * period + delay, tick = last * interval, state = route(last * period)} end
        end
        for i = #queue, 1, -1 do
            if queue[i].due <= now then
                local arrived = table.remove(queue, i)
                if not latest or arrived.tick > latest.tick then latest = arrived end
            end
        end
        if latest then
            local s = latest.state
            local state = {id = 1, name = "Jo", x = s.x or 0, z = s.z or 0, yaw = s.yaw or 0, speed = s.speed or 0, state = s.state or {}}
            latest.states = latest.states or {state}
            actors:update(latest.states, 1 / fps, latest.tick)
            watch(actors.visible[1], now, latest.states[1])
        end
    end
end

local function punctual() return 0 end
local function jitter() return 0.012 * math.random() end

-- Compare the current cadence with legacy 20 Hz snapshots at different display rates.
for _, interval in ipairs({3, 2}) do
    math.randomseed(7)
    for _, fps in ipairs({30, 60, 75, 90, 100, 120, 144, 165, 240}) do
        for _, case in ipairs({{punctual, 0.04}, {jitter, 0.08}}) do
            local before, low, high
            play(function(t) return {z = -3.25 * t, speed = 3.25} end, 6, fps, case[1], function(actor, now)
                if now > 1 then
                    local speed = (before - actor.z) * fps
                    low, high = min(low or speed, speed), max(high or speed, speed)
                    assert(actor.z >= -3.25 * now and actor.z < -3.25 * (now - 0.12), "The figure lags behind")
                end
                before = actor.z
            end, nil, interval)
            assert(low > 3.25 * (1 - case[2]) and high < 3.25 * (1 + case[2]), ("Judder at %d fps: %.2f to %.2f"):format(fps, low, high))
        end
    end
end

-- One lost snapshot hardly shows. During a long silence the figure waits at the last confirmed place.
local wall = -7.0
play(function(t) return {z = max(wall, -5.8 * t), speed = -5.8 * t > wall and 5.8 or 0} end, 4, 60,
     function(n) return n ~= 10 and (n < 15 or n > 35) and 0 end, function(actor, now, state)
    assert(actor.z >= state.z - 1e-9 and actor.z >= wall, "Moved past the last confirmed place")
    if now > 1.2 and now < 1.7 then assert(actor.speed < 0.05, "Running on without news from the server") end
    if now > 2 then assert(actor.z == wall and actor.distance < 5, "The gap was walked in a straight line") end
end)

-- A stop does not overshoot, and turning around never leaves the way that was walked.
play(function(t)
    local out = min(t, 1) * 7.6 - max(0, min(t, 2) - 1) * 7.6
    return {z = -out, yaw = t > 1 and pi or 0, speed = t < 2 and 7.6 or 0}
end, 3, 60, jitter, function(actor, now)
    assert(actor.z <= 1e-9 and actor.z >= -7.6 - 1e-9, "Overshot the turn or the stop")
    if now > 2.3 then assert(abs(actor.z) < 1e-6 and actor.speed < 0.1, "Did not stop at the confirmed place") end
end)

-- Journeys and seats show state and place together at once and add no steps.
local function seated(a, b) return a.sitting ~= b.sitting end
play(function(t) return {x = t < 1 and 0 or 40, state = {}} end, 2, 60, punctual, function(actor, _, state)
    assert(actor.x == state.x and actor.distance == 0, "Slid through the world during a journey")
end)
play(function(t) return {x = t < 1 and 0 or 0.6, state = {sitting = t >= 1}} end, 2, 60, punctual, function(actor)
    assert(actor.x == (actor.state.sitting and 0.6 or 0), "The seat and its place came apart")
end, seated)

-- A jump follows the confirmed height without steps.
local last, step = 0, 0
play(function(t)
    local s = max(0, t - 1)
    return {state = {lift = max(0, 3.8 * s - 4.9 * s^2)}}
end, 2.5, 60, punctual, function(actor)
    step, last = max(step, abs(actor.lift - last)), actor.lift
end)
assert(step < 3.8 / 60 * 1.15 and last == 0, "The jump stutters")

-- Turn evenly across the seam between both ends of the circle.
play(function(t) return {yaw = (2 * t + pi) % (2 * pi) - pi} end, 4, 60, punctual, function(actor, now)
    if now > 0.5 then
        local lag = (2 * now - actor.yaw + pi) % (2 * pi) - pi
        assert(lag > 0.1 and lag < 0.32, "The turn stutters")
    end
end)
