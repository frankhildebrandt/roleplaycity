local Protocol = require("engine.protocol")
local Files = require("engine.records")
local Journal = require("engine.archive.journal")
local Profiles = {limit = 4096}
Profiles.__index = Profiles
local limit = Profiles.limit

function Profiles.new(directory)
    if directory == nil then return end
    assert(directory:find("%S") and not directory:find("%z"), "Invalid profile directory")
    return setmetatable({directory = directory}, Profiles)
end

-- Hex preserves distinct pseudonyms even on case-insensitive file systems.
function Profiles:path(name)
    if type(name) ~= "string" or not Protocol.validName(name) then return end
    return self.directory .. "/profile-" .. Files.hex(name) .. ".txt"
end

-- Only a missing file is a first visit. Never replace an unreadable record with a new one.
function Profiles:read(name)
    local path = self:path(name)
    if not path then return nil, "invalid profile name" end
    if not self:recover() then return nil, "cannot recover profile pair" end
    return Files.read(path, limit)
end

local function valid(data)
    return type(data) == "string" and #data > 0 and #data <= limit
end

-- A LAN round without a profile directory keeps one bounded roster for the life of the process.
-- Never evict a disconnected player to make room, as that would renew their starting balance.
function Profiles.temporary(capacity)
    local records, count, store = {}, 0, {temporary = true}
    function store:read(name)
        if type(name) ~= "string" or not Protocol.validName(name) then return nil, "invalid profile name" end
        if not records[name] and count >= capacity then return nil, "temporary roster full" end
        return records[name]
    end
    function store:write(name, data)
        local previous, err = self:read(name)
        if err or not valid(data) then return false end
        if not previous then count = count + 1 end
        records[name] = data
        return true
    end
    function store:writePair(a, first, b, second)
        if a == b or not records[a] or not records[b] or not valid(first) or not valid(second) then return false end
        records[a], records[b] = first, second
        return true
    end
    function store:readRecord(id)
        return records[id]
    end
    function store:writeGroup(changes)
        for id, data in pairs(changes) do
            if not id:find("/", 1, true) and (not records[id] or not valid(data)) then return false end
        end
        for id, data in pairs(changes) do records[id] = data end
        return true
    end
    return store
end

function Profiles:write(name, data)
    local path = self:path(name)
    return path ~= nil and valid(data) and self:recover() and Files.publish(path, data)
end

-- A single server owns its directory. Player and world transactions share one recovery gate.
function Profiles:recover()
    if not self.clean then self.clean = Journal.recover(self) end
    return self.clean
end

Profiles.readRecord = Journal.read
Profiles.writeGroup = Journal.write

function Profiles:writePair(a, first, b, second)
    if a == b or not self:path(a) or not self:path(b) or not valid(first) or not valid(second) then return false end
    return self:writeGroup({[a] = first, [b] = second})
end

return Profiles
