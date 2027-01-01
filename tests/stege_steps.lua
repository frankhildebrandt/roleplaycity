local Game = require("games.linden")
local Figure = require("tests.animation_figure")
local Actors = require("engine.client.actors")
local Levels = require("games.linden.levels")
local Plan = require("games.linden.walkways.plan")
local world = require("engine.world").new(Game.layout)
local terrain = Levels.view(world, Plan.level)
local sides = {"l", "r"}
local speeds = {1.55, 3.25, 5.8, 7.6}

-- Compare the finished skeleton with the horizontal boards, independently of the continuous walking surface.
local function clearance(x, y, z)
    local rise = terrain:height(x, z)
    local from, to = {x = x, y = rise+0.4, z = z}, {x = x, y = rise-0.4, z = z}
    local hit = world:trace(from, to)
    return hit == 1 and y or y - (from.y - hit*0.8)
end

local function gap(f, side)
    local low = math.huge
    for _, point in ipairs(f:sole(side)) do low = math.min(low, clearance(unpack(point))) end
    return low
end

-- A shoe can clear the edge while its knee twists up behind the runner on a fast descent.
local function checkSwing(f, side, low)
    local _, hipY, hipForward = f:near("thigh_" .. side)
    local _, kneeY, kneeForward = f:near("calf_" .. side)
    assert(kneeForward >= hipForward or kneeY < hipY - 0.04, "Knee rose behind the hip")
    assert(low > -0.016, "Swing hit a riser")
end

local function walker(site, speed, direction, body, size, style)
    local f = Figure.new(body, {floor = Plan.level, walk = style}, terrain, size)
    local start = direction > 0 and -site.length-1.6 or -site.deck+1.6
    f.player.x, f.player.z = Plan.point(site, 0, start)
    f.player.yaw = direction > 0 and site.yaw + math.pi or site.yaw
    f.player.speed = speed
    return f
end

local function traverse(site, speed, direction, body, size)
    local f = walker(site, speed, direction, body, size)
    local samples, total = 0, 0
    for _ = 1, (site.length - site.deck + 3.1)/speed*60 do
        f:step(1/60)
        local v = (f.player.z - site.z)*site.facing
        if v >= -site.length-0.1 and v <= -site.deck+0.1 then
            for i, side in ipairs(sides) do
                local low = gap(f, side)
                if f.motion.gait.feet[i].planted then
                    assert(low > -0.01, "Planted foot passed through a tread")
                    assert(low < 0.14, "Landing beyond the reach of the leg")
                    samples, total = samples + 1, total + math.abs(low)
                else
                    checkSwing(f, side, low)
                end
            end
        end
    end
    assert(samples > 20 and total/samples < 0.012, "Foot missed the stairs")
end

-- At 144 Hz a late change to the next tread would move the shoe by 30 cm in a single frame.
-- Cover both 30 Hz playback and the slower 20 Hz sample stream.
local function smooth(site, speed, direction, style, interval)
    local f = walker(site, speed, direction, site.id, 5, style)
    local p, actors, last = f.player, Actors.new(), {}
    local dt, limit = 1/144, speed > 5.8 and 0.28 or 0.24
    for frame = 0, (site.length - site.deck + 3.1)/speed/dt do
        local tick = math.floor(frame*60/144/interval)*interval
        local z = p.z + direction*speed*site.facing*tick/60
        actors:update({{x = p.x, z = z, yaw = p.yaw, speed = speed, state = p.state}}, dt, tick)
        f.player = actors.visible[1]
        f:apply(dt)
        local v = (f.player.z-site.z)*site.facing
        for i, side in ipairs(sides) do
            local _, y, at = f:at("ball_" .. side, 0)
            if last[i] and v >= -site.length-0.1 and v <= -site.deck+0.1 then
                assert((at-last[i].z)^2 + (y-last[i].y)^2 < limit^2, "Foot jumped to a different tread")
                if not f.motion.gait.feet[i].planted then
                    checkSwing(f, side, gap(f, side))
                end
            end
            last[i] = {z = at, y = y}
        end
    end
end

-- Stop and turn in place. Both feet must settle instead of continually correcting the gait.
local function stop(site, style)
    local f = Figure.new(site.id, {floor = Plan.level, walk = style}, terrain)
    f.player.x, f.player.z = Plan.point(site, 0, -site.length)
    f.player.yaw, f.player.speed = site.yaw + math.pi, 1.55
    f:run(1.25)
    f.player.speed = 0
    for turn = 0, 3 do
        f.player.yaw = site.yaw + math.pi + turn*math.pi/2
        f:run(1)
        local phase = f.motion.gait.phase
        f:run(0.5)
        assert(phase == f.motion.gait.phase)
        for i, side in ipairs(sides) do
            assert(f.motion.gait.feet[i].planted and math.abs(gap(f, side)) < 0.01, "Idle foot missed a tread")
        end
    end
end

for _, site in ipairs(Plan.sites) do
    for _, speed in ipairs(speeds) do
        for direction = -1, 1, 2 do
            for body = 1, 2 do
                for size = 1, 9 do traverse(site, speed, direction, body, size) end
            end
        end
    end
    for style = 1, 6 do
        stop(site, style)
        for direction = -1, 1, 2 do
            for _, speed in ipairs(speeds) do
                smooth(site, speed, direction, style, 2)
                smooth(site, speed, direction, style, 3)
            end
        end
    end
end
