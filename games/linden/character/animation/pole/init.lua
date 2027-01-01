local Path = require("games.linden.character.animation.pole.path")
local Poles = require("games.linden.poles")
local Hands = require("games.linden.character.animation.hands")
local grip = require("games.linden.character.animation.grip")
local reach = require("games.linden.character.animation.pole.hand")
local Pole = {}
Pole.__index = Pole
local sin, cos, atan, sqrt, pi = math.sin, math.cos, math.atan2, math.sqrt, math.pi
local min, max = math.min, math.max
local enter, change = 1.3, 0.9    -- seconds

local function smooth(t)
    t = min(1, max(0, t))
    return t * t * (3 - 2 * t)
end

local function around(angle)
    return (angle + pi) % (2 * pi) - pi
end

-- Feet of their own on the soles of the gait, so the footprints next to the pole stay where they are.
local function foot(other)
    local own = {at = {x = 0, y = 0, z = 0, yaw = 0, tilt = 0}, swing = 0, pitch = 0, ankle = {}}
    for name, value in pairs(other.ankle) do own.ankle[name] = value end
    return setmetatable(own, {__index = other})
end

function Pole.new(gait, hem)
    return setmetatable({feet = {foot(gait.feet[1]), foot(gait.feet[2])}, hem = hem, share = 0, goals = {}, shown = {}, from = {}, blend = 0}, Pole)
end

-- Start a dance, or let go of the last one over the time of a change. Angles take the short way.
local function begin(self, routine, snap)
    self.blend = self.share > 0 and not snap and 1 or 0
    if self.blend > 0 then
        for i = 1, Path.size do self.from[i] = self.shown[i] end
        self.restart = true
    end
    self.routine = routine
end

-- Move from the last pose of the dance before into the running one.
local function sample(self, time, dt)
    local shown, from = self.shown, self.from
    Path.sample(self.routine.pole, time * self.routine.rate % self.routine.beats, shown, self.hem)
    if self.blend == 0 then return end
    if self.restart then
        for _, i in ipairs({1, 3, 11, 18}) do from[i] = shown[i] + around(from[i] - shown[i]) end
        self.restart = nil
    end
    self.blend = max(0, self.blend - dt / change)
    local rest = smooth(self.blend)
    for i = 1, Path.size do shown[i] = shown[i] + (from[i] - shown[i]) * rest end
    local arc = 0.05 * sin(pi * rest)
    shown[10], shown[17] = shown[10] + arc, shown[17] + arc
end

-- The way back to the ground takes longer from the far side of the pole and from high up.
local function descent(shown)
    return 0.75 + 0.22 * math.abs(around(shown[1])) + 0.5 * max(0, shown[4])
end

-- Follow the clock of the performance while it runs. Whoever lets go keeps the last pose and sinks to the ground.
local function update(self, player, act, dt)
    local snap, routine = dt >= 0.25, act.emote.pole and act.weight > 0 and act.emote
    local near = routine and Poles.near(player)
    if near then
        if routine ~= self.routine or self.leaving then begin(self, routine, snap) end
        if self.share == 0 or snap then self.place, self.base = near, atan(player.x - near.x, player.z - near.z) end
        self.leaving = false
        self.share = snap and 1 or min(1, self.share + dt / enter)
        sample(self, act.time, dt)
    elseif self.share > 0 then
        self.leaving = self.leaving or descent(self.shown)
        self.share = snap and 0 or max(0, self.share - dt / self.leaving)
    end
    return self.share > 0
end

-- Carry the root from the place beside the pole onto the path around it, never through the middle.
local function root(self, motion, size)
    local shown, weight, place = self.shown, smooth(self.share), self.place
    local dx, dz = motion.x - place.x, motion.z - place.z
    local own = atan(dx, dz)
    local angle = own + around(self.base + shown[1] - own) * weight
    local radius = sqrt(dx * dx + dz * dz)
    radius = radius + (shown[2] * size - radius) * weight
    local x, z = place.x + radius * sin(angle), place.z + radius * cos(angle)
    motion.strayX, motion.strayZ = motion.strayX + x - motion.x, motion.strayZ + z - motion.z
    motion.x, motion.z = x, z
    motion.yaw = motion.yaw + around(self.base + shown[3] - motion.yaw) * weight
    motion.offset, motion.eyeY = motion.offset + shown[4] * size * weight, motion.eyeY + shown[4] * size * weight
end

-- Each foot leaves the ground once on the way to the pole and once on the way back.
local function step(self, motion, before, i, size)
    local gait, scale, shown = motion.gait, motion.scale, self.shown
    local foot, own, base = self.feet[i], gait.feet[i], 1 + 7 * i
    local way = min(1, max(0, (self.share - (i == 1 and 0.05 or 0.42)) / 0.53))
    local weight = smooth(way)
    local c, s = cos(self.base), sin(self.base)
    local px, pz = shown[base + 1] * size, shown[base + 2] * size
    local tx, tz = self.place.x + px * c + pz * s, self.place.z + pz * c - px * s
    local ox = before.x + (own.ankle.x * before.c + own.ankle.z * before.s) * scale
    local oz = before.z + (own.ankle.z * before.c - own.ankle.x * before.s) * scale
    local air = shown[base + 6]
    foot.at.x, foot.at.y, foot.at.z, foot.at.yaw = 0, 0, 0, 0
    foot.pitch = -shown[base + 5] * (1 - air)
    foot:roll(motion.now, 1)
    local ankle = foot.ankle
    local yaw = self.base + shown[base + 4]
    tx, tz = tx + sin(yaw) * ankle.z * scale, tz + cos(yaw) * ankle.z * scale
    local x, z = ox + (tx - ox) * weight - motion.x, oz + (tz - oz) * weight - motion.z
    c, s = cos(motion.yaw), sin(motion.yaw)
    ankle.x, ankle.z = (x * c - z * s) / scale, (x * s + z * c) / scale
    local ground = ankle.y + shown[base + 3] * size / scale
    ankle.y = own.ankle.y + (ground - own.ankle.y) * weight + 0.07 * sin(pi * way)
    ankle.yaw = around(before.yaw + own.ankle.yaw - motion.yaw) * (1 - weight) + around(yaw - motion.yaw) * weight
    ankle.knee = 0.5 * ankle.yaw * (1 - air * weight) - own.sign * shown[base + 7] * weight
    ankle.pitch, ankle.bend = ankle.pitch * weight + own.ankle.pitch * (1 - weight), ankle.bend * (1 - air)
    ankle.free, ankle.droop, ankle.low, ankle.inward = air * weight, -0.55, -1.25, max(0, -shown[base + 7] * weight)
    gait.legs[i]:solve(ankle, gait.pelvis, gait.inverse, motion.offset / scale)
end

-- Close both hands around the pole. Whoever lets go lowers the arms from there and no longer reaches for it.
local function hold(self, motion, size)
    local scale, shown, arms = motion.scale, self.shown, motion.arms
    local dx, dz, c, s = self.place.x - motion.x, self.place.z - motion.z, cos(motion.yaw), sin(motion.yaw)
    local x, z = (dx * c - dz * s) / scale, (dx * s + dz * c) / scale
    local shoulder = arms.keys.arm.shoulder[2] + motion.gait.gain - motion.offset / scale
    for i, arm in ipairs({arms.left, arms.right}) do
        local weight = shown[4 + 2 * i] * smooth((self.share - 0.3) / 0.7)
        if weight > 0 then
            local off = shown[22 + i]
            if not self.leaving then self.goals[i] = reach(motion, arm.sign, x, shoulder + shown[3 + 2 * i] * size / scale, z, off) end
            Hands.mix(arm.shown.shape, Hands.pole, weight * (1 - 0.7 * off))
            grip(motion.pose, arm.name, arm.sign, self.goals[i], weight, arm.shown.shape)
        end
    end
end

-- Move the finished pose of a standing figure onto the pole: first the root, then the feet and last the hands.
function Pole:apply(motion, player, dt)
    if not update(self, player, motion.act, dt) then return end
    local size = motion.gait.scale * motion.scale
    local before = {x = motion.x, z = motion.z, yaw = motion.yaw, c = cos(motion.yaw), s = sin(motion.yaw)}
    root(self, motion, size)
    for i = 1, 2 do step(self, motion, before, i, size) end
    hold(self, motion, size)
end

return Pole
