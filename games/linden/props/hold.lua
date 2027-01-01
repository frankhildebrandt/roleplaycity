local Levels = require("games.linden.levels")
local abs, sin, cos = math.abs, math.sin, math.cos
local Hold = {}
Hold.__index = Hold

-- Separate the torso and the carried box. The mesh follows the hands during the reaching pose.
local function point(body, x, z, yaw, turn)
    local extent = abs(cos(turn)) * body.d + abs(sin(turn)) * body.w
    local reach = 0.34 + extent / 2
    return x - sin(yaw)*reach, z - cos(yaw)*reach
end

local function halfWidth(body, yaw)
    local a, b = abs(cos(yaw)), abs(sin(yaw))
    return (a*body.w + b*body.d)/2, (b*body.w + a*body.d)/2
end

local function overlap(body, x, z, yaw, box)
    local c, s = box.cos or 1, box.sin or 0
    local u, v = cos(yaw), sin(yaw)
    local dx, dz = x - box.x, z - box.z
    local a, b = abs(c*u + s*v), abs(c*v - s*u)
    return 2*abs(dx*c-dz*s) < box.w + a*body.w + b*body.d
       and 2*abs(dx*s+dz*c) < box.d + b*body.w + a*body.d
       and 2*abs(dx*u-dz*v) < body.w + a*box.w + b*box.d
       and 2*abs(dx*v+dz*u) < body.d + b*box.w + a*box.d
end

Hold.overlap = overlap

function Hold.new(body, player, world)
    local ignore = {[body.item] = true}
    for _, child in ipairs(body.children) do ignore[child] = true end
    return setmetatable({body = body, player = player, world = world, ignore = ignore, turn = 0}, Hold)
end

-- Evaluate the whole swept path, including the space the furniture needs on the ground.
function Hold:clear(x, z, yaw, turn, onArc)
    local world, player, b = self.world, self.player, self.body
    local layer = Levels.view(world, player.state.floor)
    local tx, tz = point(b, x, z, yaw, turn)
    local h = layer:height(tx, tz)
    if abs(h - layer:height(x, z)) > 0.29 then return false end
    local from, to = {x = x, y = h+1, z = z}, {x = tx, y = h+1, z = tz}
    if layer:trace(from, to, 0.025, self.ignore) < 1 then return false end
    if world.terrain and world.terrain.blocked(tx, tz) then return false end
    local steps = onArc and 1 or math.max(1, math.ceil(math.sqrt((tx-b.x)^2 + (tz-b.z)^2)/0.12))
    local rotation = yaw + turn
    local w, d = halfWidth(b, rotation)
    local radius = math.max(w, d)
    if math.max(abs(tx)+w, abs(tz)+d) > world.grid.edge then return false end
    for i = 1, steps do
        local u, v = b.x + (tx-b.x)*i/steps, b.z + (tz-b.z)*i/steps
        if not layer.level and world.vehicles:blocked(u, v, radius) then return false end
        if world.occupants:occupied(player, u, v, h, radius) then return false end
        local blocked = layer:solids(u-w, v-d, u+w, v+d, function(box)
            local bottom = box.y or h
            if self.ignore[box.object] or bottom+(box.h or 2) < h+0.045 or bottom > h+1.12+b.h/2 then return end
            return overlap(b, u, v, rotation, box)
        end)
        if blocked then return false end
    end
    return true
end

function Hold:place(height)
    local p, b, d = self.player, self.body, self.world.dynamic
    local x, z = point(b, p.x, p.z, p.yaw, self.turn)
    local y = Levels.view(self.world, p.state.floor):height(x,z)
    local half = (p.yaw + self.turn)/2
    b.floor = p.state.floor
    d:set(b.id, x, y + height, z, 0, sin(half), 0, cos(half), p.id, false)
end

-- Permit a holder to turn only along a continuous unobstructed arc.
local function sweep(self, delta, turn)
    local p = self.player
    local twist = turn - self.turn
    local steps = math.max(1, math.ceil((abs(delta) + abs(twist))/0.18))
    for i = 1, steps do
        local t = i / steps
        if not self:clear(p.x, p.z, p.yaw + delta*t, self.turn + twist*t, true) then return false end
    end
    return true
end

function Hold:arc(yaw, turn)
    local delta = (yaw - self.player.yaw + math.pi) % (2*math.pi) - math.pi
    if delta == 0 and turn == self.turn then return true end
    return sweep(self, delta, turn) or (abs(delta) > math.pi - 0.001 and sweep(self, -delta, turn))
end

return Hold
