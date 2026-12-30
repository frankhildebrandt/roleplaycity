local Weather = {}
Weather.__index = Weather

-- Cloud coverage, rainfall, fog, surface moisture and thunder. Roads dry later than the sky clears.
Weather.types = {
    sun = {0.17, 0, 0.035, 0, 0},
    clouds = {0.76, 0, 0.13, 0.08, 0},
    rain = {1, 1, 0.44, 1, 0},
    fog = {0.72, 0, 1, 0.64, 0},
    storm = {1, 1, 0.36, 1, 1},
}
local types = Weather.types

function Weather.mix(a, b, t)
    t = math.max(0, math.min(1, t))
    local result = {}
    for i = 1, 5 do result[i] = a[i] + (b[i] - a[i]) * t end
    return result
end

-- Ease the weather front once. Clients interpolate successive samples linearly.
local function transition(a, b, t)
    if t <= 0 then return a end
    if t >= 1 then return b end
    return Weather.mix(a, b, t * t * (3 - 2 * t))
end

function Weather.new(rule)
    local length = 0
    assert(rule.fadeSeconds > 0 and #rule.sequence > 0, "Expected a weather sequence and a positive fade time")
    for _, step in ipairs(rule.sequence) do
        assert(types[step[1]] and step[2] >= rule.fadeSeconds and step[2] < math.huge, "Invalid weather step")
        length = length + step[2]
    end
    return setmetatable({rule = rule, length = length}, Weather)
end

function Weather:automatic(seconds)
    local sequence, fade = self.rule.sequence, self.rule.fadeSeconds
    local t = seconds % self.length
    for i, step in ipairs(sequence) do
        t = t - step[2]
        if t < 0 then return transition(types[step[1]], types[sequence[i % #sequence + 1][1]], 1 + t / fade) end
    end
end

function Weather:read(seconds)
    if not self.change then return self:automatic(seconds) end
    local change = self.change
    local goal = types[change.name] or self:automatic(seconds)
    if seconds >= change.start + change.duration then return goal end
    return transition(change.from, goal, (seconds - change.start) / change.duration)
end

-- A chosen weather rules everywhere, so it takes the share of the cells that cross the islands.
function Weather:share(seconds)
    local change = self.change
    if not change then return 1 end
    local goal = change.name == "auto" and 1 or 0
    if seconds >= change.start + change.duration then return goal end
    return change.share + (goal - change.share) * (seconds - change.start) / change.duration
end

-- Interrupt even a running transition from its current values. "auto" rejoins the timeline.
function Weather:set(name, duration, seconds)
    duration = duration or self.rule.fadeSeconds
    assert((types[name] or name == "auto") and duration >= 0 and duration < math.huge, "Invalid weather override")
    self.change = {from = self:read(seconds), share = self:share(seconds), start = seconds, name = name,
                   duration = duration}
end

return Weather
