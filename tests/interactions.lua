local Acts = require("games.linden.activities")
local State = require("games.linden.state")
local Interactions = require("games.linden.character.interactions")
local Look = require("games.linden.character.look")
local Figure = require("tests.animation_figure")
local sole = require("games.linden.character.animation.soles")
local door = require("tests.interactions_door")
local transfer = require("tests.interactions_lift")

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

-- Compare a local axis of the eye or cuff with the line from the target to the eye.
local function alignment(self, eye, target, bone, x, y, z)
    local pose = self.pose
    local ex, ey, ez = pose:point(eye, pose:pivot(eye))
    local tx, ty, tz = pose:point(target, pose:pivot(target))
    local a, b, c = pose:point(bone, x, y, z)
    local u, v, w = pose:point(bone, 0, 0, 0)
    local length = math.sqrt((ex-tx)^2 + (ey-ty)^2 + (ez-tz)^2)
    return ((a-u)*(ex-tx) + (b-v)*(ey-ty) + (c-w)*(ez-tz)) / length
end

-- Run the same layers as Avatar:animate with independently timed snapshots.
local function actor(body, height, id, wrist, cut, watchCut)
    local look = Look.neutral()
    look.body, look.height = body, height
    if cut then look.shoeCut, look.shoes = cut, 4 end
    if wrist then look[wrist] = watchCut or 2 end
    local state = {mode = 2, look = Look.encode(look), activity = id}
    local figure = Figure.new(body, state, nil, height, sole(body, cut))
    local animator = Interactions.new(figure.pose, look)
    figure.alignment = alignment
    function figure:frame(t, sample, layer)
        state.remaining = state.activity and Interactions.duration[id] - (sample or t) or nil
        animator:prepare(self.player, t, self.motion)
        self:step(t - self.time)
        self.motion.ground = self.ground
        animator:apply(self.player, t, self.motion, layer)
    end
    return figure
end

-- Measure the view direction and the outer side of the cuff on the rendered skeleton.
local function watch(body, wrist, cut)
    local f = actor(body, 5, 5, wrist, nil, cut)
    local right = wrist == "wristR"
    local side, sign = right and "r" or "l", right and 1 or -1
    local forearm, eye, hand = "lowerarm_" .. side, "eye_" .. side, "hand_" .. side
    f:frame(0.90)
    local x, _, front = f:near(hand)
    assert(math.abs(x) < 0.15 and front > 0.28 and sign * f:near(forearm) > 0.22, "Wrist outside reading pose")
    assert(f:alignment(eye, hand, forearm, sign * 0.73, 0.68, 0) > 0.90, "Dial faces away")
    assert(f:alignment(eye, hand, eye, 0, 0, 1) > 0.98, "Eyes missed the wrist")
    f:frame(1.42)
    assert(f:alignment(eye, hand, eye, 0, 0, 1) < 0.90, "Gaze followed the descending arm")
    assert(select(3, f:near(hand)) > 0.26, "Arm dropped before the glance ended")
    f:frame(1.82)
    assert(select(2, f:near(hand)) < 1, "Wrist did not settle")
end

-- Repeated packets still animate. Late joins start at the supplied phase.
local function snapshots()
    local f = actor(1, 5, 2)
    local calls = 0
    local layer = {nearDoor = function()
        calls = calls + 1
        return {x = 0.40, z = -0.70}
    end}
    f:frame(0.12, 0.12, layer)
    local _, _, start = f:near("hand_r")
    f:frame(0.22, 0.12, layer)
    assert(select(3, f:near("hand_r")) > start + 0.10)
    f:frame(0.30, 0.25, layer)
    assert(f:near("hand_r") > 0.28 and calls == 1, "Door bearing lost between snapshots")
    f:frame(0.98, 0.25, layer)
    assert(select(3, f:near("hand_r")) < 0.15, "Expired gesture replayed")

    f = actor(1, 5, 5)
    f.player.state.activity = nil
    assert(Acts.play(f.player, "watch"))
    local packet = assert(State.decode(State.encode(f.player.state)))
    assert(packet.activity == 5 and not packet.device)
    local first = Interactions.duration[5] - packet.remaining
    f:frame(0, first)
    f:frame(0.30, first)
    assert(select(3, f:near("hand_l")) > 0.16, "Rounded first tick stalled the glance")
end

-- The first stationary snapshot can arrive while the rendered actor is still braking.
local function stop()
    local f = actor(1, 5, 5)
    local x, y, z
    for i = 0, 40 do
        local t = i / 144
        f.player.speed = 5.8 * math.exp(-20 * t)
        f:frame(t)
        local a, b, c = f:near("hand_l")
        if x and t > 0.13 then assert((x-a)^2 + (y-b)^2 + (z-c)^2 < 0.05^2, "Wrist snapped after braking") end
        x, y, z = a, b, c
    end
end

local function onHeels(body, height, id)
    return actor(body, height, id, nil, 46)
end

snapshots()
stop()
for body = 1, 2 do
    for _, height in ipairs({1, 5, Look.limits.height}) do
        for _, dressed in ipairs({actor, onHeels}) do
            for sign = -1, 1, 2 do door(dressed, body, height, sign) end
            for id = 3, 4 do transfer(dressed, body, height, id) end
        end
    end
    watch(body)
    for _, cut in ipairs({2, 7, 9, 13}) do
        watch(body, "wristL", cut)
        watch(body, "wristR", cut)
    end
end
