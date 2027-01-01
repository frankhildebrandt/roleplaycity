-- All dance styles in the order of the menu. A style gives the tempo in beats per minute for its dances, so music
-- can set it later. The IDs of the dances are their gesture IDs on the wire and never change.
local Styles = {
    {label = "Schlager", tempo = 120, require("games.linden.character.animation.step_touch")},
}

return Styles
