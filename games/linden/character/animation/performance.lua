local Dance = require("games.linden.gestures.dance")
local Emotes = require("games.linden.character.animation.emotes")
local Performance = {}
Performance.__index = Performance
local min, max = math.min, math.max
local none = {}
-- A dance also moves the hips: "transfer" to the side, "push" ahead, "dip" down, then the turns "twist", "sway" and
-- "tilt" of the pelvis. "lean" bends the waist to the side, "arch" lifts the breastbone. "spin" turns the whole
-- figure, in radians to the left, and counts on from the start of the dance.
local traits = {"bow", "chest", "pitch", "yaw", "roll", "smile", "brow", "squint", "still", "shrug", "transfer", "dip",
                "push", "twist", "sway", "tilt", "lean", "arch", "spin"}
local goal = {}

-- The short way back from a turn.
local function around(angle)
    return (angle + math.pi) % (2 * math.pi) - math.pi
end

local function smooth(t)
    return t * t * (3 - 2 * t)
end

local function towards(value, target, step)
    if value < target then return min(target, value + step) end
    return max(target, value - step)
end

function Performance.new()
    local self = setmetatable({emote = none, weight = 0, time = 0, left = 0, remaining = 0, rise = 0,
                               past = 0, fade = 0, device = 0, phone = 0, load = 0, lifted = 0, width = 0, wound = 0,
                               from = {}, previous = {}, speed = {}}, Performance)
    for _, name in ipairs(traits) do self[name], self.from[name], self.speed[name] = 0, 0, 0 end
    return self
end

-- Keep the interrupted performance for one return stroke, including a change during a previous return.
local function interrupt(self, dt)
    self.fresh = self.remaining > dt + 0.001 or self.past > 0 or self.emote.sustain and self.weight > 0
    if not self.fresh then return end
    local height = max(self.weight, self.fade)
    self.release = (self.emote.release or 0.46) * (0.74 + 0.26 * height)
    self.past, self.interval = 1, self.dt > 0 and self.dt or 1
    self.freeArms = 1 - self.load
    self.freeChest = self.freeArms * (1 - smooth(self.device))
    for _, name in ipairs(traits) do
        self.from[name], self.speed[name] = self[name], self[name] - self.previous[name]
    end
    self.from.spin, self.speed.spin = around(self.spin), around(self.speed.spin)
end

-- Run between snapshots. A late join samples the stroke at its actual age. If an existing actor
-- first receives a short remainder, use the return arc throughout the overlapping lift and descent.
-- Extending a wave or applause moves only the end of the clip and preserves the beat. A dance stretches the
-- countdown of two seconds over one pass of its loop. Its clock runs at the usual tempo of the dance, and "pace" tells
-- how much faster the floor is. Raised hands stay up as long as the server holds the clock at "held".
local function perform(self, state, dt, player)
    local left = state.wave or 0
    local chosen = left > 0 and (Emotes[state.emote or 1] or Emotes[Dance.first]) or none
    local period = chosen.period or 2
    left = left * period / 2
    if chosen.lasts and player and not chosen.lasts(player) then chosen, left = none, 0 end
    self.pace = chosen.sustain and state.tempo and state.tempo / chosen.tempo or 1
    local again, snap = left > self.left + 0.10, dt >= 0.25
    self.fresh = false
    if snap or chosen ~= self.emote or again and not chosen.loop then
        if snap then self.past = 0 else interrupt(self, dt) end
        self.emote, self.time, self.remaining = chosen, period - left, left
        self.rise, self.wound = 0, 0
        self.lowering = not snap and chosen ~= none and not chosen.sustain and left < chosen.span + chosen.release
        -- Newly visible dancers are already in the loop, even at the exact start of a bar.
        if snap and chosen.sustain then self.time = self.time + period end
    elseif chosen.sustain then
        -- Follow the clock of the loop across lost packets without replaying the lift at each wrap.
        local step = dt * self.pace
        if left ~= self.left then
            local drift = (1.5 * period - left - self.time - step) % period - period / 2
            step = step + max(-0.2 * dt, min(0.2 * dt, drift))
        end
        self.time, self.remaining = self.time + step, left
        -- A link keeps its last moment until the next dance arrives from the server.
        if chosen.once then self.time = min(self.time, period - 0.001) end
    elseif chosen ~= none then
        local step = dt
        if again then
            if self.lowering then
                interrupt(self, dt)
                self.rise, self.lowering = 0, false
            end
            self.remaining = left
        else
            if left < self.remaining - dt - 0.04 then step = 1.4 * dt end
            self.remaining = max(chosen.held and math.abs(left - chosen.held) < 0.01 and left or 0, self.remaining - step)
        end
        self.time = self.time + step
    end
    self.left, self.dt, self.coast = left, dt, 0
    if self.past > 0 then
        self.past = max(0, self.past - dt / self.release)
        local elapsed = (1 - self.past) * self.release
        self.coast = elapsed / self.interval * max(0, 1 - elapsed / 0.15)^2
    end
    self.fade = smooth(self.past)
    if chosen == none then self.weight, self.progress = 0, 0 return end
    self.rise = min(1, self.time / chosen.span, self.rise + dt / chosen.span)
    local fall = chosen.sustain and 1 or min(1, self.remaining / chosen.release)
    self.lowering = self.lowering or fall < 1
    self.progress = self.rise * fall
    self.weight = smooth(self.progress)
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

-- A new grip also takes precedence over an interrupted stroke. Only take away the part of the
-- movement lost since the interruption, so a partially lifted object never causes a jump.
local function remaining(free, initial)
    if initial == 0 then return 0 end
    local ratio = min(1, free / initial)
    return ratio * (2 - ratio)
end

-- The face can react before the hands arrive and settle after they let go. A handset or a load keeps the
-- chest quiet. The free arm and the head still respond.
function Performance:update(state, factor, width, dt, upright, player)
    perform(self, state, dt, player)
    carry(self, state, factor, width, dt)
    self.upright = towards(self.upright or upright, upright, dt / 0.52)
    self.device = towards(self.device, state.device and 1 or 0, dt / 0.36)
    local phone = state.device == 1 or state.device == 3
    self.phone = towards(self.phone, phone and 1 or 0, dt / 0.46)
    local free = (1 - smooth(self.device)) * (1 - self.load)
    local chest = 0
    if self.fade > 0 then
        self.reach = remaining(1 - self.load, self.freeArms)
        chest = remaining(free, self.freeChest)
    end
    for _, name in ipairs(traits) do goal[name] = 0 end
    if self.weight > 0 then
        local emote = self.emote
        emote.move(goal, self.time)
        self.wound = self.wound + around(goal.spin - self.wound)
        goal.spin = self.wound
        goal.still = emote.still and 1 or 0
        goal.bow, goal.chest = goal.bow * self.upright * free, goal.chest * free
    end
    local strength = smooth(min(1, self.progress * 1.65))
    for _, name in ipairs(traits) do
        local leaving = self.from[name] + self.coast * self.speed[name]
        if name == "bow" or name == "chest" then leaving = leaving * chest end
        self.previous[name] = self[name]
        self[name] = leaving * self.fade + goal[name] * strength * (1 - self.fade)
    end
    self.still = min(1, max(0, self.still))
end

return Performance
