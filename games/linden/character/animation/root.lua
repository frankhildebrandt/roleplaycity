local Root = {}
Root.__index = Root
local sin, cos, pi, sqrt, abs, exp = math.sin, math.cos, math.pi, math.sqrt, math.abs, math.exp
-- The body sees a flight of stairs as the slope over this many metres on both sides. Anything between both heights is a
-- step, anything above them a wall or a drop.
local reach, fine = 0.32, 12
local low, high, storey = 0.08, 0.3, 1

function Root.new(scale)
    return setmetatable({scale = scale, x = 0, z = 0, yaw = 0, tread = 0, ride = 0, ground = 0, courseX = 0, courseZ = 0, cos = 1, sin = 0,
                         shift = {x = 0, y = 0, z = 0, turn = 0, cos = 1, sin = 0, travel = 0}}, Root)
end

-- Remember the line of travel. The way up and the way down are the same line, so turning back changes nothing.
local function course(self, dx, dz, dt)
    local way = sqrt(dx*dx + dz*dz)
    if way < 0.0001 then return end
    local sign = dx * self.courseX + dz * self.courseZ < 0 and -1 or 1
    local follow = self.courseX == 0 and self.courseZ == 0 and 1 or 1 - exp(-12 * dt)
    self.courseX = self.courseX + (sign * dx / way - self.courseX) * follow
    self.courseZ = self.courseZ + (sign * dz / way - self.courseZ) * follow
end

-- Visit the ground on one side of the body as far as the first wall or drop. That height counts for all that follows.
local function along(self, terrain, side, count, visit)
    local last, ended = self.tread, false
    for i = 1, count do
        local way = side * reach * i / count
        local y = ended and last or terrain:height(self.x + self.courseX * way, self.z + self.courseZ * way)
        if abs(y - last) > high then y, ended = last, true end
        visit(y, last, i)
        last = y
    end
end

-- How far the body rides above its tread. On stairs it rises evenly along the line of travel, while the feet keep to
-- the treads.
local function ride(self, terrain)
    local stepped = false
    local function compare(y, last) stepped = stepped or abs(y - last) >= low end
    along(self, terrain, -1, 2, compare)
    along(self, terrain, 1, 2, compare)
    if not stepped then return 0 end
    local sum, weight = self.tread * fine, fine
    local function add(y, _, i)
        sum, weight = sum + y * (fine - i), weight + fine - i
    end
    along(self, terrain, -1, fine, add)
    along(self, terrain, 1, fine, add)
    return sum / weight - self.tread
end

-- Measure the last movement in units of the rig. Without matching travel the body was carried, so its feet
-- come along. A figure that only covers distance walks on the spot towards its heading. In the air the height above the
-- treads counts, so the body lets go of the slope. Beyond the edge of a roof the ground drops away without the feet.
function Root:follow(x, z, yaw, travel, terrain, dt, air)
    local shift, scale = self.shift, self.scale
    local dx, dz, c, s = x - self.x, z - self.z, cos(yaw), sin(yaw)
    local turn = (yaw - self.yaw + pi) % (2 * pi) - pi
    local snap, ground = dt == 1, 0
    if abs(sqrt(dx*dx + dz*dz) - travel) > 0.3 * travel + 0.002 then dx, dz = -s * travel, -c * travel end
    if snap then turn = 0 end
    shift.x, shift.z = (dx * c - dz * s) / scale, (dx * s + dz * c) / scale
    self.x, self.z, self.yaw, self.cos, self.sin = x, z, yaw, c, s
    if terrain then
        if not snap then course(self, dx, dz, dt) end
        local tread = terrain:height(x, z)
        local rests = terrain == self.terrain and tread == self.tread and dx*dx + dz*dz < 1e-8
        self.tread, self.terrain = tread, terrain
        if not rests then self.ride = ride(self, terrain) end
        ground = tread + self.ride * (1 - air)
    end
    local rise = ground - self.ground
    shift.y = (snap or abs(rise) > storey) and 0 or rise / scale
    shift.turn, shift.cos, shift.sin, shift.travel = turn, cos(turn), sin(turn), travel / scale
    self.ground = ground
end

return Root
