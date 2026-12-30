local Crossing = {}
Crossing.__index = Crossing
local sin, cos, min, max = math.sin, math.cos, math.min, math.max

-- Saved choices for sitting. Automatic crosses the legs below a short skirt.
Crossing.styles = {{label = "Automatisch"}, {label = "Aufrecht"}, {label = "Übereinander"}}
local upright, always = 2, 3

function Crossing.new(short)
    return setmetatable({short = short, share = 0}, Crossing)
end

local function wanted(self, state)
    if not state.sitting or state.car or state.activity then return false end
    return state.legPose == always or self.short and state.legPose ~= upright
end

-- The raised knee and its foot need the floor right in front of the seat. Look once per seat.
local function roomy(self, player, world, scale)
    if not world then return true end
    if self.x ~= player.x or self.z ~= player.z or self.yaw ~= player.yaw then
        self.x, self.z, self.yaw = player.x, player.z, player.yaw
        local reach = 0.62 * scale
        self.room = not world:blocked(player.x - sin(player.yaw) * reach, player.z - cos(player.yaw) * reach, 0.13)
    end
    return self.room
end

-- Raise the leg once the figure has sat down and lower it before it gets up.
function Crossing:update(player, world, scale, seated, dt)
    local goal = seated == 1 and wanted(self, player.state) and roomy(self, player, world, scale)
    self.share = min(1, max(0, self.share + (goal and dt / 0.7 or -dt / 0.35)))
    return self.share * self.share * (3 - 2 * self.share) * seated
end

return Crossing
