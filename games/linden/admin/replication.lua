local Bounds = require("games.linden.replication.bounds")
local Fleet = require("games.linden.admin.fleet")
local Packet = require("games.linden.replication.packet")
local Pose = require("games.linden.replication.pose")
local Temporary = {}

-- Only actual spawns extend the shared motion history. Leave the fixed build plan untouched.
function Temporary.sync(sender, events)
    local fleet, records = sender.fleet, sender.records
    local kept = {}
    fleet.changed = nil
    for i = #records, 1, -1 do
        local car = records[i].object
        if not car.temporary then break end
        if fleet.list[car.id] == car then
            kept[car] = true
        else
            sender.garage[car] = nil
            table.remove(records, i)
            if not fleet.list[car.id] then events[#events+1] = Packet.remove(car.id) end
        end
    end
    for _, car in pairs(fleet.list) do
        if car.temporary and not kept[car] then
            local pose = Bounds.sound(car, nil, sender.edge)
            local row = Packet.row(pose)
            records[#records+1] = {object = car, row = row, last = Pose.copy(pose)}
            events[#events+1] = row
        end
    end
end

function Temporary.reset(fleet)
    for _, car in pairs(fleet.list) do
        if car.temporary then Fleet.remove(fleet, car) end
    end
end

-- The receiver retains the last tick by ID after removal, rejecting delayed motion for that ID.
function Temporary.receive(receiver, id, target)
    local fleet, car = receiver.world.vehicles, receiver.cars[id]
    if target.removed then
        if car then
            receiver.pending[car], receiver.roofs[car], receiver.fittings[car] = nil, nil, nil
            receiver.cars[id] = nil
            Fleet.remove(fleet, car)
        end
        return
    end
    if not car then
        car = Fleet.add(fleet, id, target)
        receiver.cars[id] = car
        Pose.apply(receiver.world, car, target, 1)
        return
    end
    return car
end

return Temporary
