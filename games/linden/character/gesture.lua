local Arm = require("games.linden.character.animation.arm")
local Armwear = require("games.linden.character.armwear")
local Emotes = require("games.linden.character.animation.emotes")
local Path = require("games.linden.character.animation.emote_path")
local Hands = require("games.linden.character.animation.hands")
local Rotation = require("games.linden.character.animation.rotation")
local Gesture = {}
Gesture.__index = Gesture
local cos, pi, min, max = math.cos, math.pi, math.min, math.max

-- Left arm in local space, with the palm facing the thigh. Mirror yaw and roll on the right.
local rest = {
    {{-0.11, 0.07, 0.55}, {-0.41, 0.17, 0.10}, {-0.04, 0.24, 0.11}},
    {{-0.13, 0.08, 0.52}, {-0.32, 0.17, 0.13}, {0.04, 0.31, 0.04}},
}
local lap = {
    {{0.00, -0.43, 0.52}, {0.08, -0.40, -0.37}, {0.13, -0.05, -0.60}},
    {{0.05, -0.43, 0.52}, {0.04, -0.37, -0.35}, {0.09, -0.08, -0.59}},
}
-- Forearms level and the palms turned up under both sides of a load. The elbows leave the ribs for a wide one.
local loads = {
    {"upperarm_r", 0.012, -0.285, 0.300, fingers = {-0.16, 0.06, 1}, palm = {-0.78, 0.62, 0},
     elbow = {0.35, -1, -0.45}, forward = 0.06},
    {"upperarm_r", 0.180, -0.285, 0.300, fingers = {-0.12, 0.06, 1}, palm = {-0.88, 0.48, 0},
     elbow = {0.60, -1, -0.45}, forward = 0.06},
}
-- Width of a load in metres that fits between the hands of either goal.
local widths = {{0.373, 0.754}, {0.311, 0.649}}
-- The raised thigh of crossed legs lifts both forearms, the left one up to the knee.
local raised = {l = 0.34, r = 0.07}
local cache = {}

-- Solve the goals of all gestures once per rig.
local function keys(pose, body)
    if cache[body] then return cache[body] end
    local arm = Arm.new(pose)
    local function solve(goals)
        local first = arm:reach(goals[1])
        return {first, goals[2] and arm:reach(goals[2]) or first}
    end
    local set = {arm = arm, load = solve(loads)}
    for _, emote in pairs(Emotes) do
        if emote.arm then
            local right = Path.solve(arm, emote.arm)
            set[emote] = {r = right, l = emote.left and Path.solve(arm, emote.left) or right}
        end
    end
    cache[body] = set
    return set
end

-- Turns of shoulder, elbow and wrist, the shape of the hand and the movement of the collarbone.
local function blank()
    return {Rotation.new(), Rotation.new(), Rotation.new(), shape = {}, forward = 0, raise = 0}
end

local function side(name, sign, look)
    return {
        name = name, sign = sign, clavicle = "clavicle_" .. name, shown = blank(), past = blank(),
        fist = look and Armwear.boxing(look, sign),
        joints = {"upperarm_" .. name, "lowerarm_" .. name, "hand_" .. name},
    }
end

function Gesture.new(pose, body, look)
    return setmetatable({pose = pose, body = body, keys = keys(pose, body),
                         left = side("l", -1, look), right = side("r", 1, look)}, Gesture)
end

local turn = Rotation.new()

-- Swing one arm against its leg, whichever way the figure goes. Keep elbows bent through a fast reversal, raise both
-- arms in the air and follow the slope of the thighs with the resting hands before gestures take over.
local function swing(self, arm, now, frame)
    local phase, body, seated, breath = frame.phase, frame.body, frame.seated, frame.breath
    local first, second = rest[self.body], lap[self.body]
    local wave = -arm.sign * cos(phase - 2 * pi * now.swung) * frame.course * body
    arm.wave = wave
    local follow = 0.5 - 0.5 * arm.sign * cos(phase - 2 * pi * now.pumped) * frame.course
    local function base(i, k)
        local target = second[i][k]
        if k == 1 and frame.lapRest then target = target + frame.lapRest[i] end
        return first[i][k] + (target - first[i][k]) * seated
    end
    local brace = frame.brace
    local room = (frame.clearance or 0) * (1 - 0.07 * seated)
    if arm.padded then room = room + 0.065 * (1 - seated) end
    local pump = min(1, max(0, now.elbow)) * body
    room = room + pump * (0.067 + 0.53 * room)
    local shown, h, air = arm.shown, self.keys.arm.hinge, frame.air * body
    local lift = frame.lap * seated
    local shoulder = base(1, 1) + 0.35 * lift + now.back * body + now.swing * wave * (1 - 0.55 * brace)
    Rotation.euler(shown[1], shoulder + 0.014 * breath + 0.12 * air,
                   -base(1, 2) + now.cross * follow * body, -base(1, 3) + room + now.flare * body + 0.58 * air + 0.26 * brace)
    local lapFold = frame.skirt and 0.09 * seated or 0
    Rotation.euler(shown[2], base(2, 1) + lift + lapFold + raised[arm.name] * frame.crossed, -base(2, 2), -base(2, 3))
    local flexion = (now.elbow + now.pump * follow) * body + air * (0.55 - 0.90 * max(0, min(1, now.elbow)))
    flexion = flexion + (1.14 - flexion) * brace
    if flexion ~= 0 then Rotation.multiply(shown[2], Rotation.around(turn, h[1], h[2], h[3], flexion), shown[2]) end
    Rotation.euler(shown[3], base(3, 1) + 0.06 * wave, -base(3, 2) + 0.10 * now.fist * body, -base(3, 3))
    shown.forward, shown.raise = 0.055 * wave, 0.009 * breath
    Hands.relax(shown.shape, 0.36 + now.fist * body - 0.16 * seated + 0.021 * breath, self.body == 1 and -0.16 or -0.12)
end

-- Bend the elbow before the shoulder rises and stretch it last, which keeps the hand close to the body.
local function mix(shown, key, shape, weight)
    for i = 1, 3 do Rotation.mix(shown[i], key[i], i == 2 and weight^0.55 or weight) end
    shown.forward = shown.forward + (key.forward - shown.forward) * weight
    shown.raise = shown.raise + (key.raise - shown.raise) * weight
    Hands.mix(shown.shape, shape, weight)
end

Gesture.mix = mix

local between = {Rotation.new(), Rotation.new(), Rotation.new()}

-- Find the pose of one arm between two goals. The wrist may trail behind the forearm.
local function middle(pair, share, late)
    for i = 1, 3 do
        local key, goal = pair[1][i], between[i]
        goal[1], goal[2], goal[3], goal[4] = key[1], key[2], key[3], key[4]
        Rotation.mix(goal, pair[2][i], i == 3 and late or share)
    end
    between.forward = pair[1].forward + (pair[2].forward - pair[1].forward) * share
    between.raise = pair[1].raise + (pair[2].raise - pair[1].raise) * share
    return between
end

-- Open the hands to the width of a load, as far as the arms reach.
local function embrace(self, width)
    local fit = widths[self.body]
    local share = max(0, min(1, (width - fit[1]) / (fit[2] - fit[1])))
    return middle(self.keys.load, share, share)
end

local function pose(self, arm, now, frame, act, hold)
    Path.begin(arm, act)
    local rig, sign, shown = self.pose, arm.sign, arm.shown
    local free = 1 - (sign == 1 and hold.amount or hold.tablet)
    local carry = act.load * free
    arm.padded = arm.fist and act.load < 0.16 and not hold:occupied(sign)
    swing(self, arm, now, frame)
    frame.idle:reach(arm, mix)
    if frame.settled then frame.settled:reach(arm.name, shown) end
    local coat = self.fastening
    if coat then
        local goal = middle(coat.goals[arm.name], coat.amount, coat.amount)
        mix(shown, goal, Hands.grip, coat.reach * free * (1 - act.load))
    end
    if self.armed then self.armed:reach(arm, mix, free * (1 - act.load)) end
    if carry > 0 then mix(shown, embrace(self, act.width), Hands.grip, carry) end
    local base = shown.raise
    Path.apply(self.keys, arm, act, frame, free)
    if self.gear then self.gear:reach(arm, mix, now, frame, free * (1 - act.load)) end
    if self.meal then self.meal:reach(arm, mix, free * (1 - act.load)) end
    if self.handover then self.handover:reach(arm, mix, free * (1 - act.load)) end
    if self.shackled then self.shackled:reach(arm, mix, 1) end
    local raise = base + (shown.raise - base) * free
    rig:rotate(arm.clavicle, 0, sign * shown.forward * free, sign * raise)
    for i = 1, 3 do
        local pitch, yaw, roll = Rotation.angles(shown[i])
        rig:rotate(arm.joints[i], hold:arm(sign, i, pitch, sign * yaw, sign * roll))
    end
    hold:shape(sign, shown.shape, frame.breath)
    Hands.apply(rig, arm.name, sign, arm.padded and Hands.fist or shown.shape)
end

-- Counter the slouch before blending gestures and let the fingers hang beyond raised knees.
function Gesture:apply(now, frame, act, hold)
    local support = frame.lapRest
    if support then
        local lift = max(0, support.pitch + 0.42 * now.slouch - 0.038 * frame.breath)
        local bend = max(0, lift + (frame.lap or 0) - 0.24)
        support[1], support[2], support[3] = lift - 0.33 * bend, 0.75 * bend, -1.2 * bend
    end
    pose(self, self.left, now, frame, act, hold)
    pose(self, self.right, now, frame, act, hold)
end

return Gesture
