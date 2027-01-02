local Protocol = require("engine.protocol")
local publish = require("engine.publish")
-- A full closet of a thousand named pieces fits several times over.
local Profiles = {limit = 262144}
Profiles.__index = Profiles
local limit = Profiles.limit

function Profiles.new(directory)
    if directory == nil then return end
    assert(directory:find("%S") and not directory:find("%z"), "Invalid profile directory")
    return setmetatable({directory = directory}, Profiles)
end

-- Hex preserves distinct pseudonyms even on case-insensitive file systems.
local function hex(name)
    return (name:gsub(".", function(c) return ("%02x"):format(c:byte()) end))
end

-- The file of a record beside the characters: a square of the world, the cupboard of a tenant or the account of an
-- organisation, which has a number or a word. They share the store and the journal, and no pseudonym can look like their
-- names. They count neither as a visitor nor as a seat.
local function beside(name)
    if type(name) ~= "string" then return end
    local i, j = name:match("^@(%-?%d%d?%d?%d?):(%-?%d%d?%d?%d?)$")
    if i then return ("ground-%s-%s"):format(i:gsub("-", "m"), (j:gsub("-", "m"))) end
    local tenant = name:match("^&(.+)$")
    if tenant and Protocol.validName(tenant) then return "cupboard-" .. hex(tenant) end
    local account = #name <= 16 and (name:match("^%$(%d+)$") or name:match("^%$(%l+)$"))
    if account then return "account-" .. account end
end

function Profiles:path(name)
    local file = beside(name)
    if file then return ("%s/%s.txt"):format(self.directory, file) end
    if type(name) ~= "string" or not Protocol.validName(name) then return end
    return self.directory .. "/profile-" .. hex(name) .. ".txt"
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

local function valid(data)
    return type(data) == "string" and #data > 0 and #data <= limit
end

-- A LAN round without a profile directory keeps one bounded roster for the life of the process.
-- Never evict a disconnected player to make room, as that would renew their starting balance.
function Profiles.temporary(capacity)
    local records, count, store = {}, 0, {}
    function store:read(name)
        if beside(name) then return records[name] end
        if type(name) ~= "string" or not Protocol.validName(name) then return nil, "invalid profile name" end
        if not records[name] and count >= capacity then return nil, "temporary roster full" end
        return records[name]
    end
    function store:write(name, data)
        local previous, err = self:read(name)
        if err or not valid(data) then return false end
        if not previous and not beside(name) then count = count + 1 end
        records[name] = data
        return true
    end
    function store:archive(name)
        records[name] = nil
    end
    function store:writePair(a, first, b, second)
        if a == b or not records[a] or not (records[b] or beside(b)) or not valid(first) or not valid(second) then return false end
        records[a], records[b] = first, second
        return true
    end
    return store
end

-- A power cut can leave a copy empty or cut off. Every record ends with a line break.
local function torn(copy, data)
    return copy:sub(-1) ~= "\n" or #copy < #data and data:sub(1, #copy) == copy
end

-- Put a record aside under a label before its format changes. The first complete copy of a label stays forever.
function Profiles:keep(name, label, data)
    local path = self:path(name)
    if not path or not valid(data) then return false end
    path = path .. "." .. label
    local file, _, code = io.open(path, "rb")
    if not file then return code == 2 and publish(path, data) end
    local copy, err = file:read("*a")
    if not file:close() or err or not copy then return false end
    return not torn(copy, data) or publish(path, data)
end

local function exists(path)
    local file, _, code = io.open(path, "rb")
    if file then file:close() end
    return file ~= nil or code ~= 2
end

-- Put a record away under a label. After that the name is free again. Without a record nothing happens. What already has
-- this label stays, and the next record gets a number.
function Profiles:archive(name, label)
    local path = self:path(name)
    if not path or not self:recover() then return false end
    local target, number = path .. "." .. label, 1
    while exists(target) and number < 100 do number, target = number + 1, ("%s.%s-%d"):format(path, label, number + 1) end
    return not exists(target) and os.rename(path, target) == true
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
