-- Lists every file that Lua has looked for since this module was loaded, including those that do not exist.
local Sources = {list = {}}
local seen = {}

local function note(name)
    if not seen[name] then
        seen[name] = true
        Sources.list[#Sources.list + 1] = name
    end
end

local open, search = io.open, package.loaders[2]
io.open = function(name, mode)
    if not (mode or "r"):find("^[wa]") then note(name) end
    return open(name, mode)
end

-- Follow the search for a module up to the first hit.
package.loaders[2] = function(module)
    local place = module:gsub("%.", "/")
    for pattern in package.path:gmatch("[^;]+") do
        local name = pattern:gsub("%?", place)
        note(name)
        local file = open(name)
        if file then
            file:close()
            break
        end
    end
    return search(module)
end

return Sources
