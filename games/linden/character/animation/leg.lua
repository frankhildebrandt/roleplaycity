local Rotation = require("games.linden.character.animation.rotation")
local Leg = {}
Leg.__index = Leg
local sin, cos, sqrt, exp, acos, atan = math.sin, math.cos, math.sqrt, math.exp, math.acos, math.atan2
local min, max = math.min, math.max

-- Measure one leg in the bind pose, including the small bend of the resting knee.
function Leg.new(pose, side, sign)
    local px, py, pz = pose:pivot("pelvis")
    local hx, hy, hz = pose:pivot("thigh_" .. side)
    local _, ky, kz = pose:pivot("calf_" .. side)
    local ax, ay, az = pose:pivot("foot_" .. side)
    return setmetatable({
        pose = pose, sign = sign, height = py, depth = pz, hx = hx - px, hy = hy - py, hz = hz - pz, span = ax - hx,
        upper = sqrt((hy - ky)^2 + (hz - kz)^2), lower = sqrt((ky - ay)^2 + (kz - az)^2),
        front = atan(hz - kz, hy - ky), back = atan(kz - az, ky - ay),
        thigh = "thigh_" .. side, calf = "calf_" .. side, foot = "foot_" .. side, ball = "ball_" .. side,
    }, Leg)
end

-- Ease into full extension instead of snapping the knee straight at the reach limit.
local function reach(distance, limit)
    local soft = 0.005
    if distance <= limit - soft then return distance end
    return limit - soft * exp((limit - soft - distance) / soft)
end

local function rotate(pose, joint, q)
    local pitch, yaw, roll = Rotation.angles(q)
    pose:rotate(joint, pitch, yaw, roll)
end

local thigh, shank, sole, turn = Rotation.new(), Rotation.new(), Rotation.new(), Rotation.new()

-- Reach an ankle below the turned pelvis. The knee points along its own heading, and an airborne foot
-- hangs from the shank instead of keeping its angle to the ground.
function Leg:solve(ankle, pelvis, inverse, offset)
    local pose = self.pose
    local hx, hy, hz = Rotation.apply(pelvis, self.hx, self.hy, self.hz)
    local x, z = ankle.x - hx, ankle.z - hz - self.depth
    local drop = self.height + hy + offset - ankle.y
    local c, s = cos(ankle.knee), sin(ankle.knee)
    local lateral, forward = x * c - z * s, -(x * s + z * c)
    local vertical = sqrt(max(0, drop*drop + lateral*lateral - self.span^2))
    local roll = atan(lateral, drop) - atan(self.span, vertical)
    local a, b = self.upper, self.lower
    local distance = reach(sqrt(forward*forward + vertical*vertical), a + b)
    local hip = atan(forward, vertical) + acos(max(-1, min(1, (distance^2 + a*a - b*b) / (2 * a * distance))))
    local knee = -acos(max(-1, min(1, (distance^2 - a*a - b*b) / (2 * a * b))))
    local lift, bend = hip - self.front, knee - self.back + self.front
    Rotation.euler(turn, 0, ankle.knee, roll)
    Rotation.multiply(thigh, turn, Rotation.around(thigh, 1, 0, 0, lift))
    Rotation.multiply(shank, turn, Rotation.around(shank, 1, 0, 0, lift + bend))
    local pitch = ankle.pitch + (max(ankle.low, lift + bend + ankle.droop) - ankle.pitch) * ankle.free
    Rotation.multiply(sole, Rotation.inverse(shank, shank), Rotation.euler(sole, pitch, ankle.yaw, 0))
    rotate(pose, self.thigh, Rotation.multiply(thigh, inverse, thigh))
    pose:rotate(self.calf, bend, 0, 0)
    rotate(pose, self.foot, sole)
    pose:rotate(self.ball, ankle.bend, 0, 0)
end

return Leg
