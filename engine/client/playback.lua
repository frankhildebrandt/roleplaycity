local Playback = {bridge = 15}
Playback.__index = Playback
local min, max, abs, pi = math.min, math.max, math.abs, math.pi

local rate = 60

function Playback.new()
    return setmetatable({views = {}, clock = 0, age = 0, interval = 3}, Playback)
end

-- Run evenly against the irregular arrival of snapshots. The clock catches up gently, starts over after a long
-- silence and never passes the latest snapshot, so nobody moves further than the server confirmed.
local function advance(self, latest, dt, delay)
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
    local gap = views[1] and tick - views[#views].tick
    if gap == 2 or gap == 3 then self.interval = gap end
    local delay = self.interval == 3 and 4.5 or 2.4 + dt * rate * 0.5
    if not views[1] then self.clock = tick - delay end
    self.age = self.age + dt * rate
    if not views[1] or tick > views[#views].tick then
        views[#views + 1], self.age = {tick = tick, states = states}, 0
    end
    advance(self, tick, dt, delay)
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

-- The ground may drop away between two places, as beyond the edge of a roof. Blend the true height then.
local function hover(a, b, t, state, x, z, ground)
    local from, to = lift(a), lift(b)
    if not ground or from + to == 0 then return from + (to - from) * t end
    from, to = from + ground(a, a.x, a.z), to + ground(b, b.x, b.z)
    return max(0, from + (to - from) * t - ground(state, x, z))
end

-- Read position, heading, speed and height above the ground between two confirmed places. The height belongs to the
-- ground under the given state.
function Playback:sample(id, since, state, ground)
    local before, after = around(self, id, since)
    local a, b = before.states[id], after.states[id]
    local t = after == before and 0 or max(0, (self.clock - before.tick) / (after.tick - before.tick))
    local turn = (b.yaw - a.yaw + pi) % (2 * pi) - pi
    local x, z = a.x + (b.x - a.x) * t, a.z + (b.z - a.z) * t
    return x, z, a.yaw + turn * t, a.speed + (b.speed - a.speed) * t, hover(a, b, t, state or b, x, z, ground)
end

return Playback
