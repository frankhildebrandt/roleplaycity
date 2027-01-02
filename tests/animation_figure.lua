local Emotes = require("games.linden.character.animation.emotes")
local Motion = require("games.linden.character.motion")
local Figure = {}
Figure.__index = Figure
local sin, cos, min, sqrt = math.sin, math.cos, math.min, math.sqrt
local rigs = {Rig.new("assets/characters/male.glb"), Rig.new("assets/characters/female.glb")}
local tips = {thumb = 0.79, index = 1.16, middle = 0.95, pinky = 1.31}

-- A figure on open ground or on a terrain. All measurements read the finished skeleton in world coordinates.
function Figure.new(body, state, terrain, height, sole, look)
    state = state or {}
    state.wave = state.wave or 0
    local pose = rigs[body]:pose()
    local motion = Motion.new(pose, body, height or 5, nil, sole, look)
    return setmetatable({
        body = body, pose = pose, motion = motion, terrain = terrain, time = 0, ground = 0,
        player = {id = 1, x = 0, z = 0, yaw = 0, speed = 0, distance = 0, state = state},
    }, Figure)
end

function Figure:apply(dt)
    self.time = self.time + dt
    self.motion:apply(self.player, self.time, nil, self.terrain)
    self.ground = self.motion.root.ground + (self.player.lift or 0)
end

-- A dance counts down two seconds over every pass of its loop, sooner if the floor is faster than usual.
local function countdown(state, dt)
    local emote = Emotes[state.emote or 1]
    if state.wave == 0 or not emote.sustain then return math.max(0, state.wave - dt) end
    return 2 - (2 - state.wave + 2 * dt / emote.period * (state.tempo or emote.tempo) / emote.tempo) % 2
end

-- Walk along the heading at the current speed. The countdown of a gesture runs as on the server.
function Figure:step(dt)
    local player = self.player
    local travel, state = player.speed * dt, player.state
    player.distance = player.distance + travel
    player.x, player.z = player.x - sin(player.yaw) * travel, player.z - cos(player.yaw) * travel
    state.wave = countdown(state, dt)
    self:apply(dt)
end

function Figure:run(seconds, rate)
    for _ = 1, seconds * (rate or 60) do self:step(1 / (rate or 60)) end
    return self
end

-- Position of a point that a joint carries along, given in the bind pose.
local function carried(self, joint, px, py, pz)
    local motion = self.motion
    local x, y, z = self.pose:point(joint, px, py, pz)
    local c, s, k = cos(motion.yaw), sin(motion.yaw), motion.scale
    return motion.x + (x*c + z*s) * k, self.ground + motion.offset + y*k, motion.z + (z*c - x*s) * k
end

-- The same position in the axes of the figure: to its right, above the ground and ahead.
local function seen(self, x, y, z)
    local dx, dz, yaw = x - self.motion.x, z - self.motion.z, self.motion.yaw
    return dx * cos(yaw) - dz * sin(yaw), y - self.ground, -(dx * sin(yaw) + dz * cos(yaw))
end

-- Position of a joint, or of a point at another height and further back in the bind pose.
function Figure:at(joint, height, back)
    local x, y, z = self.pose:pivot(joint)
    return carried(self, joint, x, height or y, z + (back or 0))
end

function Figure:near(joint, height, back)
    return seen(self, self:at(joint, height, back))
end

-- A fingertip extends the last bone by a measured share of the one before.
function Figure:tip(finger, side)
    local last, k = finger .. "_03_" .. side, tips[finger]
    local ax, ay, az = self.pose:pivot(finger .. "_02_" .. side)
    local bx, by, bz = self.pose:pivot(last)
    return seen(self, carried(self, last, bx + (bx - ax) * k, by + (by - ay) * k, bz + (bz - az) * k))
end

function Figure:distance(a, b)
    local ax, ay, az = self:at(a)
    local bx, by, bz = self:at(b)
    return sqrt((ax - bx)^2 + (ay - by)^2 + (az - bz)^2)
end

-- Heel, ball and toe tip of one sole.
function Figure:sole(side)
    local foot = self.motion.gait.feet[side == "l" and 1 or 2]
    local sole = foot.sole
    return {{self:at("foot_" .. side, foot.heelY, foot.heelZ)}, {self:at("ball_" .. side, -sole.thickness)},
            {self:at("ball_" .. side, sole.spring - sole.thickness, -sole.tip)}}
end

-- Lowest clearance of one sole and the way its resting point moved since the last call.
function Figure:contact(index)
    self.soles = self.soles or {}
    local sole, before = self:sole(index == 1 and "l" or "r"), self.soles[index]
    local low, slip = 9, 9
    for i, p in ipairs(sole) do
        p[2] = p[2] - (self.terrain and self.terrain:height(p[1], p[3]) or 0)
        low = min(low, p[2])
        if before then slip = min(slip, sqrt((p[1] - before[i][1])^2 + (p[3] - before[i][3])^2)) end
    end
    sole.planted = self.motion.gait.feet[index].planted
    self.soles[index] = sole
    return low, before and before.planted and sole.planted and slip or 0, sole.planted
end

return Figure
