local Figure = require("tests.animation_figure")
local Emotes = require("games.linden.character.animation.emotes")
local dt = 1 / 60

local function difference(a, b)
    return {a[1] - b[1], a[2] - b[2], a[3] - b[3]}
end

local function length(p)
    return math.sqrt(p[1]^2 + p[2]^2 + p[3]^2)
end

-- Limit both movement per frame and its change. A frozen first frame after a fast stroke fails the
-- second check even when every individual joint stays in range.
local function watch(f, frames, limit, change)
    local points, delta = {}, {}
    for frame = 0, frames do
        if frame > 0 then
            if change then change(f.player, frame) end
            f:step(dt)
        end
        for _, name in ipairs({"middle_03_l", "middle_03_r", "eye_r"}) do
            local now = {f:near(name)}
            if points[name] then
                local step = difference(now, points[name])
                assert(length(step) < limit, name .. " springt beim Wechsel")
                if delta[name] then
                    assert(length(difference(step, delta[name])) < 0.065, name .. " ändert das Tempo abrupt")
                end
                delta[name] = step
            end
            points[name] = now
        end
    end
end

local function begin(f, id, left)
    f.player.state.wave, f.player.state.emote = left or 2, id
    return f
end

local function stop(player)
    player.state.wave, player.state.emote = 0, nil
end

local function interrupt(player, frame)
    if frame == 3 then stop(player) end
end

local function switch(player, frame)
    if frame == 3 then player.state.wave, player.state.emote = 2, 8 end
    if frame == 9 then player.state.wave, player.state.emote = 2, 6 end
    if frame == 14 then stop(player) end
end

-- Compare the grip with a twin lifting the same object. Include cancellation halfway through lifting it.
local function occupied(body, device, cancel)
    local f, twin = Figure.new(body):run(0.5), Figure.new(body):run(0.5)
    begin(f, device and 7 or 10):run(0.75)
    twin:run(0.75)
    local function take(player)
        if device then player.state.device = device else player.state.carry = 7 end
    end
    take(twin.player)
    local frames = device and 22 or 21
    watch(f, frames, 0.14, function(player, frame)
        if frame == 1 then take(player) end
        if frame == cancel then stop(player) end
    end)
    twin:run(frames * dt)
    for _, joint in ipairs({"middle_01_l", "middle_01_r"}) do
        local offset = difference({f:near(joint)}, {twin:near(joint)})
        assert(length(offset) < 0.01, "Die auslaufende Geste löst die Hand vom Griff")
    end
end

-- Neither hand was raised while holding a tablet. Cancelling and stowing it together must not
-- cause the previously hidden gesture to appear on the way down.
local function stow(body)
    local f, twin = Figure.new(body, {device = 2}):run(0.5), Figure.new(body, {device = 2}):run(1.25)
    begin(f, 10):run(0.75)
    stop(f.player)
    f.player.state.device, twin.player.state.device = nil, nil
    for _ = 1, 36 do
        f:step(dt)
        twin:step(dt)
        for _, name in ipairs({"middle_03_l", "middle_03_r"}) do
            assert(length(difference({f:near(name)}, {twin:near(name)})) < 0.01, "Die Hand greift beim Wegstecken ins Leere")
        end
    end
end

for body = 1, 2 do
    stow(body)
    for _, cancel in ipairs({1, 7}) do
        occupied(body, nil, cancel)
        occupied(body, 2, cancel)
    end
    for id in ipairs(Emotes) do
        local f = Figure.new(body):run(0.5)
        for _, frame in ipairs({10, 40, 100}) do
            watch(begin(f, id):run(frame * dt), 36, 0.12, interrupt)
            assert(f.motion.act.fade == 0 and f.motion.act.weight == 0)
        end
        watch(begin(f, id):run(0.50), 48, 0.13, switch)
        for _, left in ipairs({0.35, 0.52, 0.75}) do
            watch(begin(f, id, left), 46, 0.12)
        end
    end

    -- The rising hands follow through briefly before coming down.
    local f = begin(Figure.new(body):run(0.5), 10):run(0.2)
    local _, high = f:near("middle_03_l")
    stop(f.player)
    f:step(dt)
    assert(select(2, f:near("middle_03_l")) > high + 0.035)
    assert(select(2, f:run(0.5):near("middle_03_l")) < high - 0.20)

    for _, device in ipairs({1, 2, 3}) do
        watch(begin(f, 11):run(0.15), 66, 0.145, function(player, frame)
            if frame == 3 then player.state.device = device end
            if frame == 34 then player.state.device = nil end
        end)
        f:run(1)
    end
    f.player.speed = 1.55
    f:run(0.5)
    watch(begin(f, 7):run(0.70), 36, 0.12, function(player, frame)
        if frame == 3 then player.speed = 0 end
    end)
end
