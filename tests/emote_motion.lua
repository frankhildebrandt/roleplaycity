local Figure = require("tests.animation_figure")
local Shape = require("games.linden.character.figure")
local Look = require("games.linden.character.look")
local Emotes = require("games.linden.character.animation.emotes")
local min, max, sqrt = math.min, math.max, math.sqrt

local function distance(a, b)
    return sqrt((a[1] - b[1])^2 + (a[2] - b[2])^2 + (a[3] - b[3])^2)
end

-- Measure the arms and face relative to the hips, so movement of the root cannot pass for a gesture.
local function sample(f)
    local x, y, z = f:near("pelvis")
    local points = {}
    for i, name in ipairs({"eye_l", "eye_r", "lowerarm_l", "lowerarm_r", "middle_03_l", "middle_03_r"}) do
        local a, b, c = f:near(name)
        points[i] = {a - x, b - y, c - z}
    end
    return points
end

local function apart(a, b)
    local worst = 0
    for i, point in ipairs(a) do worst = max(worst, distance(point, b[i])) end
    return worst
end

-- Compare approach and return at equal distances in time from the ends. Even the held salute has a
-- small elbow movement, and the face keeps responding during the central second of every gesture.
local function stroke(f, id)
    local name, scale = Emotes[id].label, f.motion.scale
    local rest, before, lift, main, release = sample(f)
    local travel, low, high = 0, 9, -9
    f.player.state.wave, f.player.state.emote = 2, id
    before = rest
    for frame = 1, 120 do
        if Emotes[id].sustain and frame == 91 then f.player.state.wave = 0 end
        f:step(1 / 60)
        local now, brow = sample(f), f.motion.act.brow
        local step = apart(now, before) / scale
        assert(step < 0.125 and (frame < 120 or step < 0.012), name .. " springt beim Bewegen")
        if frame == 12 then lift = now end
        if frame == 30 then main = now end
        if frame > 30 and frame <= 90 then
            travel, low, high = max(travel, apart(main, now)), min(low, brow), max(high, brow)
        end
        if frame == 108 then release = now end
        before = now
    end
    -- Arms that keep hanging during a quiet dance have neither a lift nor a return.
    local hanging = Emotes[id].feet and not Emotes[id].arm
    assert(hanging or apart(rest, lift) > 0.012 * scale and apart(release, before) > 0.004 * scale, name .. " fehlt ein Anlauf oder Ausklang")
    assert(hanging or apart(lift, release) > 0.018 * scale, name .. " kehrt auf demselben Weg um")
    assert(travel > 0.01 * scale and high - low > 0.05, name .. " friert ein")
    assert(f.motion.act.weight < 1e-6 and f.motion.act.fade == 0, name .. " endet zu spät")
end

-- A fully bent torso has its own forward axis. The knuckles must stay clear of the shirt.
local function bow(pose, depth)
    local x, y, z = pose:point("middle_01_r", pose:pivot("middle_01_r"))
    local a, b, c = pose:point("spine_03", pose:pivot("spine_03"))
    local ox, oy, oz = pose:point("spine_03", 0, 0, 0)
    local dx, dy, dz = pose:point("spine_03", 0, 0, -1)
    local reach = (x - a) * (dx - ox) + (y - b) * (dy - oy) + (z - c) * (dz - oz)
    assert(reach > 0.19 + 0.10 * depth, "Die Hand verschwindet beim Verbeugen im Oberkörper")
end

local function heart(f)
    for _, finger in ipairs({"index", "thumb"}) do
        local a, b = {f:tip(finger, "l")}, {f:tip(finger, "r")}
        assert(a[1] < b[1] and distance(a, b) < 0.015, "Die Fingerspitzen bilden kein Herz")
    end
end

local function actor(body, height, size)
    local look = Look.neutral()
    look.body, look.height, look.build = body, height, size
    for _, field in ipairs(Shape.fields) do look[field] = size end
    return Figure.new(body, nil, nil, height, nil, look):run(0.5)
end

for body = 1, 2 do
    for _, size in ipairs({1, 5, 9}) do
        for id, emote in ipairs(Emotes) do
            if not emote.pole and not emote.once then stroke(actor(body, size, size), id) end
        end
    end
    for height = 1, 9, 4 do
        for size = 5, 9 do
            local f = actor(body, height, size)
            for _, id in ipairs({7, 12}) do
                f.player.state.wave, f.player.state.emote = 2, id
                for frame = 1, 120 do
                    f:step(1 / 60)
                    if frame >= 30 and frame <= 90 then
                        if id == 7 then bow(f.pose, (size - 5) / 4) else heart(f) end
                    end
                end
            end
        end
    end
end
