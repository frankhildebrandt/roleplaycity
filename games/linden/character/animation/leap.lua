local Leap = {}
Leap.__index = Leap
local exp, min, max = math.exp, math.min, math.max
local clear, frequency = 0.03, 9

function Leap.new()
    return setmetatable({height = 0, rate = 0, speed = 0, air = 0, sink = 0, give = 0}, Leap)
end

-- Read a jump or a fall from the height above the ground alone. The smoothed height glides into the landing, so
-- the fall keeps its highest speed until then. The impact bends the knees like a damped spring.
function Leap:update(height, dt)
    local flying = height > clear
    if dt >= 0.25 then
        self.rate, self.speed, self.air, self.sink, self.give = 0, 0, flying and 1 or 0, 0, 0
    else
        self.rate = self.rate + ((height - self.height) / dt - self.rate) * (1 - exp(-25 * dt))
        self.air = flying and min(1, self.air + dt / 0.12) or max(0, self.air - dt / 0.10)
        if flying then
            self.speed = self.rate < 0 and min(self.speed, self.rate) or self.rate
        elseif self.height > clear then
            self.give, self.speed = self.give - 0.9 * min(0, self.speed), 0
        end
        local push, decay = (self.give + frequency * self.sink) * dt, exp(-frequency * dt)
        self.sink, self.give = (self.sink + push) * decay, (self.give - frequency * push) * decay
    end
    self.height = height
end

return Leap
