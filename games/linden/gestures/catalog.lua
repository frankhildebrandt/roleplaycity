-- Action IDs follow the order of the shared, renderer-independent animation definitions.
local function labels(definitions)
    local names = {}
    for id, definition in ipairs(definitions) do names[id] = definition.label end
    return names
end

local Catalog = {
    emote = labels(require("games.linden.character.animation.emotes")),
    walk = labels(require("games.linden.character.animation.walks")),
    seat = labels(require("games.linden.character.animation.crossing").styles),
    kinds = {"emote", "walk", "seat"},
}

-- Turn the position in the palette into a kind and its action ID.
function Catalog.find(index)
    for _, kind in ipairs(Catalog.kinds) do
        if index <= #Catalog[kind] then return kind, index end
        index = index - #Catalog[kind]
    end
end

-- The number of cells in front of a kind, or of all cells without one.
function Catalog.before(kind)
    local count = 0
    for _, name in ipairs(Catalog.kinds) do
        if name == kind then return count end
        count = count + #Catalog[name]
    end
    return count
end

return Catalog
