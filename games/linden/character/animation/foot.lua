local Foot = {}
Foot.__index = Foot
local sin, cos, asin, atan, sqrt, pi = math.sin, math.cos, math.asin, math.atan2, math.sqrt, math.pi
local min, max, abs = math.min, math.max, math.abs
-- The sole rolls over three points: the heel, the ball and finally the tip of the toes.
local normal = {heel = 0.052, tip = 0.070, spring = 0, edge = {}, thickness = 0, pitch = 0, rise = 0}
local crease = 0.72

local function smooth(t)
    t = min(1, max(0, t))
    return t * t * (3 - 2 * t)
end

-- Positions are those of the flat sole below the ankle, relative to the root and on the ground below it.
local function place()
    return {x = 0, y = 0, z = 0, yaw = 0, tilt = 0}
end

-- Project the ankle-to-ball segment onto the pitched last and express the heel in bind coordinates.
function Foot.new(pose, side, sign, sole)
    sole = sole or normal
    local tip = sole.tip
    local _, ankle, z = pose:pivot("foot_" .. side)
    local _, ball, toe = pose:pivot("ball_" .. side)
    local s, c = sin(sole.pitch), cos(sole.pitch)
    local front = (z - toe) * c - (ankle - ball) * s
    local height = ankle + sole.rise
    return setmetatable({
        sole = sole, sign = sign, height = height, rest = z, ball = ball + sole.thickness, front = front,
        heelY = ankle - height*c - sole.heel*s, heelZ = sole.heel*c - height*s, flexion = max(0, crease - sole.pitch),
        planted = true, phase = 0, length = sqrt(height^2 + (front + tip)^2), slant = atan(height, front + tip),
        at = place(), from = place(), to = place(), release = 0, angle = 0, pitch = 0, swing = 0,
        ankle = {x = 0, y = 0, z = 0, pitch = 0, yaw = 0, bend = 0, knee = 0, free = 0, droop = 0, low = 0, inward = 0,
                 arch = sole.pitch},
    }, Foot)
end

-- Share the skinned heel and forefoot contacts between shadows and floor clearance.
function Foot:contacts(pose, leg)
    local x, _, z = pose:pivot(leg.foot)
    local hx, hy, hz = pose:point(leg.foot, x, self.heelY, z + self.heelZ)
    local bx, _, bz = pose:pivot(leg.ball)
    return hx, hy, hz, pose:point(leg.ball, bx, -self.sole.thickness, bz)
end

-- Keep a spot fixed in the world while the root moves and turns above it.
local function carry(spot, shift)
    local x, z = spot.x, spot.z
    spot.x = x * shift.cos - z * shift.sin - shift.x
    spot.z = x * shift.sin + z * shift.cos - shift.z
    spot.y, spot.yaw = spot.y - shift.y, spot.yaw - shift.turn
end

-- Beyond a comfortable twist of the leg, the foot pivots on its ball.
function Foot:carry(shift)
    local at, from = self.at, self.from
    carry(at, shift)
    carry(from, shift)
    local yaw = max(-0.9, min(0.9, at.yaw))
    at.x, at.z = at.x + self.front * (sin(yaw) - sin(at.yaw)), at.z + self.front * (cos(yaw) - cos(at.yaw))
    at.yaw, from.yaw = yaw, max(-0.9, min(0.9, from.yaw))
end

-- Share of the contact ahead of the hip. Walking on stairs, the foot lands closer to the body.
local function lead(stride)
    return stride.now.lead * (1 - 0.33 * stride.grade * (1 - stride.run))
end

-- Predict the next footprint from the distance the root still covers before this foot lands.
local function land(self, stride, remaining)
    local now, to = stride.now, self.to
    local ahead = (remaining + lead(stride) * now.contact) * stride.pace
    local spread = (max(0.028 + 0.018 * stride.run, now.track) + 0.076 * stride.pivot) * stride.scale
    local side = stride.x * min(0.26, ahead)
    to.x = self.sign * max(0.73 * spread, spread + self.sign * side * (1 - 0.55 * stride.pivot))
    to.z = self.rest - self.sign * stride.stagger + stride.z * ahead * (1 - 0.36 * stride.pivot)
    to.yaw = -self.sign * now.splay + stride.lead
    to.y, to.tilt = stride:ground(to.x, to.z, to.yaw, self)
end

local function copy(spot, other)
    spot.x, spot.y, spot.z, spot.yaw, spot.tilt = other.x, other.y, other.z, other.yaw, other.tilt
end

-- Angle of the landing sole. Walking backwards reaches for the ground with the toes, a side step lands flat.
local function strike(stride)
    return stride.now.heel * stride.course
end

-- Angle over the toes at the end of a contact: full on the way forward, small sideways and slightly reversed on the
-- way back. On stairs the foot is lifted off earlier instead of rolling all the way.
local function parting(stride)
    local course = stride.course
    return stride.now.toe * (1 - 0.7 * max(0, stride.grade - 0.3)) * (0.3 + (course > 0 and 0.7 or 0.5) * course)
end

-- Land on the heel and leave over the toes, or the other way round on the way back. A foot left far behind lifts its
-- heel at any time.
local function planted(stride, t, behind)
    local now = stride.now
    local push = min(1, max(0, (t - now.rise) / (1 - now.rise)))
    local pitch = strike(stride) * (1 - smooth(t / 0.13)) - parting(stride) * push^now.snap
    return behind > 0.22 and min(pitch, -min(now.toe, 0.8 * ((behind - 0.22) / 0.35)^2)) or pitch
end

-- Let go at the exact moment between two frames, with the angle the sole has reached by then.
local function leave(self, stride, before, phase)
    local contact = stride.now.contact
    copy(self.from, self.at)
    self.planted, self.release = false, max(before, min(phase, contact))
    self.angle = planted(stride, self.release / contact, (self.at.z - self.rest) / stride.scale)
    if self.pitch < 0 then self.angle = min(self.angle, self.pitch) end
end

-- Swing from the last footprint to the next one. A fast foot leaves and lands with some speed of its own. Between
-- two heights it passes above their connecting line to clear the edge of a step.
local function travel(self, stride, s)
    local now = stride.now
    local from, to, at = self.from, self.to, self.at
    local way = smooth(s) + (now.leave * (1 - s) - now.impact * s) * s * (1 - s)
    at.x, at.z = from.x + (to.x - from.x) * way, from.z + (to.z - from.z) * way
    -- After a touch the toes start near the other foot. Make room over the first half of the swing.
    local arch = smooth(s / (self.afterTap and 0.52 or 0.16)) * smooth((1 - s) / 0.19)
    local room = (0.088 + 0.010 * stride.pivot) * stride.scale
    at.x = at.x + self.sign * max(0, room - self.sign * at.x) * arch
    at.yaw, at.tilt = from.yaw + (to.yaw - from.yaw) * way, from.tilt + (to.tilt - from.tilt) * way
    at.y = from.y + (to.y - from.y) * way + min(0.08, 0.3 * abs(to.y - from.y)) * sin(pi * s)
    self.pitch = self.angle * (1 - smooth(s / 0.55)) + strike(stride) * smooth((s - 0.35) / 0.55)
end

-- Let go before the hips carry the leg across the other one, or beyond a comfortable reach.
local function strained(self, stride)
    local at, now = self.at, stride.now
    local drift = self.sign * stride.root.shift.x
    if self.sign * at.x < 0.055 * stride.pivot + max(0, 1.15 * drift) then return true end
    local limit = (1 - lead(stride)) * now.contact * stride.length + 0.05
    return at.x^2 + (at.z - self.rest)^2 > max(limit, 0.62 * stride.scale)^2
end

-- Land as the phase wraps. Braking can lengthen the contact, but a raised heel must not roll back mid-push.
function Foot:step(phase, stride)
    local now, before = stride.now, self.phase
    local struck = phase < before
    self.phase = phase
    if struck then
        self.afterTap = nil
        land(self, stride, -phase)
        copy(self.at, self.to)
        self.planted = true
    elseif self.planted and (phase >= now.contact or strained(self, stride)) then
        leave(self, stride, before, phase)
    end
    if self.planted then
        local behind = (self.at.z - self.rest) / stride.scale
        local pitch = planted(stride, phase / now.contact, behind)
        if not struck and self.pitch < 0 and behind > 0.25 then pitch = min(pitch, self.pitch) end
        self.swing, self.pitch = 0, pitch
    else
        self.swing = (phase - self.release) / (1 - self.release)
        land(self, stride, 1 - phase)
        travel(self, stride, self.swing)
    end
end

-- Adopt the spot this phase would have at a steady pace, for a figure that has just appeared.
function Foot:settle(phase, stride)
    local now = stride.now
    self.afterTap = nil
    self.phase, self.planted = phase, phase < now.contact
    land(self, stride, -phase)
    copy(self.at, self.to)
    if self.planted then
        self.swing, self.pitch = 0, planted(stride, phase / now.contact, 0)
        return
    end
    copy(self.from, self.at)
    self.release, self.angle = now.contact, planted(stride, 1, 0)
    self.swing = (phase - now.contact) / (1 - now.contact)
    land(self, stride, 1 - phase)
    travel(self, stride, self.swing)
end

-- As the toes bend, support moves from the ball to the bevel and finally to the raised tip.
local function contact(sole, s, c)
    if s == 0 then return 0 end
    local rise = sole.tip * s - sole.spring * c
    local edge = sole.edge
    for i = 1, #edge, 2 do rise = max(rise, edge[i] * s - edge[i+1] * c) end
    return max(0, rise)
end

-- Roll the sole over the point it stands on and tilt the result with the ground. An airborne foot hangs freely,
-- but only as far as its toes clear the ground by a finger's width. Rising ground behind the hips takes over a part
-- of its lift.
function Foot:roll(now, scale)
    local at, ankle, angle, s = self.at, self.ankle, self.pitch, self.swing
    local front = angle < 0 and -self.front or self.sole.heel
    local tip, spring = self.sole.tip, self.sole.spring
    local radius = self.height - (angle < 0 and self.ball or 0)
    ankle.bend = min(self.flexion, max(0, -angle)) * (1 - smooth(s / 0.30))
    local over = max(0, -angle) - ankle.bend
    local so, co = sin(over), cos(over)
    local toeLift = contact(self.sole, so, co)
    local back = radius * sin(angle) + front * (1 - cos(angle)) - tip * (1 - co) - (self.ball - spring) * so
    local up = self.height + radius * (cos(angle) - 1) + front * sin(angle) + toeLift - self.ball * (1 - co)
    local ct, st = cos(at.tilt), sin(at.tilt)
    back, up = back * ct + up * st, up * ct - back * st
    local rise = s * (1 - now.crest) / (now.crest + s * (1 - 2 * now.crest))
    local arc = sin(pi * rise)^now.arch * now.lift * scale
    ankle.x, ankle.z = at.x + sin(at.yaw) * back, at.z + cos(at.yaw) * back
    ankle.y = at.y + up + max(0.3 * arc, arc - max(0, at.y))
    ankle.pitch, ankle.yaw, ankle.knee = angle + at.tilt, at.yaw, 0.5 * at.yaw
    ankle.free = s > 0 and smooth(s / now.loose) * smooth((1 - s) / 0.30) or 0
    ankle.droop = 0.07 + (now.droop - 0.07) * (1 - smooth(s / 0.62))
    local clear = (ankle.y - at.y - 0.014) / self.length
    ankle.low = self.slant - asin(min(1, clear)) - 2.5 * max(0, clear - 0.9) + at.tilt
end

-- Tell which moment of the cycle would put a planted foot where it stands.
function Foot:moment(stride)
    local at, now = self.at, stride.now
    local side, back = at.x - self.sign * now.track * stride.scale, at.z - self.rest
    return lead(stride) * now.contact - (side * stride.x + back * stride.z) / stride.length
end

-- Tell how far a planted foot has strayed from its resting place. Feet too close together count more than one ahead.
function Foot:strayed(stride)
    local at, now = self.at, stride.now
    local x, z = at.x - self.sign * now.track * stride.scale, at.z - self.rest + self.sign * stride.stagger
    return max(sqrt(3 * x*x + z*z) / 0.07, abs(at.yaw + self.sign * now.splay) / 0.33)
end

return Foot
