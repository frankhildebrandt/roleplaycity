local Rest = require("games.linden.rest")
local posture = require("games.linden.rest.posture")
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
    return setmetatable({phase = 0}, Pose)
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

-- Slide tall bodies slightly towards the headboard to clear the footboard.
function Pose:alignment(motion)
    local pose, scale = motion.pose, motion.scale
    local _, hip, base = pose:pivot("pelvis")
    local x, y, z = pose:pivot("head")
    local _, _, head = pose:point("head", x, y, z)
    local span = mix(y - hip + base, head, self:blend(0.68, 0.92))
    local along = span * scale - self.bed.head - math.max(0, hip * scale - 0.98) * 0.77
    local back = motion.body == 1 and 0.115 or 0.125
    return along, self.bed.y + (back - hip) * scale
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

-- Follow the animated eyes in first person while the render origin stays at the hips.
local function eyes(motion)
    local pose, scale = motion.pose, motion.scale
    local ax, ay, az = pose:point("eye_l", pose:pivot("eye_l"))
    local bx, by, bz = pose:point("eye_r", pose:pivot("eye_r"))
    local c, s = math.cos(motion.yaw), math.sin(motion.yaw)
    local x, z = (ax + bx) * scale / 2, (az + bz) * scale / 2
    motion.eyeX = motion.x + (x*c + z*s) * motion.lying
    motion.eyeZ = motion.z + (z*c - x*s) * motion.lying
    motion.eyeY = motion.offset + (ay + by) * scale / 2
end

-- Snap across teleports or missed updates; never slide from a previous location to the bed.
function Pose:advance(player, motion, time, bed)
    local dt = self.time and time - self.time or 1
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

-- Animate only the visible skeleton. A late observer sees an already settled occupant.
function Pose:apply(player, time, motion, layer)
    local bed = player.state.bed and Rest.get(layer, player.state.bed)
    self:advance(player, motion, time, bed)
    motion.lying, motion.eyeX, motion.eyeZ = self:blend(0, 1), nil, nil
    if self.phase == 0 and not bed then
        self.bed = nil
        return
    end
    self.sit, self.lift = self:blend(0.08, 0.38), self:blend(0.34, 0.68)
    self.brace = self:blend(0.07, 0.27) * (1 - self.lift)
    self.recline, self.settle = self:blend(0.37, 0.92), self:blend(0.55, 1)
    posture(self, motion)
    self:place(motion, bed and self or motion)
    -- A stretcher leans with the road, its feet point the other way.
    if self.bed.pitch then motion.pose:turn("pelvis", -self.bed.pitch * motion.lying, 0, 0) end
    eyes(motion)
end

return Pose
