-- Hand a module under test its own garment files: a require whose Backstage opens them through the
-- given constructor. Everything else comes from the real modules.
return function(open)
    local name = "games.linden.character.backstage"
    local backstage = setmetatable({open = open}, {__index = require(name)})
    return function(wanted) return wanted == name and backstage or require(wanted) end
end
