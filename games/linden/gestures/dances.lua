local Styles = require("games.linden.character.animation.dances")
local Dance = require("games.linden.gestures.dance")

-- The page with all dances, one group per style.
local Dances = {label = "Tanzen", note = "Im Stand mit freien Händen", stop = "dance:stop", leave = "Tanz beenden", groups = {}}

for i, style in ipairs(Styles) do
    local group = {label = style.label}
    for k, dance in ipairs(style) do
        group[k] = {label = dance.label, note = dance.note, action = "emote:" .. dance.id, id = dance.id}
    end
    Dances.groups[i] = group
end

-- Mark the running dance. Whoever is not dancing has no current entry.
function Dances.current(me)
    local id = Dance.current(me.state)
    for i, group in ipairs(Dances.groups) do
        for k, item in ipairs(group) do
            if item.id == id then return i, k end
        end
    end
end

return Dances
