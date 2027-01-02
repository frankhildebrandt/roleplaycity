-- Private cars on the road: how they leave their garage and how they get back into it.
local Fleet = require("games.linden.admin.fleet")
local Condition = require("games.linden.replication.condition")
local Tuning = require("games.linden.vehicles.tuning")
local Road = {near = 45}                                -- farther than any bay is from its counter

function Road.occupied(car)
    return car.riders ~= nil and next(car.riders) ~= nil
end

-- Take an empty car off the road. It comes back from this garage in the same state.
function Road.store(world, deed, garage)
    local deeds, car = world.deeds, deed.car
    deeds:note(deed)
    deeds:move(deed, garage)
    deeds.road[car], deed.car = nil, nil
    Fleet.remove(world.vehicles, car)
    world.vehicles.changed = true
end

-- Whether somebody with a key is still close to a car.
local function attended(world, car)
    for _, player in pairs(world.players) do
        if player.keys and player.keys[car.plate] and (player.x - car.x)^2 + (player.z - car.z)^2 < Road.near^2 then return true end
    end
    return false
end

-- Take the cars that somebody left behind out of the bays, so they do not block the handover for everybody else.
local function sweep(world, place)
    local stored = {}
    for car, deed in pairs(world.deeds.road) do
        for _, bay in ipairs(place.bays) do
            if (car.x - bay.x)^2 + (car.z - bay.z)^2 < 3^2 and car.speed == 0 and not Road.occupied(car) and not attended(world, car) then
                stored[#stored + 1] = deed
                break
            end
        end
    end
    for _, deed in ipairs(stored) do Road.store(world, deed, place.id) end
    return stored
end

-- Cars come back at street level, also in a house with several decks.
local function vacant(world, place, kind)
    for _, bay in ipairs(place.bays) do
        local pose = (bay.level or 0) == 0 and Fleet.clear(world, kind, bay)
        if pose then return pose end
    end
end

-- A number of the fleet and a free bay for a model. Otherwise the reason, "sold" or "full". The third result lists the
-- cars that had to make room.
function Road.room(world, place, kind)
    local pose, stored = vacant(world, place, kind), {}
    if not pose then
        stored = sweep(world, place)
        pose = vacant(world, place, kind)
    end
    if not pose then return nil, "full", stored end
    local id = Fleet.available(world.vehicles, nil, kind)
    if not id then return nil, "sold", stored end
    return {id = id, pose = pose}, nil, stored
end

function Road.bring(world, deed, room)
    local car = Fleet.add(world.vehicles, room.id, room.pose)
    car.plate, car.doors = deed.plate, deed.doors
    Tuning.apply(car, deed.code)
    Condition.apply(car, Condition.read(deed.condition, 1))
    deed.car, world.deeds.road[car], world.vehicles.changed = car, deed, true
end

-- Fuel, damage and parts change while somebody drives or works on a car.
function Road.watch(world)
    for _, deed in pairs(world.deeds.road) do world.deeds:note(deed) end
end

return Road
