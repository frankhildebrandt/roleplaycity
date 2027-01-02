-- Lets each arm of a figure hold something on its own and swing it with the stride.
local Arm = require("games.linden.character.animation.arm")
local Bags = require("games.linden.gear.bags")
local Goods = require("games.linden.gear.goods")
local Grasp = require("games.linden.combat.grasp")
local Pendulum = require("games.linden.gear.pendulum")
local Rotation = require("games.linden.character.animation.rotation")
local Slots = require("games.linden.gear.slots")
local Hold = {}
Hold.__index = Hold
local sin, cos, max, min = math.sin, math.cos, math.max, math.min

-- A loaded arm hangs almost straight, 12 degrees short of stretched, and a little away from the body. The suitcase
-- takes of the CMU library keep its swing at about 8 degrees to either side, half of what an empty arm does.
local chord, outwards, swing = 0.527, 0.12, 0.21
local share = {heavy = 0.42, light = 0.62}
-- On stairs the arm bends to this length and a stiff handle tilts with the flight, both to keep a load off the treads.
-- Both reach their full measure at the gradient of a steep house stair.
local bent, steep, tilt = 0.34, 0.55, 0.65
-- How far the forearm follows the stride and opens beside a second good, in radians.
local sway, apart = 0.10, 0.32
local shapes = {
    hang = {1.18, 1.24, 1.28, 1.32, -0.03, 0.10, 0.12, 0.36, 0.95},
    tray = {0.10, 0.12, 0.14, 0.16, -0.16, 0.08, -0.16, 0.10, 0.10},
    palm = {0.10, 0.12, 0.14, 0.16, -0.16, 0.08, -0.16, 0.10, 0.10},
    club = {1.12, 1.18, 1.22, 1.26, -0.03, 0.10, 0.12, 0.36, 0.95},
}
-- Standing people keep the upper arm at their side and a glass or a cup in front of the belly, about a hand's breadth
-- away. The forearm crosses towards the middle. "belly" moves the hand in front of a round one, "up" clear of a raised
-- leg, both in metres.
local function upright(belly, up)
    return {"upperarm_r", -0.055, up - 0.275, 0.205 + belly, fingers = {-0.62, 0.10, 0.75}, palm = {-0.75, 0, -0.62},
            elbow = {0.40, -1, -0.40}}
end
local function palm(belly, up)
    return {"upperarm_r", -0.040, up - 0.285, 0.190 + belly, fingers = {-0.55, 0.06, 0.80}, palm = {0, 1, 0},
            elbow = {0.45, -1, -0.40}}
end
-- A pizza box needs more room between itself and the body.
local function tray(_, up)
    return {"upperarm_r", 0.040, up - 0.255, 0.285, fingers = {-0.22, 0.04, 1}, palm = {0, 1, 0}, elbow = {0.45, -1, -0.45}}
end
local round, high = 0.18, 0.09
-- Grips that leave the arm to its ordinary swing.
local loose = {club = true, finger = true}
local cache = {}

local function hang(pitch, chord)
    local down = cos(pitch) * cos(outwards)
    return {"upperarm_r", chord * sin(outwards), -chord * down, chord * sin(pitch) + 0.012,
            fingers = {sin(outwards) * 0.4, -down, sin(pitch) + 0.06}, palm = {-1, -0.05, 0.05}, elbow = {0.35, 0, -1}}
end

-- Solve all poses once per rig.
local function keys(pose, body)
    if not cache[body] then
        local arm = Arm.new(pose)
        local function reach(goal)
            return {arm:reach(goal(0, 0)), arm:reach(goal(round, 0)), arm:reach(goal(0, high))}
        end
        cache[body] = {hang = {arm:reach(hang(-swing, chord)), arm:reach(hang(swing, chord))},
                       raised = arm:reach(hang(0, bent)), upright = reach(upright), palm = reach(palm),
                       tray = reach(tray), hand = Grasp.measure(pose, arm)}
    end
    return cache[body]
end

-- Curl the fingers as far as the girth of the held thing allows.
local function around(radius)
    local open = min(1, radius / 0.045)
    return {1.30 - 0.66 * open, 1.34 - 0.68 * open, 1.36 - 0.68 * open, 1.36 - 0.66 * open, -0.04, 0.10, 0.10, 0.16,
            0.70 - 0.36 * open}
end

local function side()
    return {amount = 0, rest = 0, lift = 0, pendulum = Pendulum.new(),
            key = {Rotation.new(), Rotation.new(), Rotation.new()}}
end

-- "belly" is the extra reach of a round belly in metres.
function Hold.new(pose, body, belly)
    local shoulder = pose:pivot("upperarm_r")
    return setmetatable({pose = pose, keys = keys(pose, body), left = side(), right = side(), turn = Rotation.new(),
                         skirt = 0, shoulder = shoulder, belly = (belly or 0) / round, x = 0, z = 0, side = shoulder + chord * sin(outwards)}, Hold)
end

local function take(hand, id)
    hand.id, hand.bag, hand.good = id, Bags[id], not Bags[id] and Goods(id) or nil
    hand.grip = hand.bag and "hang" or hand.good.grip
    hand.shape = hand.good and hand.good.shape or shapes[hand.grip] or around(hand.good.round)
    hand.pendulum:settle()
end

-- Close or open each hand within a quarter of a second. The thing itself appears with the first frame.
function Hold:update(state, raised, dt)
    for _, name in ipairs({"left", "right"}) do
        local hand, id = self[name], Slots.held(state, name, raised)
        hand.shown = id ~= nil
        if id and id ~= hand.id then take(hand, id) end
        local target = id and 1 or 0
        local step = dt >= 0.25 and 1 or dt / 0.26
        hand.amount = target > hand.amount and min(target, hand.amount + step) or max(target, hand.amount - step)
    end
end

-- Follow the gradient of the ground along the line of travel. It stays while the figure stands and turns.
function Hold:climb(root, dt)
    local move, c, s = root.shift, root.cos, root.sin
    local way = move.x^2 + move.z^2
    if way < (0.2 * min(dt, 0.1))^2 then return end
    local slope = max(-1, min(1, move.y / math.sqrt(way))) / math.sqrt(way)
    local follow = 1 - math.exp(-8 * dt)
    self.x = self.x + ((move.x * c + move.z * s) * slope - self.x) * follow
    self.z = self.z + ((move.z * c - move.x * s) * slope - self.z) * follow
    local size = min(1, math.sqrt(self.x^2 + self.z^2) / steep)
    for _, name in ipairs({"left", "right"}) do
        local bag = self[name].bag
        self[name].lift = bag and size * max(0, min(1, (bag.fall + bag.stand[1] - 0.25) / 0.35)) or 0
    end
end

local function copy(to, from)
    for i = 1, 3 do
        for k = 1, 4 do to[i][k] = from[i][k] end
    end
    to.forward, to.raise = from.forward, from.raise
    return to
end

-- How far the knee and the calf of a dancer stand out beside the middle of the body, seen from the shoulder.
local function stance(self, arm)
    local pose, sign, calf, foot = self.pose, arm.sign, "calf_" .. arm.name, "foot_" .. arm.name
    local knee, ankle = sign * pose:point(calf, pose:pivot(calf)), sign * pose:point(foot, pose:pivot(foot))
    local shoulder = sign * pose:point(arm.joints[1], pose:pivot(arm.joints[1]))
    return max(knee, (knee + ankle) / 2) + 0.11 - shoulder + self.shoulder
end

-- Move the arm away from the leg for a wide coat, a skirt or a dance and for a thick load. What the arm does not clear leans the
-- load outwards against the cloth, which "hand.rest" keeps as a gradient.
local function room(self, hand, arm, frame)
    local half = hand.bag.deep * (hand.bag.scale or 1) / 2
    local open = (frame.clearance or 0) + max(0, half - 0.045) / 0.60
    local reach = frame.dancing and max(self.skirt, stance(self, arm)) or self.skirt
    local short = max(0, reach + half - self.side - open * 0.60)
    local more = min(0.16, short / 0.60)
    hand.rest = min(0.55, (short - more * 0.60) / (1.25 * hand.bag.fall))
    return min(0.50, open + more)
end

-- Swing a hanging load with the stride.
local function hanging(self, hand, arm, now, frame)
    local key, pair = copy(hand.key, self.keys.hang[1]), self.keys.hang
    local wave = arm.wave * now.swing * (hand.bag.light and share.light or share.heavy) / swing
    local place = 0.5 + 0.5 * max(-1, min(1, wave))
    for i = 1, 3 do
        Rotation.mix(key[i], pair[2][i], place)
        Rotation.mix(key[i], self.keys.raised[i], hand.lift)
    end
    Rotation.multiply(key[1], Rotation.around(self.turn, 0, 0, 1, room(self, hand, arm, frame)), key[1])
    return key
end

-- Hold a good in front of the body. The forearm gives way a little with every step and opens for a second good. Below
-- somebody who leans on a seat the arm swings back at the shoulder, so the good stays level.
local function carrying(self, hand, arm, now, frame)
    local key, pair = copy(hand.key, self.keys[hand.grip][1]), self.keys[hand.grip]
    local lift, lean = 0, 0
    if frame.settled then lift, lean = frame.settled:lift(), frame.settled:lean() end
    for i = 1, 3 do Rotation.mix(Rotation.mix(key[i], pair[2][i], self.belly), pair[3][i], lift) end
    local other = self[arm.sign == 1 and "left" or "right"]
    local open = other.good and hand.grip ~= "tray" and other.amount * apart or 0
    Rotation.multiply(key[1], Rotation.around(self.turn, 0, 1, 0, -open), key[1])
    Rotation.multiply(key[1], Rotation.around(self.turn, 1, 0, 0, sway * arm.wave * now.swing - lean), key[1])
    return key
end

-- Hold on through walking and through the gestures of the other arm. "free" fades out below a device.
function Hold:reach(arm, mix, now, frame, free)
    local hand = self[arm.sign == 1 and "right" or "left"]
    local t = hand.amount
    local weight = t * t * (3 - 2 * t) * free
    if weight == 0 then return end
    local key = arm.shown
    if hand.grip == "hang" then key = hanging(self, hand, arm, now, frame)
    elseif not (loose[hand.grip] or hand.good.loose) then key = carrying(self, hand, arm, now, frame) end
    mix(arm.shown, key, hand.shape, weight)
end

-- Return the middle of the closed hand in the pose of this frame and its axes towards thumb, knuckles and palm.
function Hold:hand(sign)
    local hand = self.keys.hand
    return sign * hand.x, hand.y, hand.z
end

-- Let hanging things follow their hand once the figure has its final place in this frame. The fist holds a stiff
-- handle back from nodding along the way. Sideways the load swings freely until it touches the leg or the skirt.
function Hold:follow(motion, dt)
    local c, s, scale = cos(motion.yaw), sin(motion.yaw), motion.scale
    for sign = -1, 1, 2 do
        local hand = self[sign == 1 and "right" or "left"]
        if hand.shown and hand.bag then
            local x, _, z = self.pose:point(sign == 1 and "hand_r" or "hand_l", self:hand(sign))
            local swing = hand.pendulum
            swing:follow(motion.x + (x*c + z*s) * scale, motion.z + (z*c - x*s) * scale, hand.bag.fall, dt)
            local out = max(hand.rest - 0.05, sign * (swing.x * c - swing.z * s) + hand.rest)
            local back = hand.bag.loose * (swing.x * s + swing.z * c)
            back = back + hand.lift * (1 - hand.bag.loose) * tilt * max(-steep, min(steep, self.x * s + self.z * c))
            hand.x, hand.z = sign * out * c + back * s, back * c - sign * out * s
        end
    end
end

return Hold
