-- Action IDs follow the order of the shared, renderer-independent animation definitions.
local function labels(definitions)
    local names = {}
    for id, definition in ipairs(definitions) do names[id] = definition.label end
    return names
end

return {
    emote = labels(require("games.linden.character.animation.emotes")),
    walk = labels(require("games.linden.character.animation.walks")),
}
