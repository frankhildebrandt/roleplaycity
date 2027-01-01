local Chassis = require("games.linden.vehicles.chassis")
local Route = require("games.linden.klint.expressway.route")
local Levels = require("games.linden.levels")
local abs, max, cos, sin, sqrt = math.abs, math.max, math.cos, math.sin, math.sqrt
local Collision = {}

-- The velocity of a car over the ground. Cycles and parked cars only keep the speed along their heading.
function Collision.motion(car)
    if car.vx then return car.vx, car.vz end
    local speed = car.speed or 0
    if speed == 0 then return 0, 0 end
    return -sin(car.yaw) * speed, -cos(car.yaw) * speed
end

-- Remember the axis on which the boxes touched last, seen along their relative motion. At rest it is the shallowest one.
local function deeper(hit, gap, nx, nz, dx, dz, mx, mz)
    if nx*dx + nz*dz > 0 then nx, nz = -nx, -nz end
    local closing = nx*mx + nz*mz
    local since = closing > 0.5 and gap / closing or 1000 + gap
    if hit.since and hit.since <= since then return end
    hit.since, hit.gap, hit.nx, hit.nz = since, gap, nx, nz
end

-- The normal points from the moving car into the obstacle, the gap says how deep the two overlap along it. Motion is
-- the speed of the car against the obstacle.
local function contact(dx, dz, c, s, w, d, u, v, width, depth, mx, mz)
    local a, b = abs(c*u + s*v), abs(c*v - s*u)
    local side = width + w*a + d*b - abs(dx*c - dz*s)
    if side <= 0 then return end
    local ends = depth + d*a + w*b - abs(dx*s + dz*c)
    if ends <= 0 then return end
    local across = w + width*a + depth*b - abs(dx*u - dz*v)
    if across <= 0 then return end
    local along = d + depth*a + width*b - abs(dx*v + dz*u)
    if along <= 0 then return end
    local hit = {}
    deeper(hit, side, c, -s, dx, dz, mx, mz)
    deeper(hit, ends, s, c, dx, dz, mx, mz)
    deeper(hit, across, u, -v, dx, dz, mx, mz)
    deeper(hit, along, v, u, dx, dz, mx, mz)
    return hit
end

local function clearance(car, spec, fit)
    if spec.cycle and car.driver then return 2.1 end
    if spec.roofY and fit and fit.service > 0 then return max(spec.height, spec.roofY + 0.25) end
    return spec.height
end

-- The heights a car takes up. On its side or roof, the lowest corner counts.
local function span(car, spec, y, fit)
    if car.tumbling then
        local low = y + (car.low or 0)
        return low, low + spec.height
    end
    return y, y + clearance(car, spec, fit)
end

function Collision.pedestrian(cars, x, z, reach, feet)
    for _, car in pairs(cars) do
        local dx, dz = x - car.x, z - car.z
        local spec = car.spec or Chassis
        local width, depth, radius = spec.halfWidth, spec.halfLength, spec.extent
        local low, high = span(car, spec, car.y, car.fit)
        if abs(dx) < radius + reach and abs(dz) < radius + reach
            and (not feet or feet + 1.8 > low and feet < high) then
            local c, s = cos(car.yaw), sin(car.yaw)
            local u = max(0, abs(dx*c - dz*s) - width)
            local v = max(0, abs(dx*s + dz*c) - depth)
            if u*u + v*v < reach*reach then return true end
        end
    end
    return false
end

-- Whether another car reaches into this range of heights.
function Collision.level(car, y, height)
    local low, high = span(car, car.spec or Chassis, car.y, car.fit)
    return low < y + height and y < high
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

-- Somebody on foot is round, so a car touches them along the shortest line between the two.
local function person(player, x, z, c, s, u, v, r)
    local dx, dz = player.x - x, player.z - z
    local side, ahead = dx*c - dz*s < 0 and -u or u, dx*s + dz*c < 0 and -v or v
    local distance = sqrt(u*u + v*v)
    local nx, nz = -s, -c
    if distance > 0.001 then nx, nz = (side*c + ahead*s) / distance, (ahead*c - side*s) / distance end
    return {person = player, nx = nx, nz = nz, gap = r - distance}
end

-- Mirror World:blocked's door and vertical clearance rules over the full footprint. Two records with the same ID are
-- the same car, seen by the server and foretold by its driver.
function Collision.blocked(fleet, car, x, y, z, yaw, proposal)
    local c, s = cos(yaw), sin(yaw)
    local spec, fit = car.spec or Chassis, proposal or car.fit
    local width, depth = spec.halfWidth, spec.halfLength
    local low, high = span(car, spec, y, fit)
    local height = high - low
    y = low
    local rx = abs(c)*width + abs(s)*depth
    local rz = abs(s)*width + abs(c)*depth
    local world = fleet.world
    local vx, vz = Collision.motion(car)
    if max(abs(x) + rx, abs(z) + rz) > world.grid.edge then return true end
    if world.terrain and not Route.onDeck(x, y, z) and submerged(world.terrain, x, z, c, s, width, depth) then
        return true
    end
    for _, other in pairs(fleet.list) do
        if other ~= car and (not car.id or other.id ~= car.id) then
            local dx, dz = x - other.x, z - other.z
            local otherSpec = other.spec or Chassis
            local radius = otherSpec.extent
            if abs(dx) < rx + radius and abs(dz) < rz + radius
                and Collision.level(other, y, height) then
                local ox, oz = Collision.motion(other)
                local hit = contact(dx, dz, c, s, otherSpec.halfWidth, otherSpec.halfLength,
                                    cos(other.yaw), sin(other.yaw), width, depth,
                                    vx - ox, vz - oz)
                if hit then
                    hit.other = other
                    return true, hit
                end
            end
        end
    end
    for _, player in pairs(world.players or {}) do
        local state = player.state
        if not state.car and not player.aboard and not state.impact and (not player.managed or player.created) then
            local dx, dz = player.x - x, player.z - z
            if abs(dx) <= rx + 1 and abs(dz) <= rz + 1 then
                local r = state.ragdoll and 0.85 or 0.32
                local u = max(0, abs(dx*c - dz*s) - width)
                local v = max(0, abs(dx*s + dz*c) - depth)
                if u*u + v*v < r*r and overlapsPlayer(world, player, y, height) then
                    return true, person(player, x, z, c, s, u, v, r)
                end
            end
        end
    end
    local hit
    local blocked = world:solids(x-rx, z-rz, x+rx, z+rz, function(box)
        local dx, dz = x - box.x, z - box.z
        local r = (box.w + box.d) / 2
        if abs(dx) < rx + r and abs(dz) < rz + r
            and (not box.volume or (box.y < y + height and box.y + box.h > y + (box.step or 0.04))) then
            hit = contact(dx, dz, c, s, box.w/2, box.d/2, box.cos or 1, box.sin or 0, width, depth, vx, vz)
            if hit then
                hit.box = box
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
