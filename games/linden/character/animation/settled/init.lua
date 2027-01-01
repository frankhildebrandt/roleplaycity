local Frame = require("games.linden.character.animation.settled.frame")
local Hand = require("games.linden.character.animation.settled.hand")
local Leg = require("games.linden.character.animation.settled.leg")
local Settled = {}
Settled.__index = Settled
local min, max = math.min, math.max

-- What the trunk of a pose adds to the ordinary animation, each with pitch, yaw and roll. The hips also move, in metres
-- to the right, up and back. All of it blends as plain numbers, so a body always rolls over its back or its front.
local joints = {"pelvis", "spine_01", "spine_03", "neck_01", "head"}
-- Share of a change at which each part starts and ends. Hands leave first and arrive last, feet follow one another.
local hips, trunk, feet, hands =
    {0.05, 0.72}, {0, 0.78}, {{0.06, 0.66}, {0.24, 0.86}}, {l = {0, 0.88}, r = {0.10, 1}}
-- A body that rolls over takes its arms along and lays them down last.
local lastly = {l = {0.34, 0.95}, r = {0.40, 1}}

local function ease(t, window)
    t = min(1, max(0, (t - window[1]) / (window[2] - window[1])))
    return t * t * (3 - 2 * t)
end

local function share(t, window)
    return min(1, max(0, (t - window[1]) / (window[2] - window[1])))
end

local function zeros()
    local result = {}
    for i = 1, 3 * (#joints + 1) + 2 do result[i] = 0 end
    return result
end

-- Carry every pose of a seat or a bed on the skeleton of a motion. "poses" builds a pose from the description that "fit"
-- gives of the furniture, see seats.lua, beds.lua and fit.lua. A change takes "pace" seconds, getting up "leave". The
-- arms of a body that rolls over come "late".
function Settled.new(motion, poses, fit, pace, leave, late)
    local pose, feet, arm = motion.pose, motion.gait.feet, motion.arms.keys.arm
    return setmetatable({
        pose = pose, poses = poses, fit = fit, pace = pace, leave = leave, windows = late and lastly or hands,
        time = 1, weight = 0, held = 0, active = false,
        trunk = zeros(), from = zeros(), goal = zeros(), nothing = zeros(),
        legs = {Leg.new(pose, "l", -1, feet[1]), Leg.new(pose, "r", 1, feet[2])},
        hands = {l = Hand.new(pose, arm, "l", -1), r = Hand.new(pose, arm, "r", 1)},
        frame = Frame.new(), pelvis = Frame.new(), chest = Frame.new(),
        origin = {x = 0, y = 0, z = 0, roll = 0}, plain = {x = 0, y = 0, z = 0, roll = 0},
    }, Settled)
end

-- Write the trunk of a pose as one row of numbers.
local function flatten(row, plan)
    for i = 1, 3 do row[i] = plan.hips and plan.hips[i] or 0 end
    for k, joint in ipairs(joints) do
        for i = 1, 3 do row[3 * k + i] = plan[joint] and plan[joint][i] or 0 end
    end
    row[#row - 1], row[#row] = plan.level or 0, plan.lift or 0
end

local function change(self, id, motion, support)
    self.fresh, self.changed, self.held = not self.active, true, self.weight
    self.id, self.plan, self.time = id, id and self.poses[id](self.fit(motion, support)), 0
    for i, value in ipairs(self.trunk) do self.from[i] = value end
    if self.plan then flatten(self.goal, self.plan) end
end

-- Blend the numbers of the trunk.
local function blend(self)
    local now, from, goal = self.trunk, self.from, self.plan and self.goal or self.nothing
    local slide, turn = ease(self.time, hips), ease(self.time, trunk)
    for i = 1, #now do now[i] = from[i] + (goal[i] - from[i]) * (i <= 6 and slide or turn) end
end

-- Advance the clock and head for another pose, or for the ordinary animation without one. Returns whether anything
-- differs from the ordinary animation. Whoever still rests takes the time for a change, others are already getting up.
function Settled:update(id, dt, motion, support, resting)
    if id ~= self.id then change(self, id, motion, support) end
    self.time = dt >= 0.25 and 1 or min(1, self.time + dt / (resting and self.pace or self.leave))
    self.active = id ~= nil or self.time < 1
    self.weight = self.active and self.held + ((id and 1 or 0) - self.held) * ease(self.time, trunk) or 0
    blend(self)
    return self.active
end

-- Freeze what is on display. A figure that leaves the ordinary animation starts from that.
local function freeze(self)
    for _, leg in ipairs(self.legs) do
        if self.fresh then leg:read(self.frame, leg.now) end
        leg:keep(self.fresh and self.plain or self.origin)
    end
    if not self.fresh then
        for _, hand in pairs(self.hands) do hand:keep() end
    end
    self.changed = false
end

-- Move the hips and turn the trunk of the ordinary animation.
local function lean(self)
    local now, origin, base = self.trunk, self.origin, self.plain.y
    for k, joint in ipairs(joints) do
        self.pose:turn(joint, now[3 * k + 1], now[3 * k + 2], now[3 * k + 3])
    end
    origin.x, origin.y, origin.z, origin.roll = now[1], base + now[2], now[3], now[6]
end

-- Bring the feet to their places below the moved hips.
local function step(self, i)
    local leg, plan, origin, plain = self.legs[i], self.plan, self.origin, self.plain
    local goal = plan and plan.legs[i]
    if goal then
        leg:aim(goal, origin, self.frame)
    else
        local place = leg.goal
        place[1], place[2], place[3] = place[1] - origin.x, place[2] + plain.y - origin.y, place[3] - origin.z
    end
    leg:move(origin, plan and self.goal[6] or 0, share(self.time, feet[i]), goal and goal.toes or 0)
    leg:solve(self.pelvis)
end

-- Pose trunk and legs on top of the ordinary animation. "base" is the height of the root above the floor below a seat or
-- above a mattress, in metres of an unscaled body. Returns how far the root moves to the right, up and back.
function Settled:apply(base)
    self.plain.y = base
    if self.changed then freeze(self) end
    if not self.plan then
        for _, leg in ipairs(self.legs) do leg:read(self.frame, leg.goal) end
    end
    lean(self)
    self.pelvis:read(self.pose, "pelvis")
    step(self, self.plan and self.plan.first or 1)
    step(self, 3 - (self.plan and self.plan.first or 1))
    self.chest:read(self.pose, "spine_03")
    return self.trunk[1], self.trunk[2], self.trunk[3]
end

-- How far the chest leans back against the ordinary animation, in radians, and forward below zero.
function Settled:lean()
    return self.trunk[4] + self.trunk[7] + self.trunk[10]
end

-- The share that a held good has to move up, clear of the legs.
function Settled:lift()
    return self.trunk[#self.trunk]
end

-- How far the chest bends forward beyond a comfortable look at the hands.
function Settled:bend()
    return max(0, -0.48 - self:lean())
end

-- Lay a hand where the pose wants it. "shown" is the arm of the ordinary animation and takes the result.
function Settled:reach(name, shown)
    local goal = self.plan and self.plan.hands[name]
    self.hands[name]:reach(shown, goal, self.fresh and self.time < 1, ease(self.time, self.windows[name]),
                           self.origin, self.chest, self.frame)
end

-- Pose a lying body, whose ordinary arms are already on the skeleton. A hand that holds something keeps it.
function Settled:lie(motion)
    local pose, hold = self.pose, motion.hold
    local _, hip = pose:pivot("pelvis")
    local x, y, z = self:apply((motion.body == 1 and 0.115 or 0.125) - hip)
    for side, name in ipairs({"l", "r"}) do
        local hand, arm = self.hands[name], motion.arms[side == 1 and "left" or "right"].shown
        local shown = hand:read(arm)
        self:reach(name, shown)
        hand:write(shown, arm.shape, 1 - (side == 2 and hold.amount or hold.tablet))
    end
    return x, y, z
end

return Settled
