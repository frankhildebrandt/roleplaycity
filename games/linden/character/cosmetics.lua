local Figure = require("games.linden.character.figure")
local Cosmetics = {}

Cosmetics.labels = {
    lipstick = {"Natürlich", "Rosé", "Koralle", "Kirschrot", "Beere", "Bordeaux", "Rosenholz", "Pflaume",
        "Nude", "Pfirsich", "Orange", "Fuchsia", "Violett", "Königsblau", "Mitternachtsblau", "Schwarz"},
    eyeshadow = {"Aus", "Sand", "Bronze", "Mauve", "Pflaume", "Salbei", "Nachtblau", "Anthrazit",
        "Champagner", "Gold", "Rosa", "Kirschrot", "Türkis", "Königsblau", "Smaragd", "Schwarz"},
    eyeStyle = {"Klassisch", "Smokey Eyes", "Verwischt", "Verlaufene Mascara"},
    blush = {"Aus", "Aprikose", "Rosé", "Terrakotta"},
    eyeliner = {"Aus", "Braun", "Schwarz", "Flügel"},
    lashes = {"Natürlich", "Getuscht", "Dicht", "Lang"},
}

-- Match the pigment order in cosmetics.glsl. The first swatch leaves the skin unpainted.
Cosmetics.pigments = {
    lipstick = {false, 0xd96375, 0xed5238, 0xc71321, 0xa31f52, 0x6e111c, 0xa14a40, 0x6b214d,
        0xc4896f, 0xf28a6b, 0xf0561d, 0xd41f8e, 0x6a2c9c, 0x2344b5, 0x0f2158, 0x17131a},
    eyeshadow = {false, 0xedbf82, 0xa15729, 0x99597d, 0x5e2957, 0x5e7d5c, 0x263b61, 0x332e36,
        0xf3e3cf, 0xd9a02f, 0xf07fb0, 0xa81f2c, 0x1fa7a8, 0x2448c4, 0x0f7a4c, 0x120f13},
    blush = {false, 0xff703b, 0xf04561, 0xbd472b},
}

-- Reserve the low six bits for beard and freckles. The shader reads two palette indices per group.
-- The second half of both palettes and the style of the eyes follow above the published fields.
function Cosmetics.apply(look, skinPart, lashesPart)
    local lips, shadow = look.lipstick - 1, look.eyeshadow - 1
    local colors = lips % 8 + 8 * (shadow % 8)
    local accents = look.blush - 1 + 4 * (look.eyeliner - 1)
    local later = math.floor(lips / 8) + 2 * math.floor(shadow / 8) + 4 * (look.eyeStyle - 1)
    skinPart.variant = skinPart.variant % 64 + 64 * colors + 4096 * accents + 65536 * later
    lashesPart.variant = look.lashes - 1
end

-- Bits 20 to 22 carry how lean the body is, bit 23 the rig. Every piece of bare skin shows the same bones.
function Cosmetics.bones(look, parts)
    local code = 2^20 * (Figure.lean(look) + 8 * (2 - look.body))
    for _, part in ipairs(parts) do
        local variant = part.variant or 0
        if part.kind == 1 and variant >= 0 then part.variant = variant % 2^20 + code end
    end
end

return Cosmetics
