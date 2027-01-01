local min, max, abs, exp = math.min, math.max, math.abs, math.exp

local function smooth(t)
    t = min(1, max(0, t))
    return t * t * (3 - 2 * t)
end

-- Close the feet after a stop or a turn on the spot. Returns the extra cycles per second.
local function fidget(self, speed)
    if speed >= 0.3 then return 0 end
    local left, right = self.feet[1], self.feet[2]
    if not left.planted or not right.planted then return 1.5 * (1 - speed / 0.3) end
    local strayed = max(left:strayed(self), right:strayed(self))
    self.restless = strayed > (self.restless and 0.25 or 1)
    return self.restless and 3 * (1 - speed / 0.3) or 0
end

-- Set off with the foot further behind. After a change of speed or course, hurry or wait until the cycle fits
-- the standing foot again. Returns the pace of the cycle against the distance covered.
local function adapt(self, speed)
    local left, right = self.feet[1], self.feet[2]
    local still = speed < 0.3
    if self.still and not still and left.planted and right.planted then
        local a, b = left:moment(self), right:moment(self)
        self.phase = min(0.09, max(0, min(a, b))) + (a > b and 0.5 or 0)
        left.phase, right.phase = self.phase, (self.phase + 0.5) % 1
    end
    self.still = still
    if still or left.planted == right.planted then return 1 end
    local foot = left.planted and left or right
    return max(0.4, min(3, 1 + 6 * (foot:moment(self) - foot.phase)))
end

-- When displacement disagrees with the heading, shorten and widen steps even before the hips start rotating.
local function corner(self, shift, dt, snap)
    local rate = snap and 0 or shift.turn / dt
    local side = shift.travel > 0.04 * dt and smooth((shift.z / shift.travel + 0.98) / 0.70) or 0
    local pivot = max(side, smooth((abs(rate) - 0.2) / 3.2))
    self.pivot = snap and 0 or self.pivot + (pivot - self.pivot) * (1 - exp(-9 * dt))
    self.lead = max(-0.34, min(0.34, rate * 0.082))
    return rate, pivot
end

-- Steps to the side and backwards are shorter than steps ahead.
local function reach(self)
    return 1 - 0.42 * min(1, self.x^2) - 0.18 * max(0, self.z)
end

-- Put a foot down on every beat of a dance, whichever foot is closer. Returns the cycles of this frame.
local function march(self, dt)
    local steps = self.cadence * dt
    local gap = (self.beat / 2 - self.phase + 0.25) % 0.5 - 0.25
    return max(0.55 * steps, min(1.6 * steps, gap))
end

-- Advance the cycle by the distance covered, so the stride length follows the speed. Course and pace of the next
-- footprints change smoothly. On stairs, adapt to the slope early enough to pick a tread before landing.
return function(self, speed, shift, dt, snap)
    local follow = snap and 1 or 1 - exp(-7 * dt)
    local slope = not snap and self.feet[1].tread and 1 - exp(-15 * dt) or follow
    if shift.travel > 0 then
        self.x = self.x + (shift.x / shift.travel - self.x) * follow
        self.z = self.z + (shift.z / shift.travel - self.z) * follow
        self.grade = self.grade + (min(0.6, abs(shift.y) / shift.travel) - self.grade) * slope
    end
    self.course = max(-1, min(1, -self.z))
    local pace = self.now.stride * self.scale * (1 - 0.5 * self.grade) * reach(self)
    self.length = pace
    local rate, pivot = corner(self, shift, dt, snap)
    local cycles = speed / pace
    local quicker = min(2.34, 1.7 * pivot + abs(rate) * 0.12)
    local stopped = not snap and shift.travel <= 0.005 * dt
    local extra = snap and 0 or max(fidget(self, speed), quicker - cycles)
    local covered = not stopped and speed > 0 and speed / (cycles + extra) or 0
    self.pace = self.pace + (covered - self.pace) * (stopped and 1 - exp(-13 * dt) or slope)
    if snap and speed < 0.3 then self.phase = 0 end
    local adjust = snap and 1 or adapt(self, speed)
    local steps = shift.travel / pace * (adjust + (1 - adjust) * pivot) + extra * dt
    if self.beat and not snap then
        steps = march(self, dt)
        self.pace = self.pace + (speed / self.cadence - self.pace) * slope
    end
    self.phase = (self.phase + steps) % 1
end
