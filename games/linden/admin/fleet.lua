local models = require("games.linden.vehicles.catalog")
local parking = require("games.linden.vehicles.parking")
local Tuning = require("games.linden.vehicles.tuning")
local Fleet = {}

-- Posture encodes car IDs in 1..63. An extra ID identifies the same catalogue entry on every peer.
function Fleet.extra(id)
    return id > #parking and id <= 63
end

function Fleet.available(fleet, player, kind)
    for id = #parking + kind, 63, #models do
        local car = fleet.list[id]
        if not car or car.keeper == player then return id end
    end
end

-- Construct a car only after the server found a safe spot or the client received its first pose.
function Fleet.add(fleet, id, pose)
    local kind = (id - #parking - 1) % #models + 1
    local car = {
        id = id, kind = kind, spec = models[kind], model = 1, temporary = true,
        x = pose.x, y = pose.y, z = pose.z, yaw = pose.yaw,
        speed = 0, steer = 0, wheel = 0, crank = 0, roof = 0,
    }
    Tuning.apply(car, Tuning.stock)
    fleet.list[id] = car
    return car
end

function Fleet.remove(fleet, car)
    if fleet.meshes then fleet.meshes.custom[car] = nil end
    fleet.list[car.id] = nil
end

return Fleet
