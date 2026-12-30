local abs, max, min = math.abs, math.max, math.min
local rate, delay, bridge = 60, 5, 30
local Timeline = {delay = delay}
Timeline.__index = Timeline

-- Follow the server's ticks evenly although packets arrive early or late. What happens on the screen lies one sample
-- and a small reserve behind, so the next place of a moving object is usually known before it gets there.
function Timeline.new()
    return setmetatable({}, Timeline)
end

function Timeline:arrive(tick)
    local gap = self.tick and tick - self.tick
    if not gap or abs(gap) > bridge then
        self.tick, self.shown = tick, tick - delay
    else
        self.tick = self.tick + max(-1, min(1, 0.1 * gap))
    end
end

-- Return the span of ticks that passes with this frame. It never runs backwards.
function Timeline:advance(dt)
    if not self.tick then return 0, 0 end
    self.tick = self.tick + dt * rate
    local from = self.shown
    self.shown = max(from, self.tick - delay)
    return from, self.shown
end

return Timeline
