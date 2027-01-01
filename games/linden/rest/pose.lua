local Rest = require("games.linden.rest")
local posture = require("games.linden.rest.posture")
local Fit = require("games.linden.character.animation.settled.fit")
local Postures = require("games.linden.postures")
local Settled = require("games.linden.character.animation.settled")
local lying = require("games.linden.character.animation.settled.beds")
local Pose = {}
Pose.__index = Pose
local pi = math.pi

local function mix(a, b, t)
    return a + (b - a) * t
end

local function turn(a, b, t)
    return a + ((b - a + pi) % (2 * pi) - pi) * t
end

function Pose.new()
    return setmetatable({phase = 0, perch = {}}, Pose)
end

function Pose:blend(first, last)
    local t = math.max(0, math.min(1, (self.phase - first) / (last - first)))
    return t*t*(3 - 2*t)
end

-- Let the gait take over as the feet reach the ground, without changing simulation state.
function Pose:actor(player)
    if self.phase == 0 or player.speed <= 0.1 then return player end
    local speed = player.speed * (1 - self:blend(0.02, 0.40))
    return setmetatable({speed = speed}, {__index = player})
end

-- Way of the root from the middle of the bed to its foot, for a head "span" behind it. Slide tall bodies slightly
-- towards the headboard to clear the footboard.
local function setback(bed, motion, span, hip)
    return span * motion.scale - bed.head - math.max(0, hip * motion.scale - 0.98) * 0.77
end

-- Keep the head on the pillow and the back on the cover.
function Pose:alignment(motion)
    local pose, scale = motion.pose, motion.scale
    local _, hip, base = pose:pivot("pelvis")
    local x, y, z = pose:pivot("head")
    local _, _, head = pose:point("head", x, y, z)
    local span = mix(y - hip + base, head, self:blend(0.68, 0.92))
    local back = motion.body == 1 and 0.115 or 0.125
    return setback(self.bed, motion, span, hip), self.bed.y + (back - hip) * scale
end

-- Keep the pivot edge fixed even if the player starts walking during the exit.
function Pose:place(motion, standing)
    local bed, sit, swing = self.bed, self.sit, self:blend(0.43, 0.80)
    local u, v = bed:localPoint(self)
    local side = u < 0 and -1 or 1
    local foot = v > bed.halfLength and math.abs(u) < bed.halfWidth + 0.18
    local edge = foot and self.lane or side * (bed.halfWidth - 0.14)
    local depth = foot and bed.halfLength - 0.14 + bed.board * 0.70 or math.max(-0.15, math.min(v, 0.42))
    local yaw = bed.yaw + (foot and 0 or side * pi / 2)
    local along, height = self:alignment(motion)
    if foot then height = height + bed.board * self:blend(0.10, 0.26) * (1 - self:blend(0.43, 0.64)) end
    local sx = mix(mix(u, edge, sit), self.lane, swing)
    local sz = mix(mix(v, depth, sit), along, self.recline)
    local x, z = bed:point(sx, sz)
    motion.x = x + (standing.x - self.x) * (1 - motion.lying)
    motion.z = z + (standing.z - self.z) * (1 - motion.lying)
    motion.yaw = turn(turn(standing.yaw, yaw, self:blend(0, 0.23)), bed.yaw, swing)
    motion.offset = mix(motion.offset, height - bed.item.y, sit)
    motion.ground = mix(standing.ground, bed.item.y, sit)
end

-- Snap across teleports or missed updates; never slide from a previous location to the bed.
function Pose:advance(player, motion, time, bed)
    local dt = self.time and time - self.time or 1
    self.dt = dt
    self.time = time
    if not self.x or (not bed and (self.active or not self.bed)) then
        self.x, self.z, self.yaw, self.ground = motion.x, motion.z, motion.yaw, motion.ground
    end
    if not bed and not self.bed then return end
    local changed = bed and self.bed and self.bed ~= bed
    local from, to = bed and self or motion, bed or self.active or self
    local distant = (from.x - to.x)^2 + (from.z - to.z)^2 > 3^2
    self.active = bed
    if bed then self.bed, self.lane = bed, bed:lane(player) end
    local state = player.state
    if dt > 0.25 or dt < 0 or changed or distant or state.sitting or state.ragdoll or state.car then
        self.phase = bed and 1 or 0
    elseif bed then
        self.phase = math.min(1, self.phase + dt / 1.65)
    else
        local duration = player.speed > 0.1 and 0.45 or 1.35
        self.phase = math.max(0, self.phase - dt / duration)
    end
end

-- Head for the chosen way of lying once the body is down, and back before it gets up.
function Pose:choose(player, motion, layer)
    local id = self.phase == 1 and Postures.choose(self.perch, layer, player, motion.skirt) or nil
    if not id and not self.settled then return end
    self.settled = self.settled or Settled.new(motion, lying, Fit.bed, 1.85, 0.6, true)
    if id then
        local _, hip, base = motion.pose:pivot("pelvis")
        local _, head = motion.pose:pivot("head")
        self.perch.support.along = setback(self.bed, motion, head - hip + base, hip)
    end
    return self.settled:update(id, self.dt, motion, self.perch.support, self.phase == 1)
end

-- Animate only the visible skeleton. A late observer sees an already settled occupant.
function Pose:apply(player, time, motion, layer)
    local bed = player.state.bed and Rest.get(layer, player.state.bed)
    self:advance(player, motion, time, bed)
    motion.lying = self:blend(0, 1)
    if self.phase == 0 and not bed then
        self.bed = nil
        return
    end
    self.sit, self.lift = self:blend(0.08, 0.38), self:blend(0.34, 0.68)
    self.brace = self:blend(0.07, 0.27) * (1 - self.lift)
    self.recline, self.settle = self:blend(0.37, 0.92), self:blend(0.55, 1)
    local changed = self:choose(player, motion, layer)
    posture(self, motion, changed and 1 - self.settled.trunk[19] or 1)
    self:place(motion, bed and self or motion)
    -- A stretcher leans with the road, its feet point the other way.
    if self.bed.pitch then motion.pose:turn("pelvis", -self.bed.pitch * motion.lying, 0, 0) end
    if changed then motion:shift(self.settled:lie(motion)) end
    motion:look(motion.lying)
end

return Pose
