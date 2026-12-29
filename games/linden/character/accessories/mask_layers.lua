local Costumes = require("games.linden.character.costumes")
local Masks = {veil = 19, theatre = 20, domino = 22, cage = 24, shield = 25, snorkel = 27}

-- Leave a beard visible below either eye mask.
function Masks.eyesOnly(look)
    return look.mask == Masks.theatre or look.mask == Masks.domino
end

-- A fastening around the crown needs tucked hair and room for the headgear.
function Masks.harness(look)
    return look.mask == Masks.cage or look.mask == Masks.shield or look.mask == Masks.snorkel
end

function Masks.coversEyes(look)
    return Masks.eyesOnly(look) or Masks.harness(look)
end

-- The low domino fits under a hat. The leaf tips need the space above the brow.
function Masks.coversHat(look)
    return look.mask == Masks.veil or look.mask == Masks.theatre or Masks.harness(look)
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
