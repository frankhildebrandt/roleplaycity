local Camera = require("engine.client.camera")
local Emotes = require("games.linden.character.animation.emotes")
local Figure = require("tests.animation_figure")
local Footwear = require("games.linden.character.footwear")
local last = require("games.linden.character.animation.soles")
local Style = require("games.linden.client")
local abs = math.abs
local parents = {thigh_l = "pelvis", calf_l = "thigh_l", foot_l = "calf_l", ball_l = "foot_l"}

local function y(f, bone)
    local _, height = f:at(bone)
    return height
end

-- Check both contact patches after skinning, including when a bent leg carries no weight.
local function planted(f)
    for _, side in ipairs({"l", "r"}) do
        local sole = f:sole(side)
        assert(abs(sole[1][2]) < 0.0001 and abs(sole[2][2]) < 0.0001, "Heel or ball left the floor")
        assert(sole[3][2] >= -0.0001)
    end
end

-- Raised knees must not pass through the resting hands, even at the tallest stature.
local function lap(f)
    f.player.state.sitting = true
    f:apply(1)
    planted(f)
    for _, side in ipairs({"l", "r"}) do
        local knee = y(f, "calf_" .. side)
        assert(y(f, "middle_01_" .. side) > knee + 0.080 * f.motion.scale)
        assert(y(f, "middle_03_" .. side) > knee + 0.055 * f.motion.scale)
    end
end

-- The ankle rises more than the head. The toe stays level above the actual forefoot thickness.
local function standing(body, height)
    local base = Figure.new(body, {}, nil, height)
    base:apply(1)
    local scale = base.motion.scale
    for cut = 1, #Footwear.names do
        local sole = assert(last(body, cut))
        local f = Figure.new(body, {}, nil, height, sole)
        f:apply(1)
        planted(f)
        assert(f.motion.scale == scale and f.motion.height == base.motion.height)
        assert(sole.thickness > 0 and sole.gain >= sole.thickness and sole.gain <= sole.rise)
        local gain = f.motion.eyeY - base.motion.eyeY
        assert(abs(gain - scale * sole.gain) < 1e-6)
        for _, name in ipairs({"pelvis", "head", "eye_l", "eye_r"}) do
            assert(abs(y(f, name) - y(base, name) - gain) < 0.003, name)
        end
        for name, parent in pairs(parents) do
            assert(abs(f:distance(parent, name) - base:distance(parent, name)) < 1e-5, "Limb length changed")
        end
        assert(abs(y(f, "foot_l") - y(base, "foot_l") - scale * sole.rise) < 0.0001)
        assert(abs(y(f, "ball_l") - y(base, "ball_l") - scale * sole.thickness) < 0.0001)
        if sole.pitch > 0.25 then
            local _, _, knee = f:near("calf_l")
            local _, _, flat = base:near("calf_l")
            assert(knee > flat + 0.003 and f.motion.torso.pitch < -0.02)
        end
        lap(f)
    end
    local low, pump, pin, platform = last(body, 25), last(body, 28), last(body, 29), last(body, 46)
    assert(last(body, 1).gain > low.gain and last(body, 1).gain < pump.gain)
    assert(low.gain < 0.013 and pump.gain > low.gain + 0.03 and pin.gain > pump.gain + 0.01)
    assert(pin.gain > 0.055 and platform.gain > 0.07 and platform.gain > pin.gain)
    assert(last(body, 38).gain > 0.04 and last(body, 38).pitch < 0.05)
end

-- Both feet leave the ground only in these dances. A turn begins with a short hop onto the ball of one foot.
local jumps = {Pogo = true, Shuffle = true, Sprung = true, Drehung = true}
local hop = 0.25

-- Follow the same chair, camera and hand gesture with and without a pitched foot.
local function chair(body, height, cut)
    local sole = last(body, cut)
    local bare, high = Figure.new(body, {}, nil, height), Figure.new(body, {}, nil, height, sole)
    local camera = Camera.new()
    camera.first = true
    local aloft = 0
    local function step(sitting)
        for _, f in ipairs({bare, high}) do
            f.player.state.sitting = sitting
            f.player.z, f.player.yaw = sitting and 0.36 or 0, sitting and 0.43 or 0
            f:step(1/60)
        end
        Style.viewpoint(camera, high.player, high)
        local a, b = bare.motion, high.motion
        assert(a.x == b.x and a.z == b.z and a.yaw == b.yaw)
        local gain = sole.gain * b.scale * (1 - b.seated)
        assert(abs(camera.height - a.eyeY - gain) < 1e-6)
        if b.seated == 1 then
            assert(b.offset == a.offset and b.torso.pitch == a.torso.pitch)
            assert(abs(y(high, "head") - y(bare, "head")) < 0.0001)
        end
        if high.motion.gait.dancing then
            local supported = false
            for i = 1, 2 do
                local low, slip, down = high:contact(i)
                assert(low > -0.0001 and (not down or low < 0.0001 and slip < 0.0001))
                supported = supported or down
            end
            aloft = supported and 0 or aloft + 1 / 60
            assert(high.motion.act.emote.label ~= "Drehung" or aloft < hop, "The turn flies")
            assert(not sitting and (supported or jumps[high.motion.act.emote.label]), "Lost the ground")
        else
            planted(high)
        end
    end
    step(false)
    for _, sit in ipairs({true, false}) do
        for _ = 1, 30 do step(sit) end
        assert(high.motion.seated == (sit and 1 or 0))
        for emote, action in ipairs(Emotes) do
            for _, f in ipairs({bare, high}) do
                f.player.state.emote, f.player.state.wave = emote, 2
            end
            -- A seated figure refuses a dance from the first frame on.
            local frames = sit and action.available and 10 or 60
            for _ = 1, frames do step(sit) end
            if sit and action.available then
                assert(high.motion.act.weight == 0 and bare.motion.act.weight == 0, action.label)
            elseif sit and action.arm then
                local hand = action.side == "left" and "hand_l" or "hand_r"
                assert(abs(y(high, hand) - y(bare, hand)) < 0.0001, action.label)
            end
            for _ = 1, frames do step(sit) end
        end
    end
end

-- A shorter stride preserves the speed in the world and keeps each loaded foot on its contact.
local function move(body, cut, speed)
    local high = Figure.new(body, {walk = 4}, nil, 5, last(body, cut))
    local bare = Figure.new(body, {walk = 4})
    high.player.speed, bare.player.speed = speed, speed
    high:run(1.5)
    bare:run(1.5)
    local gain = 0
    for _ = 1, 120 do
        high:step(1/60)
        bare:step(1/60)
        gain = gain + y(high, "head") - y(bare, "head")
        for i, leg in ipairs(high.motion.gait.legs) do
            local low, slip, load = high:contact(i)
            assert(low > -0.0015 and (not load or low < 0.0055 and slip < 0.003))
            local x, y, z, w = high.pose:orientation(leg.foot)
            assert(2 * (w*x - y*z) > math.sin(-0.85), "Overextended ankle")
        end
    end
    assert(gain/120 > 0.03 and high.motion.gait.length < bare.motion.gait.length)
    assert(high.player.z == bare.player.z and high.player.distance == bare.player.distance)
end

-- Follow the grade along and across both soles, including the return from toe-off.
local function slope(body, cut, grade, speed)
    local terrain = {height = function(_, x, z) return -grade*z + 0.05*x end}
    local figure = Figure.new(body, nil, terrain, 5, last(body, cut))
    figure.player.speed = speed
    figure:run(1)
    for _ = 1, 90 do
        figure:step(1/60)
        for i = 1, 2 do
            local low, slip, load = figure:contact(i)
            assert(low > -0.004 and (not load or low < 0.012 and slip < 0.004), "Lost support on a slope")
        end
    end
end

local checks = {29, 46}
for cut = 149, #Footwear.names do checks[#checks + 1] = cut end
-- "footwear heels 2 1 3" checks the first of three parts of body 2, so that CTest can run them at the same time.
local split = arg and arg[3] == "heels" and arg[4]
local bodies = split and {tonumber(arg[4]) or 0} or {1, 2}
local part, parts = split and tonumber(arg[5]) or 1, split and tonumber(arg[6]) or 1
assert(part >= 1 and part <= parts, "Expected a part and the number of parts")
local jobs, done = 0, 0

-- Deal the checks out to the parts in turn.
local function deal(check, ...)
    jobs = jobs + 1
    if (jobs - part) % parts ~= 0 then return end
    check(...)
    done = done + 1
end

for _, body in ipairs(bodies) do
    assert(body == 1 or body == 2, "Expected body 1 or 2")
    for height = 1, 9 do deal(standing, body, height) end
    for _, cut in ipairs({19, 29, 30, 42, 46, 162, 164, 170, 174, 182}) do
        for _, speed in ipairs({1.55, 3.25, 5.8, 7.6}) do deal(move, body, cut, speed) end
    end
    for _, cut in ipairs(checks) do
        for _, height in ipairs({1, 5, 9}) do deal(chair, body, height, cut) end
        for _, grade in ipairs({-0.3, -0.15, 0.15, 0.3}) do
            for _, speed in ipairs({1.55, 3.25}) do deal(slope, body, cut, grade, speed) end
        end
    end
end
print(("PASS heels | %d of %d checks: fits, hands, head, knees, stride, slopes, gestures and camera"):format(done, jobs))
