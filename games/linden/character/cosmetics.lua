local Figure = require("games.linden.character.figure")
local Cosmetics = {}

Cosmetics.labels = {
    lipstick = {"Natürlich", "Rosé", "Koralle", "Kirschrot", "Beere", "Bordeaux", "Rosenholz", "Pflaume"},
    eyeshadow = {"Aus", "Sand", "Bronze", "Mauve", "Pflaume", "Salbei", "Nachtblau", "Anthrazit"},
    blush = {"Aus", "Aprikose", "Rosé", "Terrakotta"},
    eyeliner = {"Aus", "Braun", "Schwarz", "Flügel"},
    lashes = {"Natürlich", "Getuscht", "Dicht", "Lang"},
}

-- Reserve the low six bits for beard and freckles. The shader reads two palette indices per group.
function Cosmetics.apply(look, skinPart, lashesPart)
    local colors = look.lipstick - 1 + 8 * (look.eyeshadow - 1)
    local accents = look.blush - 1 + 4 * (look.eyeliner - 1)
    skinPart.variant = skinPart.variant % 64 + 64 * colors + 4096 * accents
    lashesPart.variant = look.lashes - 1
end

-- Bits 16 to 18 carry how lean the body is, bit 19 the rig. Every piece of bare skin shows the same bones.
function Cosmetics.bones(look, parts)
    local code = 65536 * (Figure.lean(look) + 8 * (2 - look.body))
    for _, part in ipairs(parts) do
        local variant = part.variant or 0
        if part.kind == 1 and variant >= 0 then part.variant = variant % 65536 + code end
    end
end

return Cosmetics
