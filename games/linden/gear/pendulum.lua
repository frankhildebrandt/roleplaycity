-- A damped pendulum below the hand. It lives in the world, so turning on the spot swings a bag as well.
local Pendulum = {}
Pendulum.__index = Pendulum
local gravity, limit, step = 9.81, 0.42, 1 / 120
local max, min = math.max, math.min

function Pendulum.new()
    return setmetatable({x = 0, z = 0, vx = 0, vz = 0}, Pendulum)
end

function Pendulum:settle()
    self.x, self.z, self.vx, self.vz, self.hx = 0, 0, 0, 0, nil
end

local function advance(at, speed, push, stiff, damping, dt)
    speed = speed + (push - stiff * at - damping * speed) * dt
    at = at + speed * dt
    if at > limit or at < -limit then return max(-limit, min(limit, at)), 0 end
    return at, speed
end

-- Follow the hand at x, z over dt seconds. The grip of the fist damps the swing of a thing that hangs "fall" below it.
function Pendulum:follow(x, z, fall, dt)
    if not self.hx or dt <= 0 or dt >= 0.25 or (x - self.hx)^2 + (z - self.hz)^2 > 1 then
        self:settle()
        self.hx, self.hz, self.ux, self.uz = x, z, 0, 0
        return
    end
    local ux, uz = (x - self.hx) / dt, (z - self.hz) / dt
    local share = 1 - math.exp(-dt / 0.05)
    ux, uz = self.ux + (ux - self.ux) * share, self.uz + (uz - self.uz) * share
    local px, pz = (self.ux - ux) / dt / fall, (self.uz - uz) / dt / fall
    self.hx, self.hz, self.ux, self.uz = x, z, ux, uz
    local stiff = gravity / fall
    local damping = 1.1 * math.sqrt(stiff)
    while dt > 1e-6 do
        local part = min(step, dt)
        self.x, self.vx = advance(self.x, self.vx, px, stiff, damping, part)
        self.z, self.vz = advance(self.z, self.vz, pz, stiff, damping, part)
        dt = dt - part
    end
end

return Pendulum
