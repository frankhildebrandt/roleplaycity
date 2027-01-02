local Occupants = {}
Occupants.__index = Occupants
local abs, floor, min, max = math.abs, math.floor, math.min, math.max
local height, cellSize = 1.80, 1.5
local shinOffset, shinRadius = 0.43, 0.20
local empty = {}

-- Whoever is hidden, in a car or lies on something that moves takes no space of their own.
local function present(player)
    return not player.hidden and not (player.managed and not player.created) and not player.state.car and not player.aboard
        and not (player.flight and player.flight.mode == "noclip")
end

-- "feet" tells how far somebody has put the feet forward on a seat, or nothing for the usual way.
function Occupants.new(radius, feet)
    return setmetatable({feet = feet or function() end, radius = radius, reach = radius, bins = {}, members = {}, bases = {}}, Occupants)
end

function Occupants:remove(player)
    local bin = self.members[player]
    if bin then bin[player], self.members[player], self.bases[player] = nil, nil, nil end
end

-- Each actor belongs to one cell. Moving or changing pose invalidates its cached floor.
function Occupants:update(player)
    self:remove(player)
    if not present(player) then return end
    local state, reach = player.state, self.radius
    if state.bed or state.ragdoll then
        reach = 0.90
    elseif state.sitting then
        reach = max(reach, (self.feet(state) or shinOffset) + shinRadius)
    end
    self.reach = max(self.reach, reach)
    local key = floor(player.x / cellSize) + 65536 * floor(player.z / cellSize)
    local bin = self.bins[key] or {}
    self.bins[key], self.members[player], bin[player] = bin, bin, reach
end

function Occupants:begin(players, groundHeight)
    self.ground, self.reach = groundHeight, self.radius
    self.bins, self.members, self.bases = {}, {}, {}
    for _, player in pairs(players) do self:update(player) end
end

-- Sweep a point against a vertical capsule. If the closest point lies behind
-- the start, even an overlapping player can move away or slide tangentially.
local function hits(x, y, z, dx, dy, dz, low, high, radius)
    local length2 = dx*dx + dz*dz
    if length2 > 0 then
        local dot = x*dx + z*dz
        local t = -dot / length2
        local at = y + t*dy
        if at < low or at > high then
            local cap = at < low and low or high
            t = -(dot + (y - cap)*dy) / (length2 + dy*dy)
        end
        if t <= 0 then return false end
        t = min(1, t)
        x, y, z = x + t*dx, y + t*dy, z + t*dz
    end
    y = max(0, low - y, y - high)
    return x*x + y*y + z*z < radius*radius - 1e-10
end

-- From shoes to head, in the resting actor's local frame (+Z is behind).
local prone = {
    {z = -0.70, radius = 0.18}, {z = -0.35, radius = 0.20}, {z = 0, radius = 0.24},
    {z = 0.35, radius = 0.26}, {z = 0.70, radius = 0.17},
}

-- Expand each obstacle by the upright walker's centre line and radius.
local function touches(self, other, radius, x, y, z, dx, dy, dz)
    local base = self.bases[other] or self.ground(other, other.x, other.z)
    self.bases[other] = base
    x, y, z = x - other.x, y - base, z - other.z
    local state, body = other.state, self.radius
    local bottom, top = radius - height, -radius
    if state.bed or state.ragdoll then
        local s, c = math.sin(other.yaw or 0), math.cos(other.yaw or 0)
        local surface = state.bed and 0.74 or 0
        for _, part in ipairs(prone) do
            local centre = surface + part.radius
            if hits(x - s*part.z, y, z - c*part.z, dx, dy, dz,
                    centre + bottom, centre + top, radius + part.radius) then return true end
        end
        return false
    end
    if state.sitting then
        local offset = self.feet(state) or shinOffset
        local feetX = x + offset*math.sin(other.yaw or 0)
        local feetZ = z + offset*math.cos(other.yaw or 0)
        return hits(x, y, z, dx, dy, dz, 0.38 + body + bottom, 1.40 - body + top, radius + body)
            or hits(feetX, y, feetZ, dx, dy, dz, shinRadius + bottom, 0.43 + top, radius + shinRadius)
    end
    return hits(x, y, z, dx, dy, dz, body + bottom, height - body + top, radius + body)
end

-- Limit floor samples to actors whose footprints can intersect the swept bounds.
local function check(self, player, x, z, base, radius, dx, dz)
    local cx, cz = x + dx/2, z + dz/2
    local width, depth = radius + abs(dx)/2, radius + abs(dz)/2
    local w, d = width + self.reach, depth + self.reach
    local dy = 0
    for i = floor((cx - w) / cellSize), floor((cx + w) / cellSize) do
        for j = floor((cz - d) / cellSize), floor((cz + d) / cellSize) do
            local bin = self.bins[i + 65536 * j] or empty
            for other, reach in pairs(bin) do
                if other ~= player and abs(other.x - cx) < width + reach and abs(other.z - cz) < depth + reach then
                    if not base then
                        base = self.ground(player, x, z)
                        dy = self.ground(player, x + dx, z + dz) - base
                    end
                    if touches(self, other, radius, x, base, z, dx, dy, dz) then return true end
                end
            end
        end
    end
    return false
end

function Occupants:blocked(player, x, z)
    if not present(player) or (x == player.x and z == player.z) then return false end
    return check(self, player, player.x, player.z, nil, self.radius, x - player.x, z - player.z)
end

-- Exits and teleports need space for a standing player regardless of the previous pose.
function Occupants:occupied(player, x, z, baseY, radius)
    return check(self, player, x, z, baseY, radius or self.radius, 0, 0)
end

return Occupants
