-- Keep the caches for the additional garment library out of the live renderer.
return function(name, rig)
    local library = require("tests.rig_double")(rig)
    local env = setmetatable({require = library}, {__index = _G})
    local function load(module)
        return setfenv(assert(loadfile("games/linden/character/" .. module .. ".lua")), env)()
    end
    local tailoring = load("tailoring")
    function env.require(module)
        if module == "games.linden.character.tailoring" then return tailoring end
        return library(module)
    end
    return load(name)
end
