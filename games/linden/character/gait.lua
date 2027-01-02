local advance = require("games.linden.character.animation.stride")
local Foot = require("games.linden.character.animation.foot")
local Footwork = require("games.linden.character.animation.footwork")
local Leg = require("games.linden.character.animation.leg")
local Rotation = require("games.linden.character.animation.rotation")
local smooth = require("games.linden.ease")
local Gait = {}
Gait.__index = Gait
local sin, cos, pi, sqrt, atan, abs = math.sin, math.cos, math.pi, math.sqrt, math.atan2, math.abs
local min, max, exp = math.min, math.max, math.exp
local climb = 0.8     -- metres one step can gain in height

function Gait.new(pose, sole)
    local left, right = Leg.new(pose, "l", -1), Leg.new(pose, "r", 1)
    return setmetatable({
        pose = pose, legs = {left, right}, feet = {Foot.new(pose, "l", -1, sole), Foot.new(pose, "r", 1, sole)},
        gain = sole and sole.gain or 0, arch = sole and sole.pitch or 0,
        phase = 0, move = 0, run = 0, sag = 0, offset = 0, side = 0, ahead = 0, scale = (left.upper + left.lower) / 0.88,
        x = 0, z = -1, course = 1, grade = 0, pace = 0, length = 1, pivot = 0, lead = 0,
        stagger = 0, sway = 0, roamed = 0, crossed = 0, pelvis = Rotation.new(), inverse = Rotation.new(),
    }, Gait)
end

-- With the shin upright at the seat, only the part of the shoe lift above the hip raises the lap.
function Gait:lap(drop)
    local leg, foot = self.legs[1], self.feet[1]
    local hip = leg.height + leg.hy - drop
    local knee = foot.height + leg.lower
    return min(foot.sole.rise, max(0, knee - hip)) / leg.upper
end

-- Check the resting footprint once, leaving room for the toes and small
-- network corrections. A ramp changes height gradually along each diagonal.
local function nearLedge(self, root, terrain)
    if self.standX and abs(root.x - self.standX) <= 0.04 and abs(root.z - self.standZ) <= 0.04
            and abs(root.tread - self.standY) < 0.10 then return self.ledge end
    self.standX, self.standY, self.standZ = root.x, root.tread, root.z
    local span = 0.36 * root.scale * self.scale
    local function step(x, z)
        local rise = terrain:height(root.x + x, root.z + z) - root.tread
        if abs(rise) < 0.10 then return false end
        local half = terrain:height(root.x + x / 2, root.z + z / 2) - root.tread
        return abs(rise - 2 * half) >= 0.10
    end
    return step(-span, -span) or step(span, -span) or step(-span, span) or step(span, span)
end

-- Read the ground below a spot near the root. Stairs keep the foot level on their treads. A surface out of a step's reach
-- is the next flight above the head, where a storey begins.
function Gait:ground(x, z, yaw, foot)
    local terrain = self.terrain
    if not terrain then return 0, 0 end
    local root = self.root
    local c, s = root.cos, root.sin
    local function height(px, pz)
        local y = terrain:height(root.x + (px * c + pz * s) * root.scale, root.z + (pz * c - px * s) * root.scale)
        return ((y - root.tread > climb and root.tread or y) - root.ground) / root.scale
    end
    local ahead, heel = foot.front, foot.sole.heel
    local sy, cy = sin(yaw), cos(yaw)
    local bx, bz = x - sy * ahead, z - cy * ahead
    local tip
    if self.ledge and not self.dancing then
        -- The ball is slightly off the ankle axis. Even the toe alone can
        -- reach the upper tread while both other contacts are still below.
        local leg = self.legs[foot.sign < 0 and 1 or 2]
        local side = self.pose:pivot(leg.ball) - self.pose:pivot(leg.foot)
        bx, bz = bx + cy * side, bz - sy * side
        tip = height(bx - sy * foot.sole.tip, bz - cy * foot.sole.tip)
    end
    local front = height(bx, bz)
    local back = height(x + sy * heel, z + cy * heel)
    local slope = (front - back) / (ahead + heel)
    local split = abs(slope) > 0.42 or tip and abs(tip - front) >= 0.10
    -- Both ends of the shoe can be on a sloping curb. Discount the rise
    -- along the stride so a long step up a ramp doesn't count as a ledge.
    local rise = abs(z) * max(self.grade, abs(slope))
    foot.onStep = split or min(abs(front), abs(back)) >= 0.10 + rise
    if split then
        if tip then return max(back, front, tip - foot.sole.spring), 0 end
        return (front + back) / 2, 0
    end
    return back + slope * heel, atan(slope, 1)
end

-- Measure reach from the unshod ankle before adding the shoe's gain and knee flexion.
local function yield(self, dt)
    local need = 0
    for i, foot in ipairs(self.feet) do
        local leg, ankle = self.legs[i], foot.ankle
        -- A dancing foot about to touch down must be within reach, on a ledge even during a short tap.
        local weight = foot.planted and 1 or self.dancing and foot.close or smooth((foot.swing - 0.55) / 0.45)
        if weight > 0 then
            local hx, hy, hz = Rotation.apply(self.pelvis, leg.hx, leg.hy, leg.hz)
            local x, z = ankle.x - hx, ankle.z - hz - leg.depth
            local limit = 0.9985 * (leg.upper + leg.lower)
            local ankleY = ankle.y - foot.sole.rise
            local missing = leg.height + hy + self.offset - ankleY - sqrt(max(0, limit^2 - x*x - z*z))
            need = max(need, min(0.16, missing) * weight)
        end
    end
    self.sag = max(min(need, self.sag + 1.2 * dt), self.sag * exp(-7 * dt))
    self.offset = self.offset - self.sag
end

local fields = {"x", "y", "z", "yaw", "pitch", "bend", "knee", "free", "droop", "low", "inward"}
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
    goal.pitch, goal.bend, goal.knee, goal.free, goal.droop, goal.low, goal.inward = 0, 0, 0, 0, 0, 0, 0
    for i, foot in ipairs(self.feet) do
        local leg, sign = self.legs[i], foot.sign
        goal.x, goal.y, goal.yaw = leg.hx + 0.054 * sign, foot.height, -0.055 * sign
        goal.z = leg.hz + leg.depth - leg.upper - 0.032 * sign
        approach(foot.ankle, seated)
    end
end

-- Rest the right thigh on the left one. The lower leg hangs across the supporting shin with a loose foot.
-- Every angle leans a leg inwards or upwards, in radians. A tall figure stretches the supporting leg, so its knee
-- stays level with the seat.
local crossed = {turn = 0.807, rise = 0.467, swing = 0.65, lean = -0.375, support = 0.27, back = 0.107, stretch = 2.6}

local function cross(self, amount, seatHeight)
    local left, right = self.legs[1], self.legs[2]
    goal.pitch, goal.bend, goal.free, goal.droop, goal.low, goal.inward = 0, 0, 0, 0, 0, 1
    goal.knee = -crossed.support
    goal.x = left.hx + left.upper * sin(crossed.support)
    goal.y, goal.yaw = self.feet[1].height, 0.02
    local slope = (goal.y + left.lower - left.height - left.hy + seatHeight) / left.upper
    goal.z = left.hz + left.depth - left.upper + crossed.back - crossed.stretch * max(0, slope)
    approach(self.feet[1].ankle, amount)
    local rise = crossed.rise + min(0, slope)
    local forward = right.upper * cos(rise) + right.lower * sin(crossed.swing)
    local drop = right.lower * cos(crossed.swing) - right.upper * sin(rise)
    local across, turn = -drop * sin(crossed.lean), crossed.turn
    goal.free, goal.droop, goal.low, goal.knee, goal.yaw = 1, -0.35, -1, turn, 0
    goal.x = right.hx + across * cos(turn) - forward * sin(turn)
    goal.z = right.hz + right.depth - across * sin(turn) - forward * cos(turn)
    goal.y = right.height + right.hy - seatHeight - drop * cos(crossed.lean)
    approach(self.feet[2].ankle, amount)
end

-- Trail the legs after a take-off, draw them up at the top and reach for the ground again. At a run one leg leads.
local function hover(self, leap)
    local rise = max(-1, min(1, leap.speed / 3.8))
    local tuck, fall, wide = 1 - rise^2, max(0, -rise), 0.05 + 0.24 * self.move
    local leading = self.feet[1].at.z <= self.feet[2].at.z and 1 or 2
    goal.pitch, goal.bend, goal.free, goal.low, goal.inward = 0, 0, 0.85, -1, 0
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

-- A dancer who crosses the floor or turns to somebody walks on the beat. Anything slower happens in the dance itself.
local function roams(self, act, speed, turn, dt)
    if not act.emote.feet then return false end
    if dt >= 0.25 then return speed >= 0.05 end
    return speed >= 0.05 or abs(turn) > (self.beat and 0.15 or 0.5)
end

-- Advance the cycle and move both feet, before the hips are turned for the new phase. "turn" is how fast the body turns
-- without the turns of a dance, in radians per second.
function Gait:walk(now, speed, root, terrain, seated, dt, act, turn)
    local body, snap = 1 - seated, dt >= 0.25
    if self.terrain ~= terrain then self.standX = nil end
    self.now, self.root, self.terrain = now, root, terrain
    self.move = min(1, speed / 2.4) * body
    self.run = smooth((speed - 3.25) / 2.55) * body
    -- A stiff high heel leaves less room to rise onto the balls or to jump. A skirt ends a deep crouch early.
    self.dip = max(self.hem and min(act.dip, 0.24) or act.dip, -0.11 * self.feet[1].flexion)
    local roaming = roams(self, act, speed, turn or 0, dt)
    self.beat = roaming and act.weight > 0 and act.time * act.emote.rate or nil
    self.cadence = self.beat and act.emote.rate * act.pace / 2
    self.roamed = self.roamed + ((roaming and 1 or 0) - self.roamed) * (snap and 1 or 1 - exp(-9 * dt))
    -- The feet no longer follow the steps of the dance, so the hips swing less far.
    local share = body * (1 - 0.55 * self.roamed)
    self.sway = self.sway + 0.136 * self.scale * act.transfer * share
    self.ahead = act.push * self.scale * share
    if (act.emote.feet or self.dancing) and Footwork.update(self, act, dt, seated, roaming) then return end
    if seated > 0 then return end
    -- Remote speed decays towards zero. Use the same threshold as idle.
    if terrain and speed < 0.05 then
        self.ledge = nearLedge(self, root, terrain)
    else
        self.standX, self.ledge = nil, false
    end
    advance(self, speed / root.scale, root.shift, dt, snap)
    -- Keep the original stance instead of exchanging feet across the drop as idle sets in.
    self.stagger = (not self.ledge and self.stance or 0.032) * (1 - min(1, speed / 0.8))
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

-- Carry the hips over the standing foot, or ahead of both, while the feet stay where they are.
local function shift(self, now, air)
    self.side = self.scale * now.side * cos(2 * pi * (self.phase - 0.73)) * (1 - air) + self.sway
    for _, foot in ipairs(self.feet) do
        foot.ankle.x, foot.ankle.z = foot.ankle.x - self.side, foot.ankle.z + self.ahead
    end
end

-- Pose the legs below the turned pelvis and return the height of the hips against standing. Their way to the side is
-- kept for the caller, who moves the root along.
function Gait:stand(now, leap, seated, seatHeight, dt)
    for _, foot in ipairs(self.feet) do foot:roll(now, self.scale) end
    shift(self, now, leap.air)
    self.offset = self.scale * (now.bounce * cos(4 * pi * (self.phase - now.apex)) * (1 - leap.air) - now.sink - leap.sink - self.dip)
    yield(self, dt)
    self.offset = (self.offset + self.gain) * (1 - seated) - seatHeight * seated
    if leap.air > 0 then hover(self, leap) end
    if seated > 0 then sit(self, seated) end
    if self.crossed > 0 then cross(self, self.crossed, seatHeight) end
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
