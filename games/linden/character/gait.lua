local Foot = require("games.linden.character.animation.foot")
local Leg = require("games.linden.character.animation.leg")
local Rotation = require("games.linden.character.animation.rotation")
local Gait = {}
Gait.__index = Gait
local sin, cos, pi, sqrt, atan, abs = math.sin, math.cos, math.pi, math.sqrt, math.atan2, math.abs
local min, max, exp = math.min, math.max, math.exp

local function smooth(t)
    t = min(1, max(0, t))
    return t * t * (3 - 2 * t)
end

function Gait.new(pose, sole)
    local left, right = Leg.new(pose, "l", -1), Leg.new(pose, "r", 1)
    return setmetatable({
        pose = pose, legs = {left, right}, feet = {Foot.new(pose, "l", -1, sole), Foot.new(pose, "r", 1, sole)},
        phase = 0, move = 0, run = 0, sag = 0, offset = 0, side = 0, scale = (left.upper + left.lower) / 0.88,
        x = 0, z = -1, grade = 0, pace = 0, length = 1, stagger = 0, sway = 0, pelvis = Rotation.new(), inverse = Rotation.new(),
    }, Gait)
end

-- Read the ground below a spot near the root. Stairs keep the foot level on their treads.
function Gait:ground(x, z, yaw, foot)
    local terrain = self.terrain
    if not terrain then return 0, 0 end
    local root = self.root
    local c, s = root.cos, root.sin
    local function height(px, pz)
        return (terrain:height(root.x + (px * c + pz * s) * root.scale, root.z + (pz * c - px * s) * root.scale)
                - root.ground) / root.scale
    end
    local ahead, heel = foot.front, foot.sole.heel
    local front = height(x - sin(yaw) * ahead, z - cos(yaw) * ahead)
    local back = height(x + sin(yaw) * heel, z + cos(yaw) * heel)
    local slope = (front - back) / (ahead + heel)
    if abs(slope) > 0.42 then return (front + back) / 2, 0 end
    return back + slope * heel, atan(slope, 1)
end

-- Close the feet after a stop or a turn on the spot. Returns the extra cycles per second.
local function fidget(self, speed)
    if speed >= 0.3 then return 0 end
    local left, right = self.feet[1], self.feet[2]
    if not left.planted or not right.planted then return 1.5 * (1 - speed / 0.3) end
    local strayed = max(left:strayed(self), right:strayed(self))
    self.restless = strayed > (self.restless and 0.25 or 1)
    return self.restless and 3 * (1 - speed / 0.3) or 0
end

-- Set off with the foot further behind. After a change of speed or course, hurry or wait until the cycle fits
-- the standing foot again. Returns the pace of the cycle against the distance covered.
local function adapt(self, speed)
    local left, right = self.feet[1], self.feet[2]
    local still = speed < 0.3
    if self.still and not still and left.planted and right.planted then
        local a, b = left:moment(self), right:moment(self)
        self.phase = a > b and b + 0.5 or a
    end
    self.still = still
    if still or left.planted == right.planted then return 1 end
    local foot = left.planted and left or right
    return max(0.4, min(3, 1 + 6 * (foot:moment(self) - foot.phase)))
end

-- Advance the cycle by the distance covered, so the stride length follows the speed. Course and pace of the next
-- footprints change smoothly, and steep ground shortens them.
local function advance(self, speed, shift, dt, snap)
    local follow = snap and 1 or 1 - exp(-15 * dt)
    if shift.travel > 0 then
        self.x = self.x + (shift.x / shift.travel - self.x) * follow
        self.z = self.z + (shift.z / shift.travel - self.z) * follow
        self.grade = self.grade + (min(0.6, abs(shift.y) / shift.travel) - self.grade) * follow
    end
    local pace = self.now.stride * self.scale * (1 - 0.5 * self.grade)
    self.length = pace
    local extra = snap and 0 or fidget(self, speed)
    local reach = speed > 0 and speed / (speed / pace + extra) or 0
    self.pace = self.pace + (reach - self.pace) * follow
    if snap and speed < 0.3 then self.phase = 0 end
    self.phase = (self.phase + shift.travel / pace * (snap and 1 or adapt(self, speed)) + extra * dt) % 1
end

-- Lower the hips while a foot on the ground or close to landing is out of reach, as on stairs or steep ground.
local function yield(self, dt)
    local need = 0
    for i, foot in ipairs(self.feet) do
        local leg, ankle = self.legs[i], foot.ankle
        local weight = foot.planted and 1 or smooth((foot.swing - 0.55) / 0.45)
        if weight > 0 then
            local x, z = ankle.x - leg.hx, ankle.z - leg.hz - leg.depth
            local limit = 0.9985 * (leg.upper + leg.lower)
            local missing = leg.height + leg.hy + self.offset - ankle.y - sqrt(max(0, limit^2 - x*x - z*z))
            need = max(need, min(0.16, missing) * weight)
        end
    end
    self.sag = max(min(need, self.sag + 1.2 * dt), self.sag * exp(-7 * dt))
    self.offset = self.offset - self.sag
end

local fields = {"x", "y", "z", "yaw", "pitch", "bend", "knee", "free", "droop", "low"}
local goal = {}

-- Blend an ankle towards the shared goal.
local function approach(ankle, weight)
    for i = 1, #fields do
        local name = fields[i]
        ankle[name] = ankle[name] + (goal[name] - ankle[name]) * weight
    end
end

-- Bring both ankles in front of a seat, a thigh's length ahead of the hips.
local function sit(self, seated)
    goal.pitch, goal.bend, goal.knee, goal.free, goal.droop, goal.low = 0, 0, 0, 0, 0, 0
    for i, foot in ipairs(self.feet) do
        local leg, sign = self.legs[i], foot.sign
        goal.x, goal.y, goal.yaw = leg.hx + 0.054 * sign, foot.height, -0.055 * sign
        goal.z = leg.hz + leg.depth - leg.upper - 0.032 * sign
        approach(foot.ankle, seated)
    end
end

-- Trail the legs after a take-off, draw them up at the top and reach for the ground again. At a run one leg leads.
local function hover(self, leap)
    local rise = max(-1, min(1, leap.speed / 3.8))
    local tuck, fall, wide = 1 - rise^2, max(0, -rise), 0.05 + 0.24 * self.move
    local leading = self.feet[1].at.z <= self.feet[2].at.z and 1 or 2
    goal.pitch, goal.bend, goal.free, goal.low = 0, 0, 0.85, -1
    goal.droop = -0.45 * max(0, rise) - 0.12 * tuck
    for i, foot in ipairs(self.feet) do
        local front = i == leading
        goal.x, goal.yaw = foot.sign * 0.115 * self.scale, -0.10 * foot.sign
        goal.knee = 0.5 * goal.yaw
        goal.y = foot.height + (0.03 + tuck * (0.11 + (front and 0.13 or 0.02) * self.move)) * self.scale
        goal.z = foot.rest + (front and -wide or wide * (1 - 1.1 * fall)) * self.scale - 0.05 * tuck
        approach(foot.ankle, smooth(leap.air))
    end
end

function Gait:solve()
    for i, leg in ipairs(self.legs) do leg:solve(self.feet[i].ankle, self.pelvis, self.inverse, self.offset) end
end

-- Advance the cycle and move both feet, before the hips are turned for the new phase.
function Gait:walk(now, speed, root, terrain, seated, dt)
    local body, snap = 1 - seated, dt >= 0.25
    self.now, self.root, self.terrain = now, root, terrain
    self.move = min(1, speed / 2.4) * body
    self.run = smooth((speed - 3.25) / 2.55) * body
    if seated > 0 then return end
    advance(self, speed / root.scale, root.shift, dt, snap)
    self.stagger = (self.stance or 0.032) * (1 - min(1, speed / 0.8))
    for i, foot in ipairs(self.feet) do
        local phase = (self.phase + 0.5 * (i - 1)) % 1
        if snap then
            foot:settle(phase, self)
        else
            foot:carry(root.shift)
            foot:step(phase, self)
        end
    end
end

-- Carry the hips over the standing foot, which stays where it is.
local function shift(self, now, air)
    self.side = self.scale * now.side * cos(2 * pi * (self.phase - 0.73)) * (1 - air) + self.sway
    for _, foot in ipairs(self.feet) do foot.ankle.x = foot.ankle.x - self.side end
end

-- Pose the legs below the turned pelvis and return the height of the hips against standing. Their way to the side is
-- kept for the caller, who moves the root along.
function Gait:stand(now, leap, seated, seatHeight, dt)
    for _, foot in ipairs(self.feet) do foot:roll(now, self.scale) end
    shift(self, now, leap.air)
    self.offset = self.scale * (now.bounce * cos(4 * pi * (self.phase - now.apex)) * (1 - leap.air) - now.sink - leap.sink)
    yield(self, dt)
    self.offset = self.offset * (1 - seated) - seatHeight * seated
    if leap.air > 0 then hover(self, leap) end
    if seated > 0 then sit(self, seated) end
    self:solve()
    return self.offset
end

-- Sink with both soles in place. The caller moves the root back by the same distance.
function Gait:crouch(drop, back)
    self.offset = self.offset - drop * self.scale
    for _, foot in ipairs(self.feet) do foot.ankle.z = foot.ankle.z - back * self.scale end
    self:solve()
end

-- Turn the pelvis before the legs are solved below it.
function Gait:turn(pitch, yaw, roll)
    self.pose:rotate("pelvis", pitch, yaw, roll)
    Rotation.euler(self.pelvis, pitch, yaw, roll)
    Rotation.inverse(self.inverse, self.pelvis)
end

return Gait
