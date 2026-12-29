local Packet = require("games.linden.replication.packet")
local Pose = require("games.linden.replication.pose")
local Ride = require("games.linden.vehicles.ride")
local Garage = require("games.linden.replication.garage")
local temporary = require("games.linden.admin.replication")
local Receiver = {}
Receiver.__index = Receiver

local function index(list)
    local byId = {}
    for _, object in ipairs(list) do byId[object.id] = object end
    return byId
end

-- A reconnect can reuse the client world. Undo only the poses touched by its last session.
function Receiver.new(world)
    temporary.reset(world.vehicles)
    local cars, bodies = index(world.vehicles.list), index(world.dynamic.list)
    for object, original in pairs(world.replicationOrigins or {}) do
        if (object.yaw and cars or bodies)[object.id] == object then
            Pose.apply(world, object, original, 1)
        end
    end
    Garage.reset(cars)
    world.replicationOrigins = {}
    return setmetatable({
        world = world, cars = cars, bodies = bodies, ticks = {}, pending = {}, fittings = {}, roofs = {},
        edge = world.grid and world.grid.edge or 24600,
    }, Receiver)
end

-- Joining and teleporting must never animate an object across the island.
local function accept(self, p, target, initial)
    if type(p) == "number" then
        p = temporary.receive(self, p, target)
        if not p then return end
    else
        local original = self.world.replicationOrigins[p]
        if not original then
            original = Pose.copy(p)
            original.row = Packet.row(p)
            self.world.replicationOrigins[p] = original
        end
        if target.row == original.row then target, initial = original, true end
    end
    if initial or Pose.jump(target, p) or (target.asleep and not target.held) or (p.driver and not target.driver) then
        self.pending[p] = nil
        if p.yaw then p.suspension, p.previousSpeed = nil, nil end
        Pose.apply(self.world, p, target, 1)
    else
        Pose.align(p, target)
        if p.held ~= target.held or p.asleep ~= target.asleep or p.driver ~= target.driver then
            Pose.apply(self.world, p, target, 0)
        end
        target.remaining = 1 / 20
        self.pending[p] = target
    end
end

-- A late reliable packet can contain both an outdated car and a still-current chair.
function Receiver:receive(data)
    if type(data) == "string" and data:sub(1, 5) == "obj G" then return Garage.receive(self, data) end
    local tick, changes, initial = Packet.decode(data, self)
    if not tick then return false end
    local applied = false
    for object, target in pairs(changes) do
        local last = self.ticks[object]
        if not last or tick > last then
            self.ticks[object], applied = tick, true
            accept(self, object, target, initial)
        end
    end
    return applied
end

-- Finish each transition in one sample interval even when the frame rate varies.
function Receiver:update(dt)
    if not (dt > 0) then return end
    Garage.update(self, dt)
    for object, target in pairs(self.pending) do
        local remaining = target.remaining
        if remaining - dt < 1e-8 then
            Pose.apply(self.world, object, target, 1)
            self.pending[object] = nil
        else
            Pose.apply(self.world, object, target, dt / remaining)
            target.remaining = remaining - dt
        end
    end
    Ride.observe(self.world, self.cars, dt)
end

return Receiver
