local Chassis = require("games.linden.vehicles.chassis")
local Route = require("games.linden.klint.expressway.route")
local Levels = require("games.linden.levels")
local abs, max, cos, sin = math.abs, math.max, math.cos, math.sin
local Collision = {}

-- The shallowest overlapping axis points from the moving car into the obstacle.
local function contact(dx, dz, c, s, w, d, u, v, width, depth)
    local a, b = abs(c*u + s*v), abs(c*v - s*u)
    local side = width + w*a + d*b - abs(dx*c - dz*s)
    if side <= 0 then return end
    local endGap = depth + d*a + w*b - abs(dx*s + dz*c)
    if endGap <= 0 then return end
    local across = w + width*a + depth*b - abs(dx*u - dz*v)
    if across <= 0 then return end
    local along = d + depth*a + width*b - abs(dx*v + dz*u)
    if along <= 0 then return end
    local nx, nz, gap = c, -s, side
    if endGap < gap then nx, nz, gap = s, c, endGap end
    if across < gap then nx, nz, gap = u, -v, across end
    if along < gap then nx, nz = v, u end
    if nx*dx + nz*dz > 0 then nx, nz = -nx, -nz end
    return {nx = nx, nz = nz}
end

local function clearance(car, spec, fit)
    if spec.cycle and car.driver then return 2.1 end
    if spec.roofY and fit and fit.service > 0 then return max(spec.height, spec.roofY + 0.25) end
    return spec.height
end

function Collision.pedestrian(cars, x, z, reach, feet)
    for _, car in pairs(cars) do
        local dx, dz = x - car.x, z - car.z
        local spec = car.spec or Chassis
        local width, depth, radius = spec.halfWidth, spec.halfLength, spec.extent
        if abs(dx) < radius + reach and abs(dz) < radius + reach
            and (not feet or feet + 1.8 > car.y and feet < car.y + clearance(car, spec, car.fit)) then
            local c, s = cos(car.yaw), sin(car.yaw)
            local u = max(0, abs(dx*c - dz*s) - width)
            local v = max(0, abs(dx*s + dz*c) - depth)
            if u*u + v*v < reach*reach then return true end
        end
    end
    return false
end

local function overlapsPlayer(world, player, y, height)
    if player.flight and player.flight.mode == "noclip" then return false end
    local floor = player.state.floor or 0
    local deck = Levels.road(floor, player.x, player.z)
    if floor ~= 0 and not deck then return false end
    local feet = world.groundHeight and world.groundHeight(player, player.x, player.z)
        or deck or world:height(player.x, player.z)
    return feet < y + height and feet + 1.8 > y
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
    local width, depth, height = spec.halfWidth, spec.halfLength, clearance(car, spec, fit)
    local rx = abs(c)*width + abs(s)*depth
    local rz = abs(s)*width + abs(c)*depth
    local world = fleet.world
    if max(abs(x) + rx, abs(z) + rz) > world.grid.edge then return true end
    if world.terrain and not Route.onDeck(x, y, z) and submerged(world.terrain, x, z, c, s, width, depth) then
        return true
    end
    for _, other in pairs(fleet.list) do
        if other ~= car then
            local dx, dz = x - other.x, z - other.z
            local otherSpec = other.spec or Chassis
            local radius = otherSpec.extent
            if abs(dx) < rx + radius and abs(dz) < rz + radius
                and other.y < y + height and y < other.y + clearance(other, otherSpec, other.fit) then
                local hit = contact(dx, dz, c, s, otherSpec.halfWidth, otherSpec.halfLength,
                                    cos(other.yaw), sin(other.yaw), width, depth)
                if hit then
                    hit.other = other
                    return true, hit
                end
            end
        end
    end
    for _, player in pairs(world.players or {}) do
        local state = player.state
        if not state.car and (not player.managed or player.created) then
            local dx, dz = player.x - x, player.z - z
            if abs(dx) <= rx + 1 and abs(dz) <= rz + 1 then
                local r = state.ragdoll and 0.85 or 0.32
                local u = max(0, abs(dx*c - dz*s) - width)
                local v = max(0, abs(dx*s + dz*c) - depth)
                if u*u + v*v < r*r and overlapsPlayer(world, player, y, height) then return true end
            end
        end
    end
    local hit
    local blocked = world:solids(x-rx, z-rz, x+rx, z+rz, function(box)
        local dx, dz = x - box.x, z - box.z
        local r = (box.w + box.d) / 2
        if abs(dx) < rx + r and abs(dz) < rz + r
            and (not box.volume or (box.y < y + height and box.y + box.h > y + (box.step or 0.04))) then
            hit = contact(dx, dz, c, s, box.w/2, box.d/2, box.cos or 1, box.sin or 0, width, depth)
            if hit then
                if box.cushionJoules and hit.nx*box.sin + hit.nz*box.cos < -0.99 then
                    hit.cushionJoules = box.cushionJoules
                end
                return true
            end
        end
    end)
    return blocked, hit
end

return Collision
