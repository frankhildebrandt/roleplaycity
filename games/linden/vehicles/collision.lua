local Chassis = require("games.linden.vehicles.chassis")
local abs, max, cos, sin = math.abs, math.max, math.cos, math.sin
local Collision = {proneRadius = 0.85}

-- Test the two axes of each rectangle, including rotated doors and very thin railings.
local function overlaps(dx, dz, c, s, w, d, u, v, width, depth)
    local a, b = abs(c*u + s*v), abs(c*v - s*u)
    return abs(dx*c - dz*s) < width + w*a + d*b
       and abs(dx*s + dz*c) < depth + d*a + w*b
       and abs(dx*u - dz*v) < w + width*a + depth*b
       and abs(dx*v + dz*u) < d + depth*a + width*b
end

function Collision.pedestrian(cars, x, z, reach)
    for _, car in ipairs(cars) do
        local dx, dz = x - car.x, z - car.z
        local spec = car.spec or Chassis
        local width, depth, radius = spec.halfWidth, spec.halfLength, spec.extent
        if abs(dx) < radius + reach and abs(dz) < radius + reach then
            local c, s = cos(car.yaw), sin(car.yaw)
            local u = max(0, abs(dx*c - dz*s) - width)
            local v = max(0, abs(dx*s + dz*c) - depth)
            if u*u + v*v < reach*reach then return true end
        end
    end
    return false
end

local function submerged(terrain, x, z, c, s, width, depth)
    for sign = -1, 1, 2 do
        local u, v = x + sign * depth*s, z + sign * depth*c
        if terrain.blocked(u + width*c, v - width*s) or terrain.blocked(u - width*c, v + width*s) then
            return true
        end
    end
end

-- Mirror World:blocked's door and vertical clearance rules over the full footprint.
function Collision.blocked(fleet, car, x, y, z, yaw, proposal)
    local c, s = cos(yaw), sin(yaw)
    local spec, fit = car.spec or Chassis, proposal or car.fit
    local width, depth, height = spec.halfWidth, spec.halfLength, spec.height
    if spec.cycle and car.driver then height = 2.1 end
    if spec.roofY and fit and fit.service > 0 then height = max(height, spec.roofY + 0.25) end
    local rx = abs(c)*width + abs(s)*depth
    local rz = abs(s)*width + abs(c)*depth
    local world = fleet.world
    if world.restricted and car.riders then
        for index, rider in pairs(car.riders) do
            local seat = spec.seats[index]
            if world.restricted(rider, x+c*seat.x+s*seat.z, z-s*seat.x+c*seat.z) then return true end
        end
    end
    if max(abs(x) + rx, abs(z) + rz) > world.grid.edge then return true end
    if world.terrain and submerged(world.terrain, x, z, c, s, width, depth) then return true end
    for _, other in ipairs(fleet.list) do
        if other ~= car then
            local dx, dz = x - other.x, z - other.z
            local otherSpec = other.spec or Chassis
            local radius = otherSpec.extent
            if abs(dx) < rx + radius and abs(dz) < rz + radius
                and overlaps(dx, dz, c, s, otherSpec.halfWidth, otherSpec.halfLength,
                             cos(other.yaw), sin(other.yaw), width, depth) then return true end
        end
    end
    for _, player in pairs(world.players or {}) do
        local state = player.state
        if not state.car and (not player.managed or player.created) and (state.floor or 0) == 0 then
            local dx, dz = player.x - x, player.z - z
            if abs(dx) <= rx + 1 and abs(dz) <= rz + 1 then
                local r = state.ragdoll and Collision.proneRadius or 0.32
                local u = max(0, abs(dx*c - dz*s) - width)
                local v = max(0, abs(dx*s + dz*c) - depth)
                if u*u + v*v < r*r then return true end
            end
        end
    end
    return world:solids(x-rx, z-rz, x+rx, z+rz, function(box)
        local dx, dz = x - box.x, z - box.z
        local r = (box.w + box.d) / 2
        if abs(dx) < rx + r and abs(dz) < rz + r
            and (not box.volume or (box.y < y + height and box.y + box.h > y + (box.step or 0.04)))
            and overlaps(dx, dz, c, s, box.w/2, box.d/2, box.cos or 1, box.sin or 0, width, depth) then return true end
    end)
end

return Collision
