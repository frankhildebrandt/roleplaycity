local Bounds = require("games.linden.replication.bounds")
local Packet = require("games.linden.replication.packet")
local Pose = require("games.linden.replication.pose")
local Ride = require("games.linden.vehicles.ride")
local Garage = require("games.linden.replication.garage")
local Riders = require("games.linden.vehicles.riders")
local Passage = require("games.linden.vehicles.passage")
local Pilot = require("games.linden.replication.pilot")
local Plates = require("games.linden.replication.plates")
local Swing = require("games.linden.vehicles.doors.swing")
local Timeline = require("games.linden.replication.timeline")
local Stretchers = require("games.linden.replication.stretchers")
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
    if world.litters then world.litters.list = {} end
    world.vehicles.passages, world.vehicles.seen, world.vehicles.debris = nil, nil, nil
    world.replicationOrigins = {}
    return setmetatable({
        timeline = Timeline.new(), pilot = Pilot.new(world), world = world, cars = cars, bodies = bodies, ticks = {}, pending = {}, fittings = {}, roofs = {},
        edge = Bounds.edge(world),
    }, Receiver)
end

-- Joining and teleporting must never animate an object across the island. The forecast shows the driver's own car, so
-- the common motion of that car waits until the driver leaves it.
local function accept(self, p, target, initial)
    if self.pilot:claims(p, target) then return end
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
        local queue = self.pending[p]
        Pose.align(queue and queue[#queue] or p, target)
        if p.held ~= target.held or p.asleep ~= target.asleep or p.driver ~= target.driver then
            Pose.apply(self.world, p, target, 0)
        end
        if not queue then
            queue = {since = math.max(self.timeline.shown, target.since)}
            self.pending[p] = queue
        end
        queue[#queue+1] = target
    end
end

-- A late reliable packet can contain both an outdated car and a still-current chair.
function Receiver:receive(data)
    local kind = type(data) == "string" and data:sub(1, 5)
    if kind == "obj G" then return Garage.receive(self, data) end
    if kind == "obj L" then return Stretchers.receive(self.world.litters, data) end
    if kind == "obj P" then return Plates.receive(self, data) end
    if kind == "obj O" then return self.pilot:correct(data) end
    local tick, changes, initial = Packet.decode(data, self)
    if not tick then return false end
    self.timeline:arrive(tick)
    local applied = false
    for object, target in pairs(changes) do
        local last = self.ticks[object]
        if not last or tick > last then
            self.ticks[object], applied, target.tick = tick, true, tick
            target.since = last and tick - last <= 9 and last or tick - 3
            accept(self, object, target, initial)
        end
    end
    return applied
end

-- Move one object through its confirmed places. Each stretch takes as long as it took on the server.
local function follow(self, object, queue, from, now)
    from = math.max(from, queue.since)
    while queue[1] and queue[1].tick <= now + 1e-6 do
        from = queue[1].tick
        Pose.apply(self.world, object, table.remove(queue, 1), 1)
    end
    local target = queue[1]
    if not target then self.pending[object] = nil
    elseif now > from then Pose.apply(self.world, object, target, (now - from) / (target.tick - from)) end
end

function Receiver:update(dt, players)
    if not (dt > 0) then return end
    Riders.observe(self.world.vehicles, players or {})
    Garage.update(self, dt)
    self.age = (self.age or 0) + dt
    Passage.observe(self.world.vehicles, players or {}, dt)
    Swing.step(self.world.vehicles, dt, self.age < 1)
    local from, now = self.timeline:advance(dt)
    for object, queue in pairs(self.pending) do follow(self, object, queue, from, now) end
    Ride.observe(self.world, self.cars, dt, self.pilot.car)
end

-- Drive the own car ahead of the server. Return the stamp that belongs to this input, or nothing on foot.
function Receiver:steer(...)
    return self.pilot:steer(...)
end

return Receiver
