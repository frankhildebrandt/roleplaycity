local Glide = {}
Glide.__index = Glide
local stiffness, release = 10, 2
local pause, leap, storey = 0.25, 2, 1

-- Carry the camera over single steps and past door frames without a jerk.
function Glide.new()
    return setmetatable({height = 0, speed = 0, cut = true}, Glide)
end

-- Follow the ground like a critically damped spring. A jump to another place or a direct ride takes effect at once.
-- A flying figure keeps its exact height, because the spring would fall behind by more than a storey and cut again and again.
function Glide:advance(now, x, z, ground, direct, flying)
    local dt = self.time and now - self.time or 0
    self.cut = direct or dt <= 0 or dt > pause or math.abs(ground - self.height) > storey
        or (x - self.x)^2 + (z - self.z)^2 > leap^2
    self.time, self.x, self.z, self.dt = now, x, z, dt
    if self.cut or flying then
        self.height, self.speed = ground, 0
        return
    end
    local offset, decay = self.height - ground, math.exp(-stiffness * dt)
    local push = self.speed + stiffness * offset
    self.height = ground + (offset + push * dt) * decay
    self.speed = (self.speed - stiffness * push * dt) * decay
end

-- Give way to an obstacle at once, but return to the full share of a distance slowly.
function Glide:reach(name, free)
    local last = self[name]
    if not self.cut and last and free > last then free = last + (free - last) * (1 - math.exp(-release * self.dt)) end
    self[name] = free
    return free
end

return Glide
