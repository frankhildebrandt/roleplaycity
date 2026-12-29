-- Local authoring only. The network protocol accepts compiled recipes, never source.
local Local = {}

function Local.text(path, limit)
    local file = assert(io.open(path, "rb"))
    limit = limit or 32768
    local source = file:read(limit + 1)
    file:close()
    assert(source and #source <= limit, "Leere oder zu große Lua-Datei")
    return source
end

function Local.read(path, env, limit)
    local source = Local.text(path, limit)
    local chunk = assert(load(source, "@" .. path, "t", env or {}))
    jit.off(chunk, true)
    return chunk(), source
end

-- Keep accidental loops in trusted project files from monopolizing a game frame.
function Local.try(fn, ...)
    local previous, mask, count = debug.gethook()
    debug.sethook(function() error("Lua überschreitet das Rechenbudget", 0) end, "", 100000)
    local ok, value = pcall(fn, ...)
    debug.sethook(previous, mask, count)
    if not ok then return nil, tostring(value):sub(1, 512) end
    return value
end

return Local
