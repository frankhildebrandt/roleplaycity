local Chassis = require("games.linden.vehicles.chassis")
local Access = {}
local radius, reach = 0.32, 1.25

-- Trace from the sill, including the last few centimetres inside the door on narrow pavements.
local function clear(world, car, door, x, z)
    local u, v = Chassis.point(car, door.side*(car.spec.halfWidth-0.18), door.z)
    local ground, road = world:height(x, z), world:height(u, v)
    if math.abs(ground-road) > 0.5 then return false end
    local from = {x = u, y = road+1.05, z = v}
    local to = {x = x, y = ground+1.2, z = z}
    return world:trace(from, to, 0.1) == 1
end

function Access.available(world, car, index, player)
    if car.riders[index] then return false end
    local seat = car.spec.seats[index]
    return seat and (not world.restricted or not world.restricted(player, Chassis.point(car, seat.x, seat.z)))
end

-- Pick the door before checking availability. A race at a full door cannot claim its neighbour.
function Access.nearest(fleet, player)
    local state = player.state
    if fleet.aboard[player.id] or state.car or state.sitting or state.bed or state.ragdoll or state.carry
        or state.activity or state.climb or state.lift or (state.floor or 0) ~= 0 then return end
    local nearest, entrance, best = nil, nil, reach^2
    for _, car in ipairs(fleet.list) do
        local spec = car.spec
        local dx, dz = player.x-car.x, player.z-car.z
        if dx*dx + dz*dz < (spec.extent+reach)^2 then
            local c, s = math.cos(car.yaw), math.sin(car.yaw)
            local u, v = dx*c-dz*s, dx*s+dz*c
            for _, door in ipairs(spec.doors) do
                local distance = (u-door.side*spec.halfWidth)^2 + (v-door.z)^2
                if door.side*u > 0 and distance < best then
                    nearest, entrance, best = car, door, distance
                end
            end
        end
    end
    if not nearest or nearest.speed ~= 0 or not clear(fleet.world, nearest, entrance, player.x, player.z) then return end
    for _, index in ipairs(entrance) do
        if Access.available(fleet.world, nearest, index, player) then return nearest, index end
    end
end

-- Vehicle return points travel with their riders. Only people on foot reserve space at the kerb.
local function occupied(world, players, player, x, z)
    if world.occupants and world.occupants:occupied(player, x, z, world:height(x, z), radius) then return true end
    for _, other in pairs(players or world.players or {}) do
        if other ~= player and not other.state.car and (other.state.floor or 0) == 0
            and (not other.managed or other.created) then
            local spot = other.standing
            if (other.x-x)^2 + (other.z-z)^2 < (2*radius)^2
                or spot and (spot.x-x)^2 + (spot.z-z)^2 < (2*radius)^2 then return true end
        end
    end
end

local offsets = {0, 0.68, -0.68}
local function outside(fleet, car, door, player, players)
    local side = door.side*(car.spec.halfWidth+0.445)
    for _, offset in ipairs(offsets) do
        local x, z = Chassis.point(car, side, door.z+offset)
        if not fleet:blocked(x, z, radius) and not fleet.world:blocked(x, z, radius, player)
            and not occupied(fleet.world, players, player, x, z)
            and clear(fleet.world, car, door, x, z) then return x, z end
    end
end

-- Prefer the occupant's own door. On the bus, passengers can use either folding door.
function Access.exit(fleet, car, player, players)
    local spec = car.spec
    local own = spec.seats[player.state.seat].door
    local x, z = outside(fleet, car, own, player, players)
    if x then return x, z end
    for _, door in ipairs(spec.doors) do
        if door ~= own and not (spec.saloon and door.side < 0) then
            x, z = outside(fleet, car, door, player, players)
            if x then return x, z end
        end
    end
end

return Access
