local Interactions = require("games.linden.character.interactions")
local Look = require("games.linden.character.look")
local Motion = require("games.linden.character.motion")
local transfer = require("tests.interactions_lift")
local abs, sqrt = math.abs, math.sqrt

-- A pose with no methods catches any attempt to write over another activity.
local function inactive(id, left, busy, speed)
    local state = {activity = id, remaining = left, wave = 0}
    if busy then state[busy] = 1 end
    local player = {state = state, speed = speed or 0}
    local motion = {}
    Interactions.new({}, {}):apply(player, 0, motion)
    assert(not next(motion))
end
inactive()
inactive(6, 0.3)
inactive(2, 0)
inactive(3, -0.1)
inactive(5, 2)
inactive(5, 0.6, nil, 3.25)
for _, key in ipairs({"wave", "device", "sitting", "bed", "car", "ragdoll", "carry", "lift"}) do
    inactive(1, 0.4, key)
    inactive(5, 0.7, key)
end

local function joint(pose, name)
    return pose:point(name, pose:pivot(name))
end

local function distance(x, y, z, a, b, c)
    return sqrt((x-a)^2 + (y-b)^2 + (z-c)^2)
end

local function actor(rig, body, height, id, wrist)
    local look = Look.neutral()
    look.body, look.height = body, height
    if wrist then look[wrist] = 2 end
    local state = {wave = 0, look = Look.encode(look), activity = id}
    local player = {id = 1, x = 0, z = 0, yaw = 0, speed = 0, state = state}
    local pose = rig:pose()
    local motion = Motion.new(pose, body, height)
    local animator = Interactions.new(pose, look)
    local function frame(t, sample, layer)
        state.remaining = Interactions.duration[id] - (sample or t)
        player.distance = t * player.speed
        animator:prepare(player, t, motion)
        motion:apply(player, t)
        motion.ground = 0
        animator:apply(player, t, motion, layer)
    end
    return player, pose, motion, frame
end

-- The palm approaches open, closes and dips, then returns to the walking layer.
local function door(rig, body, height, sign)
    local id = sign < 0 and 1 or 2
    local side, free = sign < 0 and "l" or "r", sign > 0 and "l" or "r"
    local player, pose, motion, frame = actor(rig, body, height, id)
    local function sample(t)
        frame(t)
        local x, y, z = joint(pose, "middle_01_" .. side)
        local a, b, c = joint(pose, "hand_" .. side)
        return x * sign, y * motion.scale + motion.offset, z,
               distance(a, b, c, joint(pose, "middle_03_" .. side))
    end
    local x, y, z, open = sample(0.30)
    assert(x > 0.10 and y > 1.02 and y < 1.34 and z < -0.46, "Missed the door handle")
    assert(select(3, joint(pose, "hand_" .. free)) > -0.18, "Raised both hands at the door")
    local _, down, pushed, grip = sample(0.48)
    assert(y - down > 0.035 and z - pushed > 0.015 and open - grip > 0.02, "Missing press or grip")
    assert(select(3, sample(0.86)) > -0.20, "Hand did not withdraw")
    player, pose, motion, frame = actor(rig, body, height, id)
    player.speed = 3.25
    for i = 0, 17 do frame(i / 60) end
    local _, level, forward = sample(0.30)
    assert(level > 0.98 and level < 1.38 and forward < -0.42, "Walking swung the hand away")
    player, pose, motion, frame = actor(rig, body, height, id)
    frame(0.30, nil, {nearDoor = function() return {x = sign * 0.12, z = -0.40} end})
    local a, _, b = joint(pose, "middle_01_" .. side)
    assert(abs(a * motion.scale * sign - 0.12) < 0.05 and abs(b * motion.scale + 0.40) < 0.05,
           "Elbow did not fold at a nearby door")
end

local function handles()
    local door = {x = 2, z = 4, w = 1.216, cos = 0, sin = 1, travel = 1.29}
    local x, z = Interactions.handle(door)
    assert(x == 2 and z > 4.45 and z < 4.52)
    door.travel = -1.29
    assert(abs(select(2, Interactions.handle(door)) + z - 8) < 0.001)
    door.travel, door.single = nil, true
    assert(abs(select(2, Interactions.handle(door)) - 3.60) < 0.03)
    door.single = false
    assert(select(2, Interactions.handle(door)) == 4)
end

-- Measure the view direction and the outer side of the cuff on the rendered skeleton.
local function watch(rig, body, wrist)
    local _, pose, _, frame = actor(rig, body, 5, 5, wrist)
    local right = wrist == "wristR"
    local side, sign = right and "r" or "l", right and 1 or -1
    local forearm, eye = "lowerarm_" .. side, "eye_" .. side
    frame(0.90)
    local x, y, z = joint(pose, "hand_" .. side)
    local ex, ey, ez = joint(pose, eye)
    local dx, dy, dz = ex - x, ey - y, ez - z
    local length = sqrt(dx^2 + dy^2 + dz^2)
    local function aligned(j, u, v, w)
        local a, b, c = pose:point(j, u, v, w)
        local ox, oy, oz = pose:point(j, 0, 0, 0)
        return ((a-ox)*dx + (b-oy)*dy + (c-oz)*dz) / length
    end
    assert(abs(x) < 0.15 and z < -0.28 and sign * joint(pose, forearm) > 0.22, "Wrist outside reading pose")
    assert(aligned(forearm, sign * 0.73, 0.68, 0) > 0.90, "Dial faces away")
    assert(aligned(eye, 0, 0, 1) > 0.98, "Eyes missed the wrist")
    frame(1.38)
    assert(select(3, joint(pose, "hand_" .. side)) < -0.26, "Arm dropped before the glance ended")
    frame(1.82)
    assert(select(2, joint(pose, "hand_" .. side)) < 1, "Wrist did not settle")
end

-- Repeated packets still animate. Late joins start at the supplied phase.
local function snapshots(rig)
    local _, pose, _, frame = actor(rig, 1, 5, 2)
    local calls = 0
    local layer = {nearDoor = function()
        calls = calls + 1
        return {x = 0.40, z = -0.70}
    end}
    frame(0.12, 0.12, layer)
    local _, _, start = joint(pose, "hand_r")
    frame(0.22, 0.12, layer)
    assert(select(3, joint(pose, "hand_r")) < start - 0.10)
    frame(0.30, 0.25, layer)
    assert(joint(pose, "hand_r") > 0.28 and calls == 1, "Door bearing lost between snapshots")
    frame(0.98, 0.25, layer)
    assert(select(3, joint(pose, "hand_r")) > -0.15, "Expired gesture replayed")

    local _, watchPose, _, watchFrame = actor(rig, 1, 5, 5)
    watchFrame(0, -0.01)
    watchFrame(0.30, -0.01)
    assert(select(3, joint(watchPose, "hand_l")) < -0.16, "Rounded first tick stalled the glance")
end

-- The first stationary snapshot can arrive while the rendered actor is still braking.
local function stop(rig)
    local player, pose, _, frame = actor(rig, 1, 5, 5)
    local x, y, z
    for i = 0, 40 do
        local t = i / 144
        player.speed = 5.8 * math.exp(-20 * t)
        frame(t)
        local a, b, c = joint(pose, "hand_l")
        if x and t > 0.13 then assert(distance(x, y, z, a, b, c) < 0.05, "Wrist snapped after braking") end
        x, y, z = a, b, c
    end
end

handles()
for body, name in ipairs({"male", "female"}) do
    local rig = Rig.new("assets/characters/" .. name .. ".glb")
    if body == 1 then
        snapshots(rig)
        stop(rig)
    end
    for _, height in ipairs({1, 5, Look.limits.height}) do
        for sign = -1, 1, 2 do door(rig, body, height, sign) end
        for id = 3, 4 do transfer(id, actor(rig, body, height, id)) end
    end
    watch(rig, body)
    watch(rig, body, "wristL")
    watch(rig, body, "wristR")
end
