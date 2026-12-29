local Files = {}

-- Names remain distinct on case-insensitive file systems.
function Files.hex(key)
    return (key:gsub(".", function(c) return ("%02x"):format(c:byte()) end))
end

-- Missing, unreadable and empty records are distinct. Only a missing file is a first visit.
function Files.read(path, limit)
    local file, _, code = io.open(path, "rb")
    if not file then
        if code == 2 then return end
        return nil, "cannot open record"
    end
    local data, err = file:read(limit + 1)
    if not file:close() or err or not data or #data > limit then return nil, "cannot read record" end
    return data
end

-- Each server owns its directory. Discard an interrupted write without following its path.
local function create(path)
    local file, _, code = io.open(path, "wbx")
    if not file and code == 17 and os.remove(path) then file = io.open(path, "wbx") end
    return file
end

-- Publish only after the buffered write and close both succeeded on the same filesystem.
function Files.publish(path, data)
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

return Files
