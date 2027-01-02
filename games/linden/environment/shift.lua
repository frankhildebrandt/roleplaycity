-- A chosen time of day on top of the calendar. The island clock runs there, goes on at its usual pace and later runs
-- back. It never jumps, so the sun and the shadows move past like in a time lapse that starts and stops gently.
local Shift = {day = 86400, fastest = 900}
Shift.__index = Shift

function Shift.new()
    return setmetatable({from = 0, goal = 0, start = 0, duration = 0}, Shift)
end

-- How far the clock is ahead of the calendar, and how many seconds it gains per second.
function Shift:read(seconds)
    local age = seconds - self.start
    if age >= self.duration then return self.goal, 0 end
    local t, way = age / self.duration, self.goal - self.from
    return self.from + way * t * t * (3 - 2 * t), way * 6 * t * (1 - t) / self.duration
end

-- How many seconds the way to this offset takes at least.
function Shift:span(goal, duration, seconds)
    return math.max(duration, math.abs(goal - self:read(seconds)) / Shift.fastest)
end

-- Run to this offset and return how long that takes. An offset of more than a day moves back by one together with the
-- way there, so it cannot grow for ever. That changes the date, but neither the hour nor the way.
function Shift:set(goal, duration, seconds)
    duration = self:span(goal, duration, seconds)
    local excess = math.abs(goal) > Shift.day and (goal > 0 and Shift.day or -Shift.day) or 0
    self.from, self.goal, self.start, self.duration = self:read(seconds) - excess, goal - excess, seconds, duration
    return duration
end

-- The nearest offset at which the calendar shows this second of the day.
function Shift.nearest(calendar, second, offset)
    local day = Shift.day
    return offset + (second - calendar - offset + day / 2) % day - day / 2
end

return Shift
