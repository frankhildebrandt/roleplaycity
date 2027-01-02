-- Which job may lock which door. Every station owns the doors of its building, the server team hands out others. A door
-- may ask for a lowest rank. Its own owner replaces the one it gets from the building.
local Breach = require("games.linden.doors.breach")
local Night = require("games.linden.doors.night")
local Shift = require("games.linden.jobs.shift")
local Stations = require("games.linden.jobs.stations")
local Locks = {offset = 100000000, most = 2000}
Locks.__index = Locks

-- Checkpoints and interlocks follow their own rules.
local function lockable(door)
    return not door.access and not door.teamOnly
end

local function each(objects, visit)
    for _, name in ipairs({"klintDoors", "slidingDoors", "polizeiDoors", "motelDoors"}) do
        for _, door in ipairs(objects[name] or {}) do visit(door) end
    end
    for _, door in pairs(objects.entrances or {}) do visit(door) end
end

-- A lock is a second replicated number of its door, far above all others, and the damage after a break-in a third. Both
-- ends prepare the same doors.
function Locks.prepare(world)
    world.breakable = {}
    each(world.objects, function(door)
        if not lockable(door) then return end
        door.lockId, door.brokenId = door.id + Locks.offset, door.id + Breach.offset
        world.breakable[door.brokenId] = door
    end)
end

-- The place names a door, since its number moves when somebody builds a house before it.
function Locks.key(door)
    return ("%d %.1f %.1f"):format(door.floor or 0, door.x, door.z)
end

function Locks.new(world, jobs)
    local self = setmetatable({world = world, jobs = jobs, entries = {}, doors = {}, byDoor = {}}, Locks)
    each(world.objects, function(door)
        if door.lockId then
            local item = {door = door, key = Locks.key(door), base = Stations.at(door.x, door.z)}
            self.doors[#self.doors + 1], self.byDoor[door] = item, item
        end
    end)
    return self
end

function Locks:load(database)
    for _, row in ipairs(database:read("SELECT door, job, lowest, name FROM job_doors")) do
        self.entries[row[1]] = {key = row[1], job = tonumber(row[2]), lowest = tonumber(row[3]), name = row[4]}
    end
    local states = {}
    for _, row in ipairs(database:read("SELECT door, locked, broken FROM door_states")) do
        states[row[1]] = {locked = row[2] == "t", broken = row[3] == "t"}
    end
    for _, item in ipairs(self.doors) do
        local state = states[item.key]
        if state then
            item.locked, item.broken = state.locked, state.broken
            self.world.open[item.door.lockId], self.world.open[item.door.brokenId] = state.locked or nil, state.broken or nil
        end
    end
end

local function owns(self, rank, key, station)
    local entry = self.entries[key]
    if entry then return entry.job == rank.job.id and rank:reaches(entry.lowest) end
    return station ~= nil and station == rank.job.base
end

local function opens(self, player, key, station)
    return Shift.find(player, function(rank) return rank:may("doors") and owns(self, rank, key, station) end) ~= nil
end

-- Doors open with any job of the figure, nobody has to be on duty for it.
function Locks:may(player, door)
    if not door.lockId then return false end
    return opens(self, player, Locks.key(door), Stations.at(door.x, door.z))
end

-- The numbers of all doors somebody may lock.
function Locks:of(player)
    local list = {}
    for _, item in ipairs(self.doors) do
        if opens(self, player, item.key, item.base) then list[#list + 1] = item.door.id end
    end
    return list
end

function Locks:list(job)
    local list = {}
    for _, entry in pairs(self.entries) do if entry.job == job.id then list[#list + 1] = entry end end
    table.sort(list, function(a, b) return a.name == b.name and a.key < b.key or a.name < b.name end)
    return list
end

function Locks:full()
    local count = 0
    for _ in pairs(self.entries) do count = count + 1 end
    return count >= Locks.most
end

function Locks:keep(entry)
    self.entries[entry.key] = entry
    self.jobs:write([[INSERT INTO job_doors (door, job, lowest, name) VALUES ($1, $2, $3, $4)
        ON CONFLICT (door) DO UPDATE SET job = excluded.job, lowest = excluded.lowest, name = excluded.name]],
        entry.key, entry.job, entry.lowest, entry.name)
end

function Locks:cut(entry)
    self.entries[entry.key] = nil
    self.jobs:write("DELETE FROM job_doors WHERE door = $1", entry.key)
end

-- Doors that asked for a deleted rank now ask for another one.
function Locks:pass(rank, heir)
    for _, entry in pairs(self.entries) do
        if entry.lowest == rank then
            entry.lowest = heir
            self:keep(entry)
        end
    end
end

-- The doors of a job that no longer exists. The database already removed them together with it.
function Locks:purge(job)
    for key, entry in pairs(self.entries) do if entry.job == job.id then self.entries[key] = nil end end
end

-- The police locks for good. Its doors and its seals stay closed without anybody around and after a restart.
local function lasting(self, item)
    local entry = self.entries[item.key]
    if Breach.sealed(self.world, item.door) then return true end
    if not entry then return item.base == 1 end
    local job = self.jobs.list[entry.job]
    return job ~= nil and job.base == 1
end

-- The night locks its doors again by itself after a restart, and in the morning nobody would open a saved lock.
local function save(self, item)
    local open = self.world.open
    local locked = open[item.door.lockId] == true and lasting(self, item) and not Night.keeps(self.world, item.door)
    local broken = open[item.door.brokenId] == true
    if locked == (item.locked or false) and broken == (item.broken or false) then return end
    item.locked, item.broken = locked, broken
    if not locked and not broken then return self.jobs:write("DELETE FROM door_states WHERE door = $1", item.key) end
    self.jobs:write([[INSERT INTO door_states (door, locked, broken) VALUES ($1, $2, $3)
        ON CONFLICT (door) DO UPDATE SET locked = excluded.locked, broken = excluded.broken]],
        item.key, locked and "t" or "f", broken and "t" or "f")
end

function Locks:keepState(door)
    save(self, self.byDoor[door])
end

-- Nobody stays locked out of the other jobs when the last one who could open the door has left. The night keeps its doors.
function Locks:release(players)
    for _, item in ipairs(self.doors) do
        if self.world.open[item.door.lockId] and not lasting(self, item) and not Night.keeps(self.world, item.door) then
            local keeper = false
            for _, player in pairs(players) do keeper = keeper or self:may(player, item.door) end
            if not keeper then self.world.open[item.door.lockId] = nil end
        end
        save(self, item)
    end
end

return Locks
