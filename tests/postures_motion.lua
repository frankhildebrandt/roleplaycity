local Motion = require("games.linden.character.motion")
local sole = require("games.linden.character.animation.soles")
local Look = require("games.linden.character.look")
local Postures = require("games.linden.postures")
local joints = {"pelvis", "head", "hand_l", "hand_r", "foot_l", "foot_r", "calf_l", "calf_r"}
local step = 1 / 60

-- Somebody on a wide sofa without a world around it. "cut" names a skirt, and the second one is short.
local function person(body, cut)
    local look, rig = Look.neutral(), Rig.new("assets/characters/" .. (body == 1 and "male" or "female") .. ".glb")
    look.body, look.skirt = body, cut or 1
    local player = {id = 3, x = 0, z = 0, yaw = 0, speed = 0, state = {look = Look.encode(look), walk = 1, wave = 0, floor = 0, sitting = true}}
    return {player = player, motion = Motion.new(rig:pose(), body, 5, nil, sole(body), look, 0, cut == 2), time = 10}
end

local function pass(one, seconds, watch)
    for _ = 1, math.ceil(seconds / step) do
        one.time = one.time + step
        one.motion:apply(one.player, one.time)
        if watch then watch(one) end
    end
end

-- Where the joints are on display, above the floor and in front of the seat.
local function places(one)
    local pose, motion, result = one.motion.pose, one.motion, {}
    for _, joint in ipairs(joints) do
        local x, y, z = pose:point(joint, pose:pivot(joint))
        result[joint] = {x, y + motion.offset / motion.scale, z}
    end
    return result
end

local function distance(a, b)
    return math.sqrt((a[1] - b[1])^2 + (a[2] - b[2])^2 + (a[3] - b[3])^2)
end

local function furthest(a, b)
    local most, which = 0, nil
    for joint, place in pairs(a) do
        local way = distance(place, b[joint])
        if way > most then most, which = way, joint end
    end
    return most, which
end

-- The lowest point of both soles above the floor.
local function soles(one)
    local pose, motion, lowest = one.motion.pose, one.motion, math.huge
    for side, joint in ipairs({"foot_l", "foot_r"}) do
        local x, _, z = pose:pivot(joint)
        for _, way in ipairs({0.04, -motion.gait.feet[side].front}) do
            local _, y = pose:point(joint, x, 0, z + way)
            lowest = math.min(lowest, y + motion.offset / motion.scale)
        end
    end
    return lowest
end

-- A change is never faster than a calm reach, and no foot sinks into the floor on the way.
local function smooth(label)
    local past
    return function(one)
        local now = places(one)
        if past then
            local way, joint = furthest(now, past)
            assert(way < 0.055, ("%s: %s jumps %.3f m"):format(label, joint or "", way))
        end
        local sole = soles(one)
        assert(sole > -0.005, ("%s: a foot sinks %.3f m"):format(label, sole))
        past = now
    end
end

-- Reach every pose from the one before, back to the plain one, and cut a change short.
local function changes(body)
    local one, plain = person(body), person(body)
    pass(one, 2)
    pass(plain, 2)
    for _, id in ipairs(Postures.seat) do
        one.player.state.pose = id
        pass(one, 0.5, smooth("pose " .. id))
        one.player.state.pose = nil
        pass(one, 0.4, smooth("back from " .. id))
        one.player.state.pose = id
        pass(one, 2, smooth("again " .. id))
    end
    one.player.state.pose = nil
    pass(one, 2, smooth("plain"))
    pass(plain, one.time - plain.time)
    local way, joint = furthest(places(one), places(plain))
    assert(way < 0.03, ("The plain pose moved by %.3f m at %s"):format(way, joint or ""))
end

-- Whoever joins late sees the finished pose at once.
local function late(body)
    for _, id in ipairs(Postures.seat) do
        local one, guest = person(body), person(body)
        pass(one, 1)
        one.player.state.pose, guest.player.state.pose = id, id
        pass(one, 3)
        guest.time = one.time - step
        pass(guest, step)
        local way, joint = furthest(places(one), places(guest))
        assert(way < 0.05, ("Pose %d starts %.3f m away at %s"):format(id, way, joint or ""))
    end
end

-- Get up from every pose and stand like anybody else.
local function rising(body)
    local standing = person(body)
    standing.player.state.sitting = false
    pass(standing, 1)
    local height = places(standing).pelvis[2]
    for _, id in ipairs(Postures.seat) do
        local one = person(body)
        one.player.state.pose = id
        pass(one, 2)
        one.player.state.sitting, one.player.state.pose = false, nil
        pass(one, 2)
        assert(math.abs(places(one).pelvis[2] - height) < 0.02 and soles(one) > -0.02, "Stuck in pose " .. id)
    end
end

-- A short skirt keeps the knees together in whatever pose it allows.
local function skirted(body)
    local one = person(body, 2)
    for _, id in ipairs(Postures.seat) do
        one.player.state.pose = id
        pass(one, 2)
        local now = places(one)
        assert(math.abs(now.calf_l[1] - now.calf_r[1]) < 0.30, "Pose " .. id .. " spreads the knees below a skirt")
    end
end

for body = 1, 2 do
    changes(body)
    late(body)
    rising(body)
    skirted(body)
end
