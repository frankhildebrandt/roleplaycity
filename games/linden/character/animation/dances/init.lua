local Routine = require("games.linden.character.animation.dances.routine")

-- All dance styles in the order of the menu. Every file gives a label, the tempo in beats per minute, which music can
-- set later, and its dances. The IDs of the dances are their gesture IDs on the wire and never change.
local order = {"rock", "klassik", "hiphop", "techno", "schlager", "pole", "gogo", "buehne", "laufsteg", "samt", "nische", "schein", "kabine", "awkward", "groove"}
local Styles = {}

for i, name in ipairs(order) do
    local style = require("games.linden.character.animation.dances." .. name)
    for _, routine in ipairs(style) do Routine.pace(routine, style.tempo) end
    Styles[i] = style
end

return Styles
