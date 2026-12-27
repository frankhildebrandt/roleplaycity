local Gait = {}
Gait.__index = Gait
local sin, cos, pi = math.sin, math.cos, math.pi
local min, max, acos, atan = math.min, math.max, math.acos, math.atan2

local function smooth(t)
    t = min(1, max(0, t))
    return t * t * (3 - 2 * t)
end

-- Resolve each ankle against its own bind pose, including the small bend in the resting knee.
local function measure(pose, side, sign)
    local hx, hip, hz = pose:pivot("thigh_" .. side)
    local _, knee, kz = pose:pivot("calf_" .. side)
    local ax, ankle, az = pose:pivot("foot_" .. side)
    local _, ball, bz = pose:pivot("ball_" .. side)
    return {
        side = side, sign = sign, hip = hip, ankle = ankle, ball = ball, toe = bz - az, lead = hz - az,
        span = ax - hx, yaw = -sign * 0.055,
        upper = math.sqrt((hip - knee)^2 + (hz - kz)^2), lower = math.sqrt((knee - ankle)^2 + (kz - az)^2),
        thigh = atan(hz - kz, hip - knee), calf = atan(kz - az, knee - ankle),
    }
end

function Gait.new(pose)
    local left, right = measure(pose, "l", -1), measure(pose, "r", 1)
    return setmetatable({pose = pose, left = left, right = right, phase = 0,
                         scale = (left.upper + left.lower) / 0.88}, Gait)
end

-- Match ground speed through the stance and round the return path at both ends of a stride.
local function step(leg, phase, stride, contact, move, run)
    local stance = phase / contact
    local swing = max(0, (phase - contact) / (1 - contact))
    local recovery = smooth(swing) + 2.4 * (swing * (1 - swing))^2 * (1 - 2 * swing)
    local forward = stride * (0.39 * contact - phase + recovery)
    local heel, toe = 0.23 - 0.12 * run, 0.64 + 0.18 * run
    local angle = heel * (1 - smooth(stance / 0.29)) - toe * smooth((stance - 0.56) / 0.44)
    angle = angle + (heel + toe) * smooth((swing - 0.17) / 0.73)
    angle = move * (angle - (0.20 + 0.19 * run) * sin(pi * swing)^2)
    local arc = sin(pi * swing)^1.2
    local lift = move * arc * (0.113 + 0.21 * run) * (1 + 0.31 * cos(pi * swing))
    local pivot = angle < 0 and leg.toe or 0.052
    local radius = leg.ankle - (angle < 0 and leg.ball or 0)
    local height = leg.ankle + radius * (cos(angle) - 1) + pivot * sin(angle) + lift
    local roll = radius * sin(angle) + pivot * (1 - cos(angle))
    local bend = max(0, -angle) * (1 - smooth(swing / 0.30))
    return forward - cos(leg.yaw) * roll, height, angle, bend, sin(leg.yaw) * roll
end

-- Ease into full extension instead of snapping the knee straight at the reach limit.
local function reach(distance, limit)
    local soft = 0.019
    if distance <= limit - soft then return distance end
    return limit - soft * math.exp((limit - soft - distance) / soft)
end

local function solve(pose, leg, forward, drop, pitch, bend, lateral)
    local vertical = math.sqrt(max(0, drop^2 + lateral^2 - leg.span^2))
    local roll = atan(lateral, drop) - atan(leg.span, vertical)
    local a, b = leg.upper, leg.lower
    local distance = reach(math.sqrt(forward^2 + vertical^2), a + b)
    local hip = atan(forward, vertical) + acos(min(1, (distance^2 + a*a - b*b) / (2 * a * distance)))
    local knee = -acos(min(1, max(-1, (distance^2 - a*a - b*b) / (2 * a * b))))
    local thigh = hip - leg.thigh
    local calf = knee - leg.calf + leg.thigh
    pose:rotate("thigh_" .. leg.side, thigh, 0, 0)
    pose:turn("thigh_" .. leg.side, 0, 0, roll)
    pose:rotate("calf_" .. leg.side, calf, 0, 0)
    pose:rotate("foot_" .. leg.side, pitch, leg.yaw, 0)
    pose:turn("foot_" .. leg.side, -thigh - calf, 0, -roll)
    pose:rotate("ball_" .. leg.side, bend, 0, 0)
end

function Gait:leg(leg, phase, offset, seated)
    local forward, height, angle, bend, side = step(leg, phase, self.stride, self.contact, self.move, self.run)
    forward = forward + leg.lead + 0.032 * leg.sign * (1 - self.move)
    forward = forward + (leg.upper - leg.lead) * seated
    local lateral = leg.sign * (0.042 - 0.062 * self.move + 0.012 * seated)
    solve(self.pose, leg, forward, leg.hip + offset - height, angle, bend, lateral + side)
end

function Gait:apply(speed, distance, seated, seatHeight)
    local move = min(1, speed / 2.4) * (1 - seated)
    local run = smooth((speed - 3.25) / 2.55) * (1 - seated)
    self.move, self.run = move, run
    local pace = 1.55 + 0.48 * min(1, speed / 3.25)
    local stride = pace + 1.17 * run
    self.contact = (0.50 - 0.10 * move) * pace / stride
    self.stride = stride * self.scale * move
    if self.stride > 0.02 then self.phase = (self.phase + distance / self.stride) % 1 end
    local bounce = cos(4 * pi * (self.phase - self.contact * 0.45))
    local offset = -self.scale * (0.006 + move * (0.072 + (0.029 + 0.041 * run) * bounce))
    offset = offset * (1 - seated) - seatHeight * seated
    self:leg(self.left, self.phase, offset, seated)
    self:leg(self.right, (self.phase + 0.5) % 1, offset, seated)
    return offset
end

return Gait
