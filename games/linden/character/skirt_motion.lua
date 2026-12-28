local Hem = {}
Hem.__index = Hem
local min, max = math.min, math.max
local damping, frequency = 6, 10
local stiffness = damping^2 + frequency^2

-- Fitted cuts, denim and loaded pockets carry less free cloth.
local flex = {[2] = 0.38, [4] = 0.42, [6] = 0.48, [9] = 0.64, [10] = 0.35, [12] = 0.61, [17] = 0.76, [19] = 0.72}

function Hem.new(index, cut)
    return setmetatable({
        index = index, flex = flex[cut] or 1, side = 0, trail = 0, twist = 0, dx = 0, dz = 0, spin = 0,
    }, Hem)
end

-- Exact damped spring step. The three modes share the same decay and phase.
local function spring(x, v, target, c, s)
    local offset = x - target
    return target + (c + damping*s) * offset + s*v, (c - damping*s) * v - stiffness*s * offset
end

-- Advance only on a new pose. An abrupt stop carries the fabric forward, a turn leaves it behind.
function Hem:update(batch, motion, speed)
    local time = motion.time
    if time == self.time then return end
    speed = min(7.6, max(0, speed))
    local dt, change = time - (self.time or time), speed - (self.speed or speed)
    self.time, self.speed = time, speed
    local turn = motion.root.shift.turn
    local snap = dt <= 0 or dt > 0.25 or motion.seated == 1
    if not snap and (speed > 0 or turn ~= 0 or change ~= 0) then self.endTime = time + 1.8 end
    if not self.endTime then return end
    if snap or time >= self.endTime then
        self.endTime = nil
        self.side, self.trail, self.twist, self.dx, self.dz, self.spin = 0, 0, 0, 0, 0, 0
        batch:drape(self.index, 0, 0, 0)
        return
    end
    local rate = max(-4, min(4, turn / dt))
    local step = motion.gait.move * math.sin(motion.frame.phase)
    local decay = math.exp(-damping * dt)
    local c, s = decay * math.cos(frequency * dt), decay * math.sin(frequency * dt) / frequency
    local sway = 0.051 * step + 0.017 * rate * min(1, speed / 2)
    local impulse = 0.45 * max(-4, min(4, change))
    self.side, self.dx = spring(self.side, self.dx, sway, c, s)
    self.trail, self.dz = spring(self.trail, self.dz + impulse, 0.005 * speed, c, s)
    self.twist, self.spin = spring(self.twist, self.spin, 0.12 * step - 0.093 * rate, c, s)
    local amount = self.flex * (1 - motion.seated)
    batch:drape(self.index, self.side * amount, self.trail * amount, self.twist * amount)
end

return Hem
