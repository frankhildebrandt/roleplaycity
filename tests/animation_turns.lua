local Actors = require("engine.client.actors")
local Figure = require("tests.animation_figure")
local Steering = require("games.linden.steering")
local abs, sin, cos = math.abs, math.sin, math.cos

-- Read the posed joints, not the positions requested from the two-bone solver.
local function inspect(figure, rate)
    local lx, ly, lz = figure:near("foot_l")
    local rx, ry, rz = figure:near("foot_r")
    assert(lx < rx and (lx - rx)^2 + (ly - ry)^2 + (lz - rz)^2 > 0.07^2, "Feet crossed in a turn")
    assert(figure:near("calf_l") + 0.08 < figure:near("calf_r"), "Knees crossed in a turn")
    assert(abs(figure.motion.root.shift.turn) * rate < 6.1, "Heading snapped")
    assert(figure.motion.offset > -0.17, "The hips collapsed")
    for foot = 1, 2 do
        local low, slip, planted = figure:contact(foot)
        assert(low > -0.002 and (not planted or low < 0.035), "Lost contact in a turn")
        assert(low >= 0.01 or slip < 0.006, "The planted foot slid in a turn")
    end
end

local function snapshot(p)
    return {{id = 1, name = "Test", x = p.x, z = p.z, yaw = p.yaw, speed = p.speed, state = p.state}}
end

-- Alternate 20 and 30 Hz snapshots and enter each turn on a different foot.
local function course(body, style, trial)
    local fps = ({30, 60, 144})[(trial + style - 1) % 3 + 1]
    local interval = 2 + trial % 2
    local figure, actors = Figure.new(body, {walk = style}), Actors.new()
    local p, frame, tick = figure.player, 0, 0
    local sent = snapshot(p)
    local function leg(seconds, mode, angle)
        local yaw = math.rad(angle)
        local input = {x = -sin(yaw), z = -cos(yaw), run = mode > 2, control = mode == 2 or mode == 4}
        for _ = 1, math.floor(seconds * 60 + 0.5) do
            tick = tick + 1
            if mode == 0 then
                p.speed, p.turnRate = 0, nil
            else
                local x, z, speed = Steering.step(p, input, nil, 1 / 60)
                p.x, p.z, p.speed = p.x + x, p.z + z, speed
            end
            if tick % interval == 0 then sent = snapshot(p) end
            while (frame + 1) * 60 <= tick * fps do
                frame = frame + 1
                actors:update(sent, 1 / fps, tick - tick % interval)
                figure.player = actors.visible[1]
                figure:apply(1 / fps)
                inspect(figure, fps)
            end
        end
    end
    leg(1.8, 0, 0)
    leg(1.01 + 0.233 * trial, 1, 0)
    leg(1.7, 1, (-1)^trial * (178 + trial * 0.9))
    leg(1.6, 1, 90)
    leg(1.2, 0, 0)
    leg(1.6, 1, -90)
    for _, mode in ipairs({2, 3, 4, 3, 2, 1}) do leg(1, mode, -90) end
    leg(1.2, 0, 0)
    local sprint = trial * 40 - 74
    leg(1 + trial * 0.083, 4, sprint)
    leg(1.5 + trial * 0.05, 4, sprint - 179)
    leg(1, 4, sprint - 89)
    leg(1.4, 0, 0)
end

for trial = 0, 3 do
    for body = 1, 2 do
        for style = 1, 6 do course(body, style, trial) end
    end
end
