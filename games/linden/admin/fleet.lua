local models = require("games.linden.vehicles.catalog")
local parking = require("games.linden.vehicles.parking")
local limit = require("games.linden.posture").maxCar
local Collision = require("games.linden.vehicles.collision")
local Fleet = {}

-- An extra ID identifies the same catalogue entry on every peer.
function Fleet.extra(id)
    return id > #parking and id <= limit
end

function Fleet.available(fleet, player, kind)
    for id = #parking + kind, limit, #models do
        local car = fleet.list[id]
        if not car or player and player.admin and player.admin.car == car and not car.impound then return id end
    end
end

-- Check the whole parked footprint of a model at a pose, including pedestrians and reserved exits.
function Fleet.clear(world, kind, pose)
    local car = {spec = models[kind], x = pose.x, z = pose.z, y = world:height(pose.x, pose.z), yaw = pose.yaw}
    if Collision.blocked(world.vehicles, car, car.x, car.y, car.z, car.yaw) then return end
    for _, player in pairs(world.players or {}) do
        local spot = player.standing
        if spot and Collision.pedestrian({car}, spot.x, spot.z, 0.4) then return end
    end
    return car
end

function Fleet.kind(id)
    return (id - #parking - 1) % #models + 1
end

-- Construct a car only after the server found a safe spot or the client received its first pose.
function Fleet.add(fleet, id, pose)
    local car = fleet:add(id, Fleet.kind(id), pose, pose.yaw)
    car.temporary = true
    return car
end

function Fleet.remove(fleet, car)
    if fleet.meshes then fleet.meshes.custom[car] = nil end
    fleet.list[car.id] = nil
end

return Fleet
