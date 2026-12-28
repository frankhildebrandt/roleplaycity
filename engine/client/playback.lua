local Playback = {bridge = 15}
Playback.__index = Playback
local min, max, abs, pi = math.min, math.max, math.abs, math.pi

-- The server simulates 60 ticks a second and sends every third. Playing back 4.5 ticks late leaves room for a
-- snapshot that arrives late.
local rate, delay = 60, 4.5

function Playback.new()
    return setmetatable({views = {}, clock = 0, age = 0}, Playback)
end

-- Run evenly against the irregular arrival of snapshots. The clock catches up gently, starts over after a long
-- silence and never passes the latest snapshot, so nobody moves further than the server confirmed.
local function advance(self, latest, dt)
    local behind = latest + self.age - delay - self.clock
    if abs(behind) > 2 * self.bridge then
        self.clock = latest - delay
    else
        local pull = behind * (0.02 + 0.005 * abs(behind))
        self.clock = self.clock + dt * rate * (1 + max(-0.1, min(1, pull)))
    end
    self.clock = min(self.clock, latest)
end

-- Keep the snapshots around the clock. "tick" is the server tick of the latest one.
function Playback:record(states, tick, dt)
    local views = self.views
    if not views[1] then self.clock = tick - delay end
    self.age = self.age + dt * rate
    if not views[1] or tick > views[#views].tick then
        views[#views + 1], self.age = {tick = tick, states = states}, 0
    end
    advance(self, tick, dt)
    while views[2] and views[2].tick <= self.clock do table.remove(views, 1) end
end

-- Tell whether updates have failed to arrive for longer than any delay on the way.
function Playback:waiting()
    return self.age > self.bridge
end

local function lift(state)
    return state.state and state.state.lift or 0
end

-- Find the snapshots of one player on both sides of the clock. Older ones than "since" are out of date.
local function around(self, id, since)
    local before
    for _, view in ipairs(self.views) do
        if view.tick >= since and view.states[id] then
            if before and view.tick > self.clock then return before, view end
            before = view
        end
    end
    return before, before
end

-- Read position, heading, speed and height above the ground between two confirmed places.
function Playback:sample(id, since)
    local before, after = around(self, id, since)
    local a, b = before.states[id], after.states[id]
    local t = after == before and 0 or max(0, (self.clock - before.tick) / (after.tick - before.tick))
    local turn = (b.yaw - a.yaw + pi) % (2 * pi) - pi
    return a.x + (b.x - a.x) * t, a.z + (b.z - a.z) * t, a.yaw + turn * t, a.speed + (b.speed - a.speed) * t,
           lift(a) + (lift(b) - lift(a)) * t
end

return Playback
