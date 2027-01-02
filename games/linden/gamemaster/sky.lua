-- The weather and the time of day a game master has chosen. Each lasts for a while and then makes way for the usual
-- course again, just as gently as it came.
-- Somebody who takes a change back waits "hurry" seconds at most.
local Sky = {hurry = 30}
Sky.__index = Sky

-- What an order does to the environment. An order that names nothing but the fade gives way to the usual course. The clock
-- returns the seconds it takes, because a long way needs more than a short fade.
local effects = {
    weather = function(environment, order) environment:setWeather(order.sky or "auto", order.fade) end,
    clock = function(environment, order) return environment:setHour(order.time and order.time / 60, order.fade) end,
}

function Sky.new(sim)
    return setmetatable({sim = sim, active = {}}, Sky)
end

-- A new choice replaces the one before.
function Sky:set(order, by)
    local fade = effects[order.verb](self.sim.environment, order) or order.fade
    self.active[order.verb] = {order = order, by = by, stop = self.sim.tick + math.ceil(fade * 60) + order.minutes * 3600}
end

local function clear(self, verb, fade)
    effects[verb](self.sim.environment, {fade = fade})
    self.active[verb] = nil
end

-- Returns the order that no longer applies, or nothing if it already ended.
function Sky:drop(verb)
    local entry = self.active[verb]
    if not entry then return end
    clear(self, verb, math.min(entry.order.fade, Sky.hurry))
    return entry.order
end

-- Returns whether something ended by itself.
function Sky:update()
    local ended = false
    for verb in pairs(effects) do
        local entry = self.active[verb]
        if entry and self.sim.tick >= entry.stop then
            clear(self, verb, entry.order.fade)
            ended = true
        end
    end
    return ended
end

return Sky
