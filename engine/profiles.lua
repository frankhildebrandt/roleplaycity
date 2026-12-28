local Protocol = require("engine.protocol")
local Profiles = {}
Profiles.__index = Profiles
local limit = 2048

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
function Profiles:write(name, data)
    local path = self:path(name)
    if not path or type(data) ~= "string" or #data == 0 or #data > limit then return false end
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

return Profiles
