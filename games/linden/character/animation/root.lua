local Root = {}
Root.__index = Root
local sin, cos, pi, sqrt, abs = math.sin, math.cos, math.pi, math.sqrt, math.abs

function Root.new(scale)
    return setmetatable({scale = scale, x = 0, z = 0, yaw = 0, ground = 0, cos = 1, sin = 0,
                         shift = {x = 0, y = 0, z = 0, turn = 0, cos = 1, sin = 0, travel = 0}}, Root)
end

-- Measure the last movement in units of the rig. Without matching travel the body was carried, so its feet
-- come along. A figure that only covers distance walks on the spot towards its heading.
function Root:follow(x, z, yaw, travel, terrain, snap)
    local shift, scale = self.shift, self.scale
    local dx, dz, c, s = x - self.x, z - self.z, cos(yaw), sin(yaw)
    local turn = (yaw - self.yaw + pi) % (2 * pi) - pi
    local ground = terrain and terrain:height(x, z) or 0
    if abs(sqrt(dx*dx + dz*dz) - travel) > 0.3 * travel + 0.002 then dx, dz = -s * travel, -c * travel end
    if snap then turn = 0 end
    shift.x, shift.z = (dx * c - dz * s) / scale, (dx * s + dz * c) / scale
    shift.y = snap and 0 or (ground - self.ground) / scale
    shift.turn, shift.cos, shift.sin, shift.travel = turn, cos(turn), sin(turn), travel / scale
    self.x, self.z, self.yaw, self.ground, self.cos, self.sin = x, z, yaw, ground, c, s
end

return Root
