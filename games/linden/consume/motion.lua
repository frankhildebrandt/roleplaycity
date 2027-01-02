-- Brings what somebody eats, drinks or smokes from the hand to the mouth and back again, on top of the ordinary grip.
local Frame = require("games.linden.character.animation.settled.frame")
local Goods = require("games.linden.gear.goods")
local Limb = require("games.linden.character.animation.limb")
local Poses = require("games.linden.consume.poses")
local Rotation = require("games.linden.character.animation.rotation")
local Servings = require("games.linden.consume.servings")
local clock = require("games.linden.consume.clock")
local ease = require("games.linden.ease")
local kinds = require("games.linden.consume.kinds")
local Motion = {}
Motion.__index = Motion
local sin, cos, min, max = math.sin, math.cos, math.min, math.max
-- Middle of the closed lips of each rig in the bind pose, in metres.
local mouths = {{0, 1.626, -0.163}, {0, 1.523, -0.150}}
local fade, lag = 0.35, 1.6

local function blank()
    return {Rotation.new(), Rotation.new(), Rotation.new(), forward = 0, raise = 0}
end

-- The held point seen from the wrist along the knuckles, the palm and the thumb. A cigarette sits between two fingers.
local function grips(pose, hand)
    local wx, wy, wz = pose:pivot("hand_r")
    local ax, ay, az = pose:pivot("index_02_r")
    local bx, by, bz = pose:pivot("middle_02_r")
    local function along(axis, x, y, z) return axis[1] * (x - wx) + axis[2] * (y - wy) + axis[3] * (z - wz) end
    local x, y, z = (ax + bx) / 2, (ay + by) / 2, (az + bz) / 2
    return {along(hand.knuckles, hand.x, hand.y, hand.z), 0.012, 0},
           {along(hand.knuckles, x, y, z), along(hand.palm, x, y, z), along(hand.thumb, x, y, z), x = x, y = y, z = z}
end

function Motion.new(pose, body, gear, arm)
    local fist, fingers = grips(pose, gear.keys.hand)
    return setmetatable({pose = pose, gear = gear, arm = arm, mouth = mouths[body], fist = fist, fingers = fingers,
                         head = Frame.new(), chest = Frame.new(), key = blank(), age = 0, amount = 0, near = 0, left = 1, before = 1,
                         drained = 0, time = 0, jaw = 0, still = 0}, Motion)
end

-- Run on between the full seconds of the server and only make up for what has gone astray.
local function follow(self, state, dt)
    local known = state.consumeAge
    if state.consume ~= self.id or (state.consumeLeft == true) ~= (self.sign == -1) or math.abs(known + 0.5 - self.age) > lag then
        self.id, self.sign, self.age = state.consume, state.consumeLeft and -1 or 1, known
        self.meal, self.serving = kinds(self.id), Servings.of(self.id)
        self.good = Goods(self.serving.hand)
        self.style = Poses[self.meal.kind.name]
        return
    end
    self.age = max(known, min(known + 1.2, self.age + min(dt, 0.25)))
end

local function jaw(self, dt)
    local kind, style, u = self.meal.kind, self.style, self.time
    local open = ease(u / kind.rise - 0.35) * (1 - ease((u - kind.rise) / (0.6 * kind.stay)))
    local chews = style.chew and u > kind.rise + 0.7 * kind.stay and u < kind.cycle - 0.15
    return max(style.open * open, chews and style.chew * (0.5 - 0.5 * cos(10.5 * u)) or 0) * self.amount
end

function Motion:update(state, dt)
    local target = state.consume and 1 or 0
    if target == 0 and self.amount == 0 then self.id = nil return end
    if state.consume then
        follow(self, state, dt)
        self.near, self.before, self.drained, self.time, self.taken = clock(self.meal, self.age)
        self.left = self.before - (self.taken and 1 / self.meal.times or 0)
    end
    local step = dt >= 0.25 and 1 or dt / fade
    self.amount = target > self.amount and min(target, self.amount + step) or max(target, self.amount - step)
    self.weight = ease(self.amount)
    self.jaw, self.still = jaw(self, dt), 0.85 * self.near * self.weight
end

-- Whether smoke leaves the lips, shortly after the hand has gone down again.
function Motion:exhales()
    if self.amount < 1 or self.meal.kind.name ~= "smoke" then return false end
    local after = self.time - self.meal.kind.rise - self.meal.kind.stay
    return after > 0.5 and after < 1.9
end

-- Whether an arm is at work.
function Motion:uses(sign)
    return self.amount > 0 and (sign == self.sign or self.serving.other ~= nil)
end

-- Lean the head back to drink and forward to a bite. Run this before the arms, which follow the lips.
function Motion:nod()
    if self.amount == 0 then return end
    local back = self.style.back
    local pitch = (back[1] + (back[2] - back[1]) * self.drained) * self.near * self.weight
    self.pose:turn("neck_01", 0.4 * pitch, 0, 0)
    self.pose:turn("head", 0.6 * pitch, 0, 0)
end

-- Turn the arm so that the thing touches a point of the displayed figure. "frame" carries the directions of the style.
local function touch(self, x, y, z, frame, tilt, style)
    local sign, chest, serving, good = self.sign, self.chest, self.serving, self.good
    local function inwards(dx, dy, dz)
        dx, dy, dz = chest:back(frame:turn(sign * dx, dy, dz))
        return Limb.unit(sign * dx, dy, dz)
    end
    local s, c, u, v = sin(tilt), cos(tilt), sin(style.aside), cos(style.aside)
    local ax, ay, az = inwards(-u * s, c, v * s)
    local rx, ry, rz = inwards(-u * c, -s, v * c)
    local lead = style.lead
    local fx, fy, fz = inwards(lead[1], lead[2], lead[3])
    fx, fy, fz = Limb.across(fx, fy, fz, ax, ay, az)
    local nx, ny, nz = Limb.cross(ax, ay, az, fx, fy, fz)
    local tx, ty, tz, grip, round = ax, ay, az, self.fist, good.round
    if good.grip == "finger" then
        nx, ny, nz, grip, round = ax, ay, az, self.fingers, 0
        tx, ty, tz = Limb.cross(fx, fy, fz, nx, ny, nz)
    end
    x, y, z = chest:rest(x, y, z)
    local reach = serving.rest and serving.rest + (serving.reach - serving.rest) * self.before or serving.reach
    local side, palm = (serving.aside or 0) * sign, grip[2] + round
    local function wrist(at, a, r, n, f, t)
        return at - a * reach - r * serving.rim - n * (side + palm) - f * grip[1] - t * grip[3]
    end
    local key, elbow = self.key, style.elbow
    key.forward, key.raise = 0.10, 0.05
    self.arm:solve(key, wrist(sign * x, ax, rx, nx, fx, tx), wrist(y, ay, ry, ny, fy, ty), wrist(z, az, rz, nz, fz, tz),
                   fx, fy, fz, nx, ny, nz, inwards(elbow[1], elbow[2], elbow[3]))
    return key
end

-- The place above the hand that holds the bowl or the box.
local function dish(self)
    local joint = self.sign == 1 and "hand_l" or "hand_r"
    local x, y, z = self.pose:point(joint, self.gear:hand(-self.sign))
    return x, y + self.serving.above, z
end

-- Where salve and plasters go: along the other arm between two joints.
local function skin(self)
    local side = self.sign == 1 and "_l" or "_r"
    local pose = self.pose
    local place = self.style.skin
    local from, to = place.from .. side, place.to .. side
    local ax, ay, az = pose:point(from, pose:pivot(from))
    local bx, by, bz = pose:point(to, pose:pivot(to))
    local share = place.share + place.stroke * sin(5.2 * self.time)
    return ax + (bx - ax) * share, ay + (by - ay) * share + place.above, az + (bz - az) * share - place.before
end

-- Take the arm of the hand that is at work from its dish, or from the ordinary grip, to the mouth.
function Motion:reach(arm, mix, free)
    if self.amount == 0 or arm.sign ~= self.sign or not self.gear[arm.name == "r" and "right" or "left"].good then return end
    local style, weight = self.style, self.weight * free
    local chest = self.chest:read(self.pose, "spine_03")
    if style.low then
        local x, y, z = dish(self)
        mix(arm.shown, touch(self, x, y, z, chest, self.serving.dip or style.low.tilt, style.low), arm.shown.shape, weight)
    end
    if self.near == 0 then return end
    local tilt = style.tilt[1] + (style.tilt[2] - style.tilt[1]) * self.drained
    if style.skin then
        local x, y, z = skin(self)
        mix(arm.shown, touch(self, x, y, z, chest, tilt, style), arm.shown.shape, self.near * weight)
        return
    end
    local head, mouth = self.head:read(self.pose, "head"), self.mouth
    local x, y, z = self.pose:point("head", mouth[1], mouth[2], mouth[3])
    mix(arm.shown, touch(self, x, y, z, head, tilt, style), arm.shown.shape, self.near * weight)
end

return Motion
