local Recipe = require("engine.packages.recipe")
local Source = {}

-- Only the local authoring tools call this. No package file is ever opened from a server message.
local function script(path, env)
    local file = assert(io.open(path, "rb"))
    local source = file:read(32769)
    file:close()
    assert(source and #source <= 32768 and source:byte() ~= 27, path .. " erwartet Lua-Quelltext bis 32 KiB")
    local chunk = assert(loadstring(source, "@" .. path))
    setfenv(chunk, env)
    jit.off(chunk, true)
    return chunk()
end

local function build(id)
    assert(Recipe.identifier(id), "Ungültige Paketkennung")
    local root = "packages/" .. id .. "/"
    local anchor = script(root .. "place.lua", {})
    local module = script(root .. "main.lua", {
        ipairs = ipairs, pairs = pairs, assert = assert, tonumber = tonumber, tostring = tostring,
        floor = math.floor, ceil = math.ceil, min = math.min, max = math.max,
    })
    return Recipe.compile(module, id, anchor)
end

function Source.compile(id, services)
    local previous, mask, count = debug.gethook()
    debug.sethook(function() error("Paket überschreitet das Rechenbudget") end, "", 100000)
    local ok, code = pcall(build, id)
    debug.sethook(previous, mask, count)
    if not ok then return nil, tostring(code) end
    return Recipe.read(code, services)
end

return Source
