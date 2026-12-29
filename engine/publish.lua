-- Each path has a single writer. Discard an interrupted write without following its path.
local function create(path)
    local file, _, code = io.open(path, "wbx")
    if not file and code == 17 and os.remove(path) then file = io.open(path, "wbx") end
    return file
end

-- Publish only after the buffered write and close both succeeded on the same filesystem.
return function(path, data)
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
