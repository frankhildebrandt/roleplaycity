-- Which job may lock which door. Every station owns the doors of its building, the server team hands out others. A door
-- may ask for a lowest rank. Its own owner replaces the one it gets from the building.
local Night = require("games.linden.doors.night")
local Stations = require("games.linden.jobs.stations")
local Locks = {offset = 100000000, most = 2000}
Locks.__index = Locks

-- Checkpoints and interlocks follow their own rules.
local function lockable(door)
    return not door.access and not door.teamOnly
end

local function each(objects, visit)
    for _, name in ipairs({"kcpdDoors", "slidingDoors", "polizeiDoors", "motelDoors"}) do
        for _, door in ipairs(objects[name] or {}) do visit(door) end
    end
    for _, door in pairs(objects.entrances or {}) do visit(door) end
end

-- A lock is a second replicated number of its door, far above all others. Both ends prepare the same doors.
function Locks.prepare(world)
    each(world.objects, function(door)
        if lockable(door) then door.lockId = door.id + Locks.offset end
    end)
end

-- The place names a door, since its number moves when somebody builds a house before it.
function Locks.key(door)
    return ("%d %.1f %.1f"):format(door.floor or 0, door.x, door.z)
end

function Locks.new(world, jobs)
    local self = setmetatable({world = world, jobs = jobs, entries = {}, doors = {}}, Locks)
    each(world.objects, function(door)
        if door.lockId then self.doors[#self.doors + 1] = {door = door, key = Locks.key(door), base = Stations.at(door.x, door.z)} end
    end)
    return self
end

function Locks:load(database)
    for _, row in ipairs(database:read("SELECT door, job, lowest, name FROM job_doors")) do
        self.entries[row[1]] = {key = row[1], job = tonumber(row[2]), lowest = tonumber(row[3]), name = row[4]}
    end
end

local function owns(self, rank, key, station)
    local entry = self.entries[key]
    if entry then return entry.job == rank.job.id and rank:reaches(entry.lowest) end
    return station ~= nil and station == rank.job.base
end

-- Doors open with the job alone, nobody has to be on duty for it.
function Locks:may(player, door)
    local rank = player.rank
    return door.lockId ~= nil and rank ~= nil and rank:may("doors") and owns(self, rank, Locks.key(door), Stations.at(door.x, door.z))
end

-- The numbers of all doors a rank may lock.
function Locks:of(rank)
    local list = {}
    if not rank or not rank:may("doors") then return list end
    for _, item in ipairs(self.doors) do
        if owns(self, rank, item.key, item.base) then list[#list + 1] = item.door.id end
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

-- Except for the doors that are shut for the night, nobody stays locked in or out when the last one who could open the door has left.
function Locks:release(players)
    for _, item in ipairs(self.doors) do
        if self.world.open[item.door.lockId] and not Night.keeps(self.world, item.door) then
            local keeper = false
            for _, player in pairs(players) do keeper = keeper or self:may(player, item.door) end
            if not keeper then self.world.open[item.door.lockId] = nil end
        end
    end
end

return Locks
