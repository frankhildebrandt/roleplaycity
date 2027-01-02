local Routine = require("games.linden.character.animation.dances.routine")

-- All dance styles in the order of the menu: first what fits any floor, then the pole and the shows. Every file gives a
-- label, its usual tempo in beats per minute, the range of tempos it also fits, the accents it likes and its dances.
-- The IDs of the dances are their gesture IDs on the wire and never change. "links" holds the short moves that lead
-- from one dance to another.
local order = {"rock", "klassik", "hiphop", "techno", "schlager", "gogo", "awkward", "groove",
    "pole", "stripclub", "buehne", "laufsteg", "schein", "rotlicht", "samt", "nische", "privat", "couch", "kabine"}
local Styles = {}

local function load(name)
    local style = require("games.linden.character.animation.dances." .. name)
    for _, routine in ipairs(style) do
        Routine.pace(routine, style.tempo, style.range)
        routine.style = style
    end
    return style
end

for i, name in ipairs(order) do Styles[i] = load(name) end
Styles.links = load("links")

return Styles
