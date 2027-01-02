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

-- Run to this offset. A long way takes at least as long as the fastest mean pace needs.
function Shift:set(goal, duration, seconds)
    local from = self:read(seconds)
    self.from, self.goal, self.start = from, goal, seconds
    self.duration = math.max(duration, math.abs(goal - from) / Shift.fastest)
end

-- The nearest offset at which the calendar shows this second of the day, at most one day away from the calendar.
function Shift.nearest(calendar, second, offset)
    local day = Shift.day
    local goal = offset + (second - calendar - offset + day / 2) % day - day / 2
    if math.abs(goal) > day then goal = goal - (goal > 0 and day or -day) end
    return goal
end

return Shift
