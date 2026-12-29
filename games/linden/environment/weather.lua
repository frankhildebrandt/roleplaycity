local Weather = {}
Weather.__index = Weather

-- Cloud coverage, rainfall, fog, surface moisture and thunder. Roads dry later than the sky clears.
local types = {
    sun = {0.17, 0, 0.035, 0, 0},
    clouds = {0.76, 0, 0.13, 0.08, 0},
    rain = {1, 1, 0.44, 1, 0},
    fog = {0.72, 0, 1, 0.64, 0},
    storm = {1, 1, 0.36, 1, 1},
}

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

-- Every seed draws its own thunderstorms, so a new start of the server does not repeat them.
function Weather.new(rule, seed)
    local length = 0
    assert(rule.fadeSeconds > 0 and #rule.sequence > 0, "Expected a weather sequence and a positive fade time")
    for _, step in ipairs(rule.sequence) do
        assert(types[step[1]] and step[2] >= rule.fadeSeconds and step[2] < math.huge, "Invalid weather step")
        assert(not step[3] or step[1] == "rain" and step[3] >= 0 and step[3] <= 1, "Only rain can grow into a storm")
        length = length + step[2]
    end
    return setmetatable({rule = rule, length = length, seed = seed or 0}, Weather)
end

-- The weather of a step in one run through the sequence.
function Weather:kind(index, run)
    local name, _, storms = unpack(self.rule.sequence[index])
    local draw = (math.sin(run * 12.9898 + index * 78.233 + self.seed % 9973 * 0.6180) * 43758.5453) % 1
    return types[draw < (storms or 0) and "storm" or name]
end

function Weather:automatic(seconds)
    local sequence, fade = self.rule.sequence, self.rule.fadeSeconds
    local run, t = math.floor(seconds / self.length), seconds % self.length
    for i, step in ipairs(sequence) do
        t = t - step[2]
        if t < 0 then
            local last = i == #sequence
            local coming = self:kind(last and 1 or i + 1, last and run + 1 or run)
            return transition(self:kind(i, run), coming, 1 + t / fade)
        end
    end
end

function Weather:read(seconds)
    if not self.change then return self:automatic(seconds) end
    local change = self.change
    local goal = types[change.name] or self:automatic(seconds)
    if seconds >= change.start + change.duration then return goal end
    return transition(change.from, goal, (seconds - change.start) / change.duration)
end

-- Interrupt even a running transition from its current values. "auto" rejoins the timeline.
function Weather:set(name, duration, seconds)
    duration = duration or self.rule.fadeSeconds
    assert((types[name] or name == "auto") and duration >= 0 and duration < math.huge, "Invalid weather override")
    self.change = {from = self:read(seconds), start = seconds, name = name, duration = duration}
end

return Weather
