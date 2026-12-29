local Costumes = require("games.linden.character.costumes")
local Masks = {veil = 19, theatre = 20}

-- The wide hat and leaf tips both need a bare crown in the fitting mirror.
function Masks.coversHat(look)
    return look.mask == Masks.veil or look.mask == Masks.theatre
end

-- Only the beekeeper's suit needs the expanded bell over its standing collar.
function Masks.highCollar(look)
    return look.mask == Masks.veil and look.costume == 25
end

-- A closed costume can hide even a mask with a built-in crown.
function Masks.visibleCrown(look)
    return Masks.coversHat(look) and not Costumes.masked(look)
end

return Masks
