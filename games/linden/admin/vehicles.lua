local Airfield = require("games.linden.klint.airport.airfield")
local Actions = require("games.linden.economy.actions")
local Chassis = require("games.linden.vehicles.chassis")
local Collision = require("games.linden.vehicles.collision")
local models = require("games.linden.vehicles.catalog")
local Fleet = require("games.linden.admin.fleet")
local Garage = require("games.linden.vehicles")
local Impound = require("games.linden.police.impound")
local Seating = require("games.linden.vehicles.seating")
local Vehicles = {}

function Vehicles.release(world, player)
    local car = player.admin and player.admin.car
    if not car then return end
    player.admin.car = nil
    if Impound.detach(car) then return end
    world.vehicles:clear(car)
    Fleet.remove(world.vehicles, car)
    world.vehicles.changed = true
end

-- A door's interaction range can be smaller than its swing or lie on the opposite side.
local function doorway(world, car)
    local r = car.spec.extent + 4
    return world.grid:visit(car.x-r, car.z-r, car.x+r, car.z+r, function(cell)
        for _, door in ipairs(cell.doors) do
            local reach = math.max(1.3, door.depth or 0, door.w/2)
            if Collision.pedestrian({car}, door.x, door.z, reach) then return true end
        end
    end)
end

-- Do not block a standing spot, straddle a steep drop, park under a ceiling or obstruct a doorway.
local function clear(world, car)
    local spec = car.spec
    if doorway(world, car) then return false end
    local origin = {x = car.x, y = car.y + 0.3, z = car.z}
    if world:trace(origin, {x = car.x, y = car.y + 8, z = car.z}) < 1 then return false end
    for _, peer in pairs(world.players) do
        local spot = peer.standing
        if spot and Collision.pedestrian({car}, spot.x, spot.z, 0.45) then return false end
    end
    for side = -1, 1, 2 do
        for sign = -1, 1, 2 do
            local x, z = Chassis.point(car, side * spec.halfWidth, sign * spec.halfLength)
            if math.abs(world:height(x, z) - car.y) > 0.12 * spec.extent then return false end
        end
    end
    return true
end

-- Reuse the game's actual entry rules. A closer parked car could otherwise take the use action.
local function reachable(scene, player, car)
    local index = #scene.list+1
    scene.list[index] = car
    local nearest = scene:nearest(player)
    scene.list[index] = nil
    return nearest == car
end

-- Align the driver's door with the requester. Test the full rotated footprint before replacing anything.
local function find(world, player, spec)
    local scene = setmetatable({world = world, list = {}}, Garage)
    for _, other in pairs(world.vehicles.list) do
        if other ~= player.admin.car then scene.list[#scene.list+1] = other end
    end
    local pose, door = {x = player.x, z = player.z}, Seating.door({spec = spec}, 1)
    for _, step in ipairs({0, 2, -2, 4, 1, -1, 3, -3}) do
        pose.yaw = Chassis.angle(player.yaw + step * math.pi / 4)
        local x, z = Chassis.point(pose, -door.x - 0.7 * door.side, -door.z)
        local y = world:height(x, z)
        local car = {x = x, y = y, z = z, yaw = pose.yaw, spec = spec, speed = 0}
        if not Collision.blocked(scene, car, x, y, z, pose.yaw) and clear(world, car)
            and reachable(scene, player, car) then return car end
    end
end

-- The limiter at 280 km/h stays off for the car the player drives until somebody of the team switches it on again.
function Vehicles.limit(sim, player, held)
    local car = sim.world.vehicles.list[player.state.car]
    if not car or car.driver ~= player.id then return "invalid" end
    car.unleashed = not held
    return "limiter"
end

function Vehicles.spawn(sim, player, kind)
    if not models[kind] then return "invalid" end
    if Airfield.contains(player.x, player.z) then return "busy" end
    if player.state.floor ~= 0 or player.state.sitting or Actions.busy(player) then return "busy" end
    local world, fleet = sim.world, sim.world.vehicles
    local id = Fleet.available(fleet, player, kind)
    if not id then return "unavailable" end
    local position = find(world, player, models[kind])
    if not position then return "space" end
    Vehicles.release(world, player)
    local car = Fleet.add(fleet, id, position)
    player.admin.car, car.keeper = car, player
    fleet.changed = true
    return "parked"
end

return Vehicles
