local Protocol = require("engine.protocol")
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
    local key = name:gsub(".", function(c) return ("%02x"):format(c:byte()) end)
    return self.directory .. "/profile-" .. key .. ".txt"
end

-- Only a missing file is a first visit. Never replace an unreadable record with a new one.
function Profiles:read(name)
    local path = self:path(name)
    if not path then return nil, "invalid profile name" end
    if not self:recover() then return nil, "cannot recover profile pair" end
    local file, _, code = io.open(path, "rb")
    if not file then
        if code == 2 then return end
        return nil, "cannot open profile"
    end
    local data, err = file:read(limit + 1)
    if not file:close() or err or not data or #data > limit then return nil, "cannot read profile" end
    return data
end

-- Each server owns its directory. Discard an interrupted write without following its path.
local function create(path)
    local file, _, code = io.open(path, "wbx")
    if not file and code == 17 and os.remove(path) then file = io.open(path, "wbx") end
    return file
end

-- Publish only after the buffered write and close both succeeded on the same filesystem.
local function publish(path, data)
    local temporary = path .. ".tmp"
    local file = create(temporary)
    if not file then return false end
    local written = file:write(data)
    local closed = file:close()
    local replace = os.replace or os.rename
    if written and closed and replace(temporary, path) then return true end
    os.remove(temporary)
    return false
end

local function valid(data)
    return type(data) == "string" and #data > 0 and #data <= limit
end

-- A LAN round without a profile directory keeps one bounded roster for the life of the process.
-- Never evict a disconnected player to make room, as that would renew their starting balance.
function Profiles.temporary(capacity)
    local records, count, store = {}, 0, {}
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
    return store
end

function Profiles:write(name, data)
    local path = self:path(name)
    return path ~= nil and valid(data) and self:recover() and publish(path, data)
end

-- A single server owns this directory. Replay both complete images before any later read or write.
function Profiles:recover()
    if self.clean then return true end
    local path = self.directory .. "/profile-pair.txn"
    local file, _, code = io.open(path, "rb")
    if not file then
        self.clean = code == 2
        return self.clean
    end
    local bound = 2 * limit + 64
    local record, err = file:read(bound + 1)
    if not file:close() or err or not record or #record > bound then return false end
    local a, n, b, m, start = record:match("^pair1 (%S+) (%d+) (%S+) (%d+)\n()")
    local first, second = self:path(a), self:path(b)
    n, m = tonumber(n), tonumber(m)
    if not first or not second or first == second or n < 1 or m < 1 or n > limit or m > limit
        or start + n + m ~= #record + 1 then return false end
    self.clean = publish(first, record:sub(start, start + n - 1))
        and publish(second, record:sub(start + n)) and os.remove(path) == true
    return self.clean
end

-- The rename of the journal commits the pair. A later failure must never roll back just one side.
function Profiles:writePair(a, first, b, second)
    if not self:path(a) or not self:path(b) or a == b or not valid(first) or not valid(second)
        or not self:recover() then return false end
    local record = ("pair1 %s %d %s %d\n"):format(a, #first, b, #second) .. first .. second
    if not publish(self.directory .. "/profile-pair.txn", record) then return false end
    self.clean = false
    if not self:recover() then io.stderr:write("Character profile pair pending recovery\n") end
    return true
end

return Profiles
