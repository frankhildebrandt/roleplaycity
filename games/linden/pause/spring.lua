local Spring = {}
Spring.__index = Spring
local near, calm = 0.004, 0.05

function Spring.new()
    return setmetatable({value = 0, speed = 0}, Spring)
end

-- Follow the goal like a critically damped spring. A new goal in the middle of the way bends the movement, it never
-- jumps, and every frame rate takes the same way.
function Spring:follow(goal, dt, stiffness)
    local offset, decay = self.value - goal, math.exp(-stiffness * dt)
    local push = self.speed + stiffness * offset
    self.value = goal + (offset + push * dt) * decay
    self.speed = (self.speed - stiffness * push * dt) * decay
    if math.abs(self.value - goal) < near and math.abs(self.speed) < calm then self:rest(goal) end
end

function Spring:rest(goal)
    self.value, self.speed = goal, 0
end

return Spring
