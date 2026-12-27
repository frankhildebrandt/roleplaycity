local Emotes = require("games.linden.character.animation.emotes")
local Performance = {}
Performance.__index = Performance
local min, max, abs = math.min, math.max, math.abs
local none = {mood = {}}
-- What a gesture adds to the trunk, the head and the face. "still" keeps the gaze from wandering.
local traits = {"bow", "chest", "pitch", "yaw", "roll", "smile", "brow", "squint", "still"}
local goal = {}

local function smooth(t)
    return t * t * (3 - 2 * t)
end

local function towards(value, target, step)
    if value < target then return min(target, value + step) end
    return max(target, value - step)
end

function Performance.new()
    local self = setmetatable({emote = none, weight = 0, time = 0, left = 0, rise = 0, past = 0, fade = 0,
                               load = 0, lifted = 0, width = 0, from = {}}, Performance)
    for _, name in ipairs(traits) do self[name], self.from[name] = 0, 0 end
    return self
end

-- Follow the countdown with a local clock, so the snapshot rate never shows. A new choice starts at once while the
-- interrupted pose fades. Only looping gestures continue when they are chosen again.
local function perform(self, state, dt)
    local left = state.wave or 0
    local chosen = left > 0 and (Emotes[state.emote or 1] or Emotes[1]) or self.emote
    self.fresh = chosen ~= self.emote or left > self.left + 0.3 and not chosen.loop
    self.left, self.time = left, self.time + dt
    if self.fresh then self.emote, self.rise, self.past = chosen, 0, 1 end
    if self.fresh or left > 0 and abs(self.time - 2 + left) > 0.25 and not chosen.loop then self.time = 2 - left end
    local span = chosen.span or 0.36
    self.rise = towards(self.rise, left > span and 1 or 0, dt / span)
    self.past = towards(self.past, 0, dt / span)
    self.weight, self.fade = smooth(self.rise), smooth(self.past)
end

-- Lift the arms for a load and open the hands to its width, which they keep until it is put down. A factor from
-- outside replaces the built-in transition.
local function carry(self, state, factor, width, dt)
    self.width = towards(self.width, width or self.width, dt)
    if factor then
        self.lifted, self.load = max(0, min(1, factor)), max(0, min(1, factor))
        self.linear = false
        return
    end
    if self.linear == false then
        self.lifted, self.linear = 0.5 - math.sin(math.asin(1 - 2 * self.load) / 3), true
    end
    self.lifted = towards(self.lifted, state.carry and 1 or 0, dt / 0.35)
    self.load = smooth(self.lifted)
end

-- Read the curves and the mood of the current gesture into the shared goal.
local function read(self)
    local emote, mood = self.emote, self.emote.mood
    for _, name in ipairs(traits) do goal[name] = mood[name] or 0 end
    goal.still = emote.still and 1 or 0
    if self.weight == 0 then return end
    if emote.body then goal.bow, goal.chest = emote.body(self.time) end
    if emote.head then goal.pitch, goal.yaw, goal.roll = emote.head(self.time) end
end

-- Bend less while walking, sitting or carrying something.
function Performance:update(state, factor, width, dt, upright)
    perform(self, state, dt)
    carry(self, state, factor, width, dt)
    read(self)
    goal.bow = goal.bow * upright * (1 - 0.6 * self.load)
    for _, name in ipairs(traits) do
        if self.fresh then self.from[name] = self[name] end
        self[name] = goal[name] * self.weight + self.from[name] * self.fade
    end
end

return Performance
