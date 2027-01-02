local Buckets = require("engine.world.buckets")
local Bounds = require("games.linden.replication.bounds")
local Packet = require("games.linden.replication.packet")
local Pose = require("games.linden.replication.pose")
local Garage = require("games.linden.replication.garage")
local Helm = require("games.linden.replication.helm")
local Plates = require("games.linden.replication.plates")
local Receiver = require("games.linden.replication.receiver")
local Stretchers = require("games.linden.replication.stretchers")
local temporary = require("games.linden.admin.replication")
local Replication = {receiver = Receiver.new}
local Sender = {}
Sender.__index = Sender
local range = 300

-- Capture the common build plan before the first simulation step.
function Replication.sender(world)
    local records = {}
    for _, list in ipairs({world.vehicles.list, world.dynamic.list}) do
        for _, p in ipairs(list) do
            if p.temporary then break end
            local row = Packet.row(p)
            records[#records + 1] = {object = p, last = Pose.copy(p), row = row, original = row}
        end
    end
    return setmetatable({records = records, joined = {}, frame = -1, fleet = world.vehicles, litters = world.litters,
                         garage = {}, plates = {}, edge = Bounds.edge(world)}, Sender)
end

function Sender:leave(id)
    self.joined[id] = nil
end

local function reliable(p, last)
    if Pose.jump(p, last) then return true end
    if p.yaw then
        return p.driver ~= last.driver or p.tumbling ~= last.tumbling or (p.speed == 0 and (last.speed ~= 0 or not p.driver))
    end
    return p.held ~= last.held or p.asleep ~= last.asleep or (p.asleep and not p.held)
end

-- A stationary load or steering wheel can stop changing without going to sleep.
-- Confirm its last lossy sample once after a short quiet period.
local function sample(self, record, tick)
    local p, last = record.object, record.last
    if not Pose.same(p, last) then
        p = Bounds.sound(p, last, self.edge)
        local row = Packet.row(p)
        local event = reliable(p, last)
        Pose.copy(p, last)
        if row ~= record.row then
            record.row = row
            if event then
                record.confirm = nil
                return "event"
            end
            record.confirm = tick + 12
            return "motion"
        end
    end
    if record.confirm and tick >= record.confirm then
        record.confirm = nil
        return "event"
    end
end

-- Share the same packet strings among all observers in a cell.
local function emit(id, tick, rows, send, reliable, initial)
    if not rows or #rows == 0 then return end
    rows.packets = rows.packets or Packet.batch(tick, rows, initial)
    for _, data in ipairs(rows.packets) do send(id, data, reliable) end
end

local function differences(records)
    local rows = {}
    for _, record in ipairs(records) do
        if record.row ~= record.original then rows[#rows + 1] = record.row end
    end
    return rows
end

local function sendAll(id, packets, send)
    if not packets then return end
    for _, data in ipairs(packets) do send(id, data, true) end
end

-- Only the driver needs the inner state of a car.
local function helm(self, id, player, tick, send)
    local car = player.state and self.fleet.list[player.state.car]
    local data = car and car.driver == player.id and car.clock and Helm.write(car, tick)
    if data then send(id, data, false) end
end

-- Sample the world once at 20 Hz. Whole 100 m cells cover the 300 m view with some
-- overlap. Distant players get motion at 1 Hz and the same reliable events as everyone.
function Sender:step(tick, players, send)
    local frame = math.floor(tick / 3)
    if frame <= self.frame or not next(players) then return end
    local distant = math.floor(frame / 20) ~= math.floor(self.frame / 20)
    self.frame = frame
    local events, motion, nearby = {}, {}, Buckets.new(100)
    if self.fleet.changed then temporary.sync(self, events) end
    for _, record in ipairs(self.records) do
        local kind = sample(self, record, tick)
        if kind == "event" then
            events[#events + 1] = record.row
        elseif kind == "motion" then
            if distant then
                motion[#motion + 1] = record.row
            else
                local p = record.last
                nearby:add(record.row, p.x - range, p.z - range, p.x + range, p.z + range)
            end
        end
    end
    local initial, joining
    for id in pairs(players) do
        if not self.joined[id] then joining = true break end
    end
    local changes, fittings = Garage.diff(self, tick, joining)
    local moves, stretchers = Stretchers.diff(self.litters, joining)
    local fresh, plates = Plates.diff(self, joining)
    for id, player in pairs(players) do
        if not self.joined[id] then
            initial = initial or differences(self.records)
            emit(id, tick, initial, send, true, true)
            sendAll(id, fittings, send)
            sendAll(id, stretchers, send)
            sendAll(id, plates, send)
            self.joined[id] = true
        else
            emit(id, tick, events, send, true)
            sendAll(id, changes, send)
            sendAll(id, moves, send)
            sendAll(id, fresh, send)
            emit(id, tick, distant and motion or nearby:at(player.x, player.z), send, false)
            helm(self, id, player, tick, send)
        end
    end
end

return Replication
