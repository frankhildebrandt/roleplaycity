-- Brings one hand to the place where two people meet to hand something over and back again, on top of the ordinary pose.
-- The trunk only helps as far as the arm is too short.
local Bags = require("games.linden.gear.bags")
local Frame = require("games.linden.character.animation.settled.frame")
local Goods = require("games.linden.gear.goods")
local Hands = require("games.linden.character.animation.hands")
local Limb = require("games.linden.character.animation.limb")
local Meeting = require("games.linden.handover.meeting")
local Rotation = require("games.linden.character.animation.rotation")
local ease = require("games.linden.ease")
local Motion = {}
Motion.__index = Motion
local sin, cos, min, max, atan, sqrt = math.sin, math.cos, math.min, math.max, math.atan2, math.sqrt
-- Seconds to the other hand and back. Both fit around the contact of the service.
local rise, sink = 0.82, 0.92
-- How each grip meets the other hand. The palm looks up (1), down (-1) or to the middle (0) as somebody gives and takes.
-- "palm" leads from the wrist to the held point and "short" is the distance both hands keep from the meeting place, in
-- metres. A weapon lies across the open hand and a bag hangs between two fists.
local grips = {
    hang = {give = -1, take = 1, palm = 0.030, short = 0.020}, club = {give = 1, take = -1, palm = 0.030, short = 0.030},
    palm = {give = 1, take = 1, palm = 0.014, short = 0.045}, tray = {give = 1, take = 1, palm = 0.014, short = 0.100},
    upright = {give = 0, take = 0, palm = 0.012, short = 0.005},
}
-- How far the trunk bends and turns in radians at most, and the way this brings the shoulder along in metres per radian.
local bow, twist, gain = 0.85, 0.60, 0.40
local straight = 0.97
-- Standing people also push the hips ahead over their feet and sink a little, both in metres for a leg of 0.88 m.
local push, drop = 0.17, 0.03
-- On a seat the hand first rises beside the body, to the outside and ahead in metres, so that it comes over a table. The
-- shares of the way out end and start here.
local aside, before, lifted, leaving = 0.34, 0.20, 0.55, 0.30

local function blank()
    return {Rotation.new(), Rotation.new(), Rotation.new(), forward = 0.10, raise = 0}
end

local function side(pose, name, sign)
    local joint = "upperarm_" .. name
    return {name = name, sign = sign, joint = joint, pose:pivot(joint)}
end

-- "arm" and "gear" are the measured right arm and the grips of the figure.
function Motion.new(pose, gear, arm)
    local hand, wx, wy, wz = gear.keys.hand, pose:pivot("hand_r")
    local along = Limb.dot(hand.x - wx, hand.y - wy, hand.z - wz, unpack(hand.knuckles))
    return setmetatable({
        pose = pose, gear = gear, arm = arm, along = along, left = side(pose, "l", -1), right = side(pose, "r", 1),
        chest = Frame.new(), key = blank(), shape = {}, hang = Rotation.new(), goal = {0, 0, 0},
        phase = 0, near = 0, pitch = 0, roll = 0, x = 0, y = 0, z = 0,
    }, Motion)
end

-- Remember what stays the same until the hands are back.
local function begin(self, state)
    local good = state.passGood or "bundle"
    self.peer, self.side = state.passPeer, state.passLeft and self.left or self.right
    self.grip = Bags[good] and grips.hang or grips[Goods(good).grip]
    self.palm = self.grip.palm + (self.grip == grips.upright and Goods(good).round or 0)
    self.up = state.pass == 1 and self.grip.give or self.grip.take
    self.own, self.others = Meeting.height(state), nil
end

-- Reach out until the hands have met and then go back, also after a handover that breaks off. Costs nothing without one.
function Motion:update(state, dt)
    local out = state.pass and not state.passed
    if not state.pass and self.phase == 0 then self.peer = nil return end
    if state.pass and state.passPeer ~= self.peer then begin(self, state) end
    self.phase = out and min(1, self.phase + dt / rise) or max(0, self.phase - dt / sink)
    self.near = ease(state.sitting and self.phase / lifted or self.phase)
end

-- How far one hand has left its ordinary place, from 0 to 1.
function Motion:at(sign)
    return self.side and sign == self.side.sign and self.near or 0
end

-- Find the meeting place to the right of this figure, above its root and behind it, in metres of an unscaled body.
-- After the end it stays where it was.
local function aim(self, player, actors, world, figure)
    if not player.state.pass then return end
    local other, x, y, z = actors and actors[self.peer], nil, nil, nil
    if other then
        self.others = self.others or Meeting.height(other.state)
        x, y, z = Meeting.place(player, other, self.own, self.others, world)
    else
        x, y, z = Meeting.alone(player, self.own, world)
    end
    local ground, scale = figure.root.ground + (player.lift or player.state.lift or 0), figure.scale
    local c, s, dx, dz = cos(figure.yaw), sin(figure.yaw), x - figure.x, z - figure.z
    local goal = self.goal
    goal[1], goal[2], goal[3] = (dx * c - dz * s) / scale, (y - ground - figure.offset) / scale, (dx * s + dz * c) / scale
end

-- Where the hand is heading at this moment.
local function follow(self, sitting)
    local goal, share = self.goal, sitting and ease((self.phase - leaving) / (1 - leaving)) or 1
    local x, z = self.side.sign * aside, -before
    self.x, self.y, self.z = x + (goal[1] - x) * share, goal[2], z + (goal[3] - z) * share
end

-- The way from the shoulder to the meeting place.
local function way(self)
    local x, y, z = self.pose:point(self.side.joint, self.side[1], self.side[2], self.side[3])
    return self.x - x, self.y - y, self.z - z
end

-- Carry the hips towards the other one while both soles stay in place. The camera does not move with them.
local function press(self, figure, share)
    local size, back = figure.gait.scale * figure.scale, -push * share
    figure:crouch(drop * share, back)
    figure:stray(0, -back * size)
    self.y, self.z = self.y + drop * share * figure.gait.scale, self.z - back * figure.gait.scale
end

-- Bend towards the other one as far as the arm is too short and keep looking up. Run this before the arms.
function Motion:lean(player, actors, world, figure)
    if self.phase == 0 then return end
    aim(self, player, actors, world, figure)
    follow(self, player.state.sitting)
    local dx, dy, dz = way(self)
    local arm, pose, sitting = self.arm, self.pose, player.state.sitting
    local missing = sqrt(dx * dx + dy * dy + dz * dz) - straight * (arm.upper + arm.lower) - self.along - self.grip.short
    local need, side = max(0, missing), atan(self.x, -self.z)
    if need > 0 and not sitting then
        local share = min(1, 0.7 * need / push) * max(0, cos(side))
        press(self, figure, share * self.near)
        need = need - 0.8 * push * share
    end
    need = need / gain
    self.key.forward = 0.10 + 0.25 * min(1, need)
    local bend, turn = min(bow, need) * self.near, (self.side.sign * min(twist, need) - 0.3 * side) * self.near
    local pitch, roll = -bend * cos(side), -bend * sin(side)
    self.pitch, self.roll = pitch, roll
    pose:turn("spine_01", 0.45 * pitch, 0.30 * turn, 0.45 * roll)
    pose:turn("spine_02", 0.25 * pitch, 0.30 * turn, 0.25 * roll)
    pose:turn("spine_03", 0.30 * pitch, 0.40 * turn, 0.30 * roll)
    pose:turn("neck_01", -0.40 * pitch, -0.45 * turn, -0.40 * roll)
    pose:turn("head", -0.40 * pitch, -0.50 * turn, -0.40 * roll)
end

-- Carry a direction into the bind pose of the right arm.
local function inwards(chest, sign, x, y, z)
    x, y, z = chest:back(x, y, z)
    return sign * x, y, z
end

-- Where the palm looks: straight up or down, or to the middle and a little up.
local function across(fx, fy, fz, sign, up)
    if up ~= 0 then return Limb.across(0, up, 0, fx, fy, fz) end
    return Limb.across(sign * fz, 0.35, -sign * fx, fx, fy, fz)
end

-- Turn the arm so that the held point comes to rest just before the meeting place.
local function touch(self)
    local sign, chest, grip = self.side.sign, self.chest:read(self.pose, "spine_03"), self.grip
    local dx, dy, dz = way(self)
    local fx, fy, fz = Limb.unit(dx, (self.up == 0 and 0.6 or 0.1) * dy, dz)
    local nx, ny, nz = across(fx, fy, fz, sign, self.up)
    local ahead, reach = grip.short / max(0.01, sqrt(dx * dx + dz * dz)), self.along
    local x, y, z = chest:rest(self.x - dx * ahead - fx * reach - nx * self.palm, self.y - fy * reach - ny * self.palm,
                               self.z - dz * ahead - fz * reach - nz * self.palm)
    fx, fy, fz = inwards(chest, sign, fx, fy, fz)
    nx, ny, nz = inwards(chest, sign, nx, ny, nz)
    local ex, ey, ez = inwards(chest, sign, 0.45 * sign, -1, 0.25)
    return self.arm:solve(self.key, sign * x, y, z, fx, fy, fz, nx, ny, nz, ex, ey, ez)
end

-- Open the hand as far as it is empty.
local function shape(self)
    local hand, now = self.gear[self.side.sign == 1 and "right" or "left"], self.shape
    for i = 1, 9 do now[i] = Hands.soft[i] + ((hand.shape or Hands.soft)[i] - Hands.soft[i]) * hand.amount end
    return now
end

-- Take the arm of the handover from its ordinary pose to the meeting place. The other one keeps hanging straight down
-- from the bent trunk.
function Motion:reach(arm, mix, free)
    if self.phase == 0 then return end
    if arm.sign ~= self.side.sign then
        Rotation.multiply(arm.shown[1], Rotation.euler(self.hang, -self.pitch, 0, -arm.sign * self.roll), arm.shown[1])
        return
    end
    mix(arm.shown, touch(self), shape(self), self.near * free)
end

return Motion
