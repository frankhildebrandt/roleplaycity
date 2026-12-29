local Recipe = require("engine.packages.recipe")
local Source = {}

local Local = require("engine.packages.local_source")

local function build(id)
    assert(Recipe.identifier(id), "Ungültige Paketkennung")
    local root = "packages/" .. id .. "/"
    local anchor = Local.read(root .. "place.lua", {})
    local module = Local.read(root .. "main.lua", {
        ipairs = ipairs, pairs = pairs, assert = assert, tonumber = tonumber, tostring = tostring,
        floor = math.floor, ceil = math.ceil, min = math.min, max = math.max,
    })
    return Recipe.compile(module, id, anchor)
end

function Source.compile(id, services)
    local code, err = Local.try(build, id)
    if not code then return nil, err end
    return Recipe.read(code, services)
end

return Source
