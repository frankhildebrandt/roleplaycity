-- The weather and the time of day a game master has chosen. Each lasts for a while and then makes way for the usual
-- course again, just as gently as it came.
local Sky = {}
Sky.__index = Sky

-- What an order sets in the environment, and how the environment gets rid of it again.
local effects = {
    weather = {
        set = function(environment, order) environment:setWeather(order.sky, order.fade) end,
        clear = function(environment, order) environment:setWeather("auto", order.fade) end,
    },
    clock = {
        set = function(environment, order) environment:setHour(order.time / 60, order.fade) end,
        clear = function(environment, order) environment:setHour(nil, order.fade) end,
    },
}

function Sky.new(sim)
    return setmetatable({sim = sim, active = {}}, Sky)
end

-- A new choice replaces the one before.
function Sky:set(order, by)
    effects[order.verb].set(self.sim.environment, order)
    self.active[order.verb] = {order = order, by = by, stop = self.sim.tick + order.fade * 60 + order.minutes * 3600}
end

-- Returns the order that no longer applies, or nothing if it already ended.
function Sky:drop(verb)
    local entry = self.active[verb]
    if not entry then return end
    effects[verb].clear(self.sim.environment, entry.order)
    self.active[verb] = nil
    return entry.order
end

-- Returns whether something ended by itself.
function Sky:update()
    local ended = false
    for verb in pairs(effects) do
        local entry = self.active[verb]
        if entry and self.sim.tick >= entry.stop then
            self:drop(verb)
            ended = true
        end
    end
    return ended
end

return Sky
