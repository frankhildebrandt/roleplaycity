local Actors = require("engine.client.actors")
local Figure = require("tests.animation_figure")
local sin, cos, min, max, abs, pi = math.sin, math.cos, math.min, math.max, math.abs, math.pi

-- Drive a figure at the network cadence, smoothed to the frame rate. Turning is limited to
-- the speed of a mouse. Returns the worst slip on the ground, penetration, early lift-off and drop of the hips.
local function drive(body, style, rate, legs, interval)
    local period = interval / 60
    local figure = Figure.new(body, {walk = style})
    local actors, dt = Actors.new(), 1 / rate
    local x, z, yaw, due, tick = 0, 0, 0, 0, 0
    local worst = {slip = 0, depth = 0, float = 0, drop = 0}
    local state = figure.player.state
    local snapshot = {{id = 1, name = "Jo", x = 0, z = 0, yaw = 0, speed = 0, state = state}}
    for _, leg in ipairs(legs) do
        local seconds, speed, heading = unpack(leg)
        for _ = 1, seconds * rate do
            local turn = (heading - yaw + pi) % (2 * pi) - pi
            yaw = yaw + max(-9 * dt, min(9 * dt, turn))
            x, z, due = x - sin(yaw) * speed * dt, z - cos(yaw) * speed * dt, due + dt
            if due >= period then
                due, tick = due - period, tick + interval
                snapshot = {{id = 1, name = "Jo", x = x, z = z, yaw = yaw, speed = speed, state = state}}
            end
            actors:update(snapshot, dt, tick)
            figure.player = actors.visible[1]
            figure:apply(dt)
            for i = 1, 2 do
                local low, slip, planted = figure:contact(i)
                worst.slip, worst.depth = max(worst.slip, low < 0.01 and slip or 0), max(worst.depth, -low)
                worst.float = max(worst.float, planted and low or 0)
            end
            worst.drop = max(worst.drop, -figure.motion.offset)
        end
    end
    return worst, figure
end

-- After a stop both feet close below the hips and the figure stands upright.
local function rested(figure)
    local lx, _, lz = figure:near("foot_l")
    local rx, _, rz = figure:near("foot_r")
    assert(lx < -0.06 and rx > 0.06 and rx - lx < 0.36 and abs(lz - rz) < 0.16, "Feet did not close after the stop")
    assert(figure.motion.offset > -0.02)
end

local route = {{0.5, 0, 0}, {1.5, 1.55, 0}, {1.2, 0, 0}, {1.2, 0, 1.6}, {1.5, 3.25, 1.6}, {0.8, 3.25, 3.0}, {1.2, 7.6, 3.0},
               {1.0, 1.55, 2.2}, {1.5, 0, 2.2}}
for _, interval in ipairs({3, 2}) do
    for body = 1, 2 do
        for _, case in ipairs({{1, 60}, {2, 30}, {3, 144}, {4, 60}, {5, 30}, {6, 60}}) do
            local worst, figure = drive(body, case[1], case[2], route, interval)
            assert(worst.slip < 0.006 and worst.depth < 0.002 and worst.float < 0.035, "Lost contact on the course")
            assert(worst.drop < 0.18, "The hips collapsed on the course")
            rested(figure)
        end
    end
end

-- The same way at different frame rates ends in the same stride.
local slow, fast = Figure.new(1), Figure.new(1)
slow.player.speed, fast.player.speed = 1.55, 1.55
slow:run(3, 30)
fast:run(3, 144)
assert(abs(slow.motion.gait.phase - fast.motion.gait.phase) < 0.03, "The stride depends on the frame rate")

-- Slopes tilt the soles, steps keep them level. The feet follow both without sliding.
local function terrain(slope)
    return {height = function(_, x, z) return -slope * z + 0.05 * x end}
end

for body = 1, 2 do
    for _, slope in ipairs({-0.3, -0.15, 0.15, 0.3}) do
        for _, speed in ipairs({1.55, 3.25}) do
            local figure = Figure.new(body, nil, terrain(slope))
            figure.player.speed = speed
            figure:run(1)
            for _ = 1, 90 do
                figure:step(1 / 60)
                for i = 1, 2 do
                    local low, slip, planted = figure:contact(i)
                    assert(low > -0.004 and (not planted or low < 0.012 and slip < 0.004), "Foot left the slope")
                end
            end
        end
    end
    local figure = Figure.new(body, nil, terrain(0.62))
    figure.player.speed = 1.55
    figure:run(2)
    for _, foot in ipairs(figure.motion.gait.feet) do assert(foot.at.tilt == 0, "Foot tilted on a stair") end
end

-- In a jump the stride rests, the legs draw up and the arms rise. Bent knees catch the landing.
local function jump(body, speed)
    local figure = Figure.new(body)
    local player, gait = figure.player, figure.motion.gait
    player.speed = speed
    figure:run(1.5)
    local phase, height, rise, low = gait.phase, 0, 3.8, 0
    for _ = 1, 60 do low = min(low, figure:run(1 / 60).motion.offset) end
    phase = gait.phase
    local tuck, raised, sink = 0, 0, 0
    for _ = 1, 90 do
        rise = rise - 9.81 / 60
        height = height + rise / 60
        player.lift = height > 0 and height or nil
        figure:step(1 / 60)
        local _, left = figure:near("foot_l")
        local _, right = figure:near("foot_r")
        if height > 0.04 then
            tuck = max(tuck, min(left, right))
            raised = max(raised, abs((figure:near("hand_l"))), abs((figure:near("hand_r"))))
            assert(gait.phase == phase, "Running on in the air")
        elseif height < 0 then
            sink = max(sink, -figure.motion.offset)
            for i = 1, 2 do assert(figure:contact(i) > -0.004, "Landed below the ground") end
        end
    end
    assert(tuck > 0.18 and raised > 0.3, "Stiff in the air")
    assert(sink > 0.07 and figure.motion.offset > low - 0.02, "The landing was not absorbed")
end

for body = 1, 2 do
    jump(body, 0)
    jump(body, 3.25)
end
