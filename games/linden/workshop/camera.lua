local Camera = {}
Camera.__index = Camera
local sin, cos, min, max = math.sin, math.cos, math.min, math.max

function Camera.new(fov)
    return setmetatable({fov = fov, yaw = 0, pitch = 0.62, distance = 35,
                         overview = true, x = 1303, z = -2406}, Camera)
end

function Camera:travel(target)
    self.x, self.z = target.x, target.z
    self.yaw, self.pitch, self.distance = 0, target.w and 0.94 or 0.65, target.w and 92 or 38
end

local function axis(a, b)
    return (input.down(string.byte(a)) and 1 or 0) - (input.down(string.byte(b)) and 1 or 0)
end

function Camera:control(dt, scroll, stage)
    if not input.command() then
        local speed = self.distance * dt * (input.down(key.shift) and 1.8 or 0.62)
        local forward, right = axis("W", "S") * speed, axis("D", "A") * speed
        self.x = self.x + sin(self.yaw) * forward + cos(self.yaw) * right
        self.z = self.z - cos(self.yaw) * forward + sin(self.yaw) * right
    end
    if stage and input.mouse(1) then
        local dx, dy = input.delta()
        self.yaw = (self.yaw + dx * 0.005) % (2 * math.pi)
        self.pitch = min(1.48, max(0.18, self.pitch + dy * 0.004))
    end
    if stage then self.distance = max(3, min(140, self.distance * 0.86^scroll)) end
end

-- The projection centre is the middle of the stage, excluding the toolbox.
function Camera:place(world, stage)
    self.centerX = stage / 2
    local limit = world.grid.edge - 100
    self.x, self.z = max(-limit, min(limit, self.x)), max(-limit, min(limit, self.z))
    local y = world:height(self.x, self.z)
    local span = cos(self.pitch) * self.distance
    local x, z = self.x - sin(self.yaw) * span, self.z + cos(self.yaw) * span
    local eye = max(world:height(x, z) + 1.15, y + sin(self.pitch) * self.distance)
    self.eye, self.target = {x = x, y = eye, z = z}, {x = self.x, y = y, z = self.z}
    self.angle = math.atan2(eye - y, span)
end

function Camera:ray(mx, my)
    local _, height = window.size()
    local scale = 2 * math.tan(math.rad(self.fov) / 2) / height
    local u, v = (mx - self.centerX) * scale, (height / 2 - my) * scale
    local forward = cos(self.angle) + v * sin(self.angle)
    return {
        x = sin(self.yaw) * forward + cos(self.yaw) * u,
        y = -sin(self.angle) + cos(self.angle) * v,
        z = -cos(self.yaw) * forward + sin(self.yaw) * u,
    }
end

-- Intersect the terrain at the requested offset so elevated props stay under the pointer.
function Camera:ground(world, ray, lift)
    local e = self.eye
    local function above(t)
        return e.y + ray.y * t > world:height(e.x + ray.x * t, e.z + ray.z * t) + (lift or 0)
    end
    if not above(0) then return end
    local step = max(0.5, self.distance / 36)
    for t = step, min(230, self.distance * 3 + 30), step do
        if not above(t) then
            local a, b = t - step, t
            for _ = 1, 13 do
                local mid = (a + b) / 2
                if above(mid) then a = mid else b = mid end
            end
            return e.x + ray.x * b, e.z + ray.z * b
        end
    end
end

-- Use the same collision surfaces as the game camera. Height is relative to the terrain at the hit.
function Camera:surface(world, ray)
    local x, z = self:ground(world, ray)
    if not x then return end
    local eye, y = self.eye, world:height(x, z)
    local t = world:trace(eye, {x = x, y = y, z = z})
    local ground = world:height(eye.x + (x - eye.x) * t, eye.z + (z - eye.z) * t)
    return math.max(0, eye.y + (y - eye.y) * t - ground)
end

return Camera
