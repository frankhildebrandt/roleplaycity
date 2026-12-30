local Hem = {}
Hem.__index = Hem
local min, max = math.min, math.max
local damping, frequency = 6, 10
local stiffness = damping^2 + frequency^2

-- Fitted cuts, denim and loaded pockets carry less free cloth.
local flex = {
    skirt = {[2] = 0.38, [4] = 0.42, [6] = 0.48, [9] = 0.64, [10] = 0.35, [12] = 0.61,
             [17] = 0.76, [19] = 0.72, [23] = 0.44, [24] = 0.57, [25] = 0.35, [26] = 0.61, [31] = 0.72,
             [32] = 0.42, [34] = 0.42, [35] = 0.55, [36] = 0.64, [39] = 0.48, [41] = 0.44, [50] = 0.60},
    dress = {[3] = 0.40, [10] = 0.46, [16] = 0.52, [25] = 0.55, [27] = 0.45, [37] = 0.38, [38] = 0.38,
             [41] = 0.38, [56] = 0.62, [59] = 0.38, [60] = 0.60, [61] = 0.55, [71] = 0.45, [73] = 0.45,
             [78] = 0.60, [79] = 0.60, [84] = 0.46, [85] = 0.65, [87] = 0.60, [90] = 0.55, [91] = 0.42,
             [94] = 0.65, [97] = 0.55, [98] = 0.65, [105] = 0.60, [119] = 0.52, [120] = 0.40},
    swim = {},
    costume = {},
}

-- Shoulder pitch above a plain panel, in radians. A short hem ends before the fingertips.
local folds = {[2] = -0.045, [3] = 0.029, [4] = -0.02, [7] = 0.036, [10] = -0.01,
               [11] = 0.010, [13] = 0.008, [14] = 0.012, [15] = 0.006, [16] = 0.044, [20] = 0.023, [21] = 0.012,
               [22] = 0.034}

-- The cloth lies on the thigh, so the hands come down with it. A round figure fills that space and
-- finally lifts them.
local settled = 0.105

-- Fit the resting arm once per outfit. Wider elbows shift support from the fingertips towards
-- the wrist. Raised knees also lift the fold underneath the outer forearm.
function Hem.armRest(look, motion)
    local leg, foot = motion.gait.legs[1], motion.gait.feet[1]
    local slope = (foot.height + leg.lower - (leg.height + leg.hy - motion.drop)) / leg.upper
    local lap, fold = motion.frame.lap or 0, motion.skirt == "skirt" and folds[look.skirt] or 0
    local tip = look.body == 1 and 0.044 + fold + slope - 0.65 * lap or 0.016 + 2 * fold + 0.87 * (slope - lap)
    local wrist = 0.046 + 0.3 * max(0, fold) + 0.4 * (slope - lap)
    local round = max(0, look.fullness - 5) / 4
    local width = max(round, 12 * motion.track)
    local outside = wrist > tip and width or min(1, max(0, 8 * motion.clearance - 1))
    local fit = 0.003 * (look.build - 5) - 0.12 * round + 2.1 * motion.track - 0.75 * motion.clearance
    local ridge = max(0, slope) * min(0.55, 2.5 * motion.clearance)
    return {pitch = tip + (wrist - tip) * outside + fit + ridge - settled * (1 - min(1, width) - (look.body == 1 and 3 or 5) * max(0, round - 0.5))}
end

-- One spring per actor. Open cuffs and trouser legs carry their own compliance on the mesh.
function Hem.new(index, slot, cut, border, loose)
    return setmetatable({
        index = index, border = border, loose = loose, flex = slot and flex[slot][cut] or 1,
        side = 0, trail = 0, twist = 0, dx = 0, dz = 0, spin = 0,
    }, Hem)
end

-- Exact damped spring step. The three modes share the same decay and phase.
local function spring(x, v, target, c, s)
    local offset = x - target
    return target + (c + damping*s) * offset + s*v, (c - damping*s) * v - stiffness*s * offset
end

-- Root motion is already in the actor's frame. Walking in place uses the forward axis.
local function headwind(shift, speed)
    if speed == 0 then return 0, 0 end
    if (shift.travel or 0) <= 0 then return 0, speed end
    local distance = math.sqrt(shift.x^2 + shift.z^2)
    if distance < 0.0001 then return 0, speed end
    return -speed * shift.x / distance, -speed * shift.z / distance
end

local function hang(self, batch, side, trail, twist)
    if self.loose then
        for _, index in ipairs(self.loose) do batch:drape(index, side, trail, twist) end
    end
    if not self.index then return end
    side, trail, twist = side * self.flex, trail * self.flex, twist * self.flex
    batch:drape(self.index, side, trail, twist)
    if self.border then batch:drape(self.border, side, trail, twist) end
end

-- Advance only on a new pose. An abrupt stop carries the fabric forward, a turn leaves it behind.
function Hem:update(batch, motion, speed)
    local time = motion.time
    if time == self.time then return end
    speed = min(7.6, max(0, speed))
    local dt, turn = time - (self.time or time), motion.root.shift.turn
    local x, z = headwind(motion.root.shift, speed)
    local ax, az = x - (self.x or x), z - (self.z or z)
    self.time, self.x, self.z = time, x, z
    local snap = dt <= 0 or dt > 0.25 or motion.seated == 1
    if not snap and (speed > 0 or turn ~= 0 or ax ~= 0 or az ~= 0) then self.endTime = time + 1.8 end
    if not self.endTime then return end
    if snap or time >= self.endTime then
        self.endTime = nil
        self.side, self.trail, self.twist, self.dx, self.dz, self.spin = 0, 0, 0, 0, 0, 0
        hang(self, batch, 0, 0, 0)
        return
    end
    local rate = max(-4, min(4, turn / dt))
    local step = motion.gait.move * math.sin(motion.frame.phase)
    local decay = math.exp(-damping * dt)
    local c, s = decay * math.cos(frequency * dt), decay * math.sin(frequency * dt) / frequency
    local sway = 0.051 * step + 0.017 * rate * min(1, speed / 2)
    local impulse = 0.45 * min(1, 4 / math.sqrt(max(1, ax*ax + az*az)))
    self.side, self.dx = spring(self.side, self.dx + impulse * ax, sway + 0.005 * x, c, s)
    self.trail, self.dz = spring(self.trail, self.dz + impulse * az, 0.005 * z, c, s)
    self.twist, self.spin = spring(self.twist, self.spin, 0.12 * step - 0.093 * rate, c, s)
    local amount = 1 - motion.seated
    hang(self, batch, self.side * amount, self.trail * amount, self.twist * amount)
end

return Hem
