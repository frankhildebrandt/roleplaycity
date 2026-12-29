local Codec = require("engine.archive.codec")
local Files = require("engine.records")
local Journal = {recordLimit = 1024*1024, limit = 8*1024*1024}
local suffix = "/profile-pair.txn"

function Journal.name(domain, key)
    if type(domain) ~= "string" or #domain > 32 or not domain:match("^[a-z][a-z0-9_]*$") then return end
    if type(key) ~= "string" or #key > 64 or not key:match("^[%w_%-]+$") then return end
    return domain .. "/" .. key
end

-- Construct paths from validated keys, including during crash recovery.
local function path(store, id)
    if type(id) ~= "string" then return end
    local domain, key = id:match("^([^/]+)/(.+)$")
    if not domain then return store:path(id), store.limit end
    if Journal.name(domain, key) then
        return store.directory .. "/world-" .. domain .. "-" .. Files.hex(key) .. ".dat", Journal.recordLimit
    end
end

function Journal.read(store, id)
    local file, limit = path(store, id)
    if not file or not store:recover() then return nil, "cannot recover world records" end
    return Files.read(file, limit)
end

local function valid(store, changes)
    if not changes or not next(changes) then return false end
    for id, data in pairs(changes) do
        local file, limit = path(store, id)
        if not file or type(data) ~= "string" or #data < 1 or #data > limit then return false end
    end
    return true
end

local function finish(store, changes)
    for id, data in pairs(changes) do
        if not Files.publish(path(store, id), data) then return false end
    end
    return os.remove(store.directory .. suffix) == true
end

-- Older servers could leave a committed transfer for two player profiles.
local function legacy(store, record)
    local a, n, b, m, start = record:match("^pair1 (%S+) (%d+) (%S+) (%d+)\n()")
    if not a or a == b or not store:path(a) or not store:path(b) then return end
    n, m = tonumber(n), tonumber(m)
    if start+n+m ~= #record+1 then return end
    return {[a] = record:sub(start, start+n-1), [b] = record:sub(start+n)}
end

function Journal.recover(store)
    local data, err = Files.read(store.directory .. suffix, Journal.limit)
    if not data then return not err end
    local changes
    if data:sub(1, 6) == "pair1 " then changes = legacy(store, data)
    else changes = Codec.decode(data, Journal.limit) end
    if not valid(store, changes) then return false end
    for id, bytes in pairs(changes) do
        if id:find("/", 1, true) and not Codec.decode(bytes, Journal.recordLimit) then return false end
    end
    return finish(store, changes)
end

-- One rename commits all changes. Block further operations until every replacement succeeds.
function Journal.write(store, changes)
    if not valid(store, changes) or not store:recover() then return false end
    local first, data = next(changes)
    if not next(changes, first) then return Files.publish(path(store, first), data) end
    local record = Codec.encode(changes, Journal.limit)
    if not record or not Files.publish(store.directory .. suffix, record) then return false end
    store.clean = finish(store, changes)
    if not store.clean then io.stderr:write("World records pending recovery\n") end
    return true
end

return Journal
