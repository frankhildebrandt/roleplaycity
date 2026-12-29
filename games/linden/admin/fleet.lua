local models = require("games.linden.vehicles.catalog")
local parking = require("games.linden.vehicles.parking")
local limit = require("games.linden.posture").maxCar
local Fleet = {}

-- An extra ID identifies the same catalogue entry on every peer.
function Fleet.extra(id)
    return id > #parking and id <= limit
end

function Fleet.available(fleet, player, kind)
    for id = #parking + kind, limit, #models do
        local car = fleet.list[id]
        if not car or player and player.admin and player.admin.car == car then return id end
    end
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
