local Emotes = require("games.linden.character.animation.emotes")
local Dance = require("games.linden.gestures.dance")

-- Action IDs follow the order of the shared, renderer-independent animation definitions.
local function labels(definitions, count)
    local names = {}
    for id = 1, count or #definitions do names[id] = definitions[id].label end
    return names
end

-- Every area opens a page of its own, see gestures/area. Their buttons share one row of the palette.
local areas = {require("games.linden.gestures.dances"), require("games.linden.gestures.choreos"),
    require("games.linden.gestures.poses")}

local Catalog = {
    emote = labels(Emotes, Dance.first - 1),
    area = labels(areas), areas = areas,
    walk = labels(require("games.linden.character.animation.walks")),
    seat = labels(require("games.linden.character.animation.crossing").styles),
    kinds = {"emote", "area", "walk", "seat"},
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
