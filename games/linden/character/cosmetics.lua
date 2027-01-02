local Dyes = require("games.linden.character.dyes")
local Figure = require("games.linden.character.figure")
local Cosmetics = {}

-- The order is part of the saved figures. Append new choices at the end.
Cosmetics.labels = {
    lipstick = {"Natürlich", "Rosé", "Koralle", "Kirschrot", "Beere", "Bordeaux", "Rosenholz", "Pflaume",
        "Nude", "Pfirsich", "Orange", "Fuchsia", "Violett", "Königsblau", "Mitternachtsblau", "Schwarz"},
    eyeshadow = {"Aus", "Sand", "Bronze", "Mauve", "Pflaume", "Salbei", "Nachtblau", "Anthrazit",
        "Champagner", "Gold", "Rosa", "Kirschrot", "Türkis", "Königsblau", "Smaragd", "Schwarz"},
    eyeStyle = {"Klassisch", "Smokey Eyes", "Verwischt", "Verlaufene Mascara",
        "Natürlich", "Soft Glam", "Halo", "Semi Cut Crease", "Cut Crease", "Farbverlauf", "Smokey bis zur Schläfe",
        "Soft Smokey", "Dunkler Außenwinkel", "Vom Wimpernkranz", "Lift", "Leuchtend", "Rundum getönt",
        "Nur Lidfalte", "Frisch und hell", "Hohe Lidfalte", "Gestreckt", "Unterlid", "Smokey mit buntem Unterlid",
        "Bis zur Braue"},
    shadowFinish = {"Matt", "Satin", "Schimmer", "Glitzer"},
    blush = {"Aus", "Aprikose", "Rosé", "Terrakotta", "Pfirsich", "Koralle", "Altrosa", "Beere",
        "Pflaume", "Mauve", "Himbeere", "Zartrosa", "Bronze", "Ziegelrot", "Flieder", "Nude"},
    blushStyle = {"Klassisch", "Äpfelchen", "Draping zur Schläfe", "Sonnengeküsst", "Igari", "Douyin", "Lifting",
        "E-Girl", "Puppe", "Unter dem Wangenknochen"},
    eyeliner = {"Aus", "Braun", "Schwarz", "Flügel",
        "Feine Linie", "Katzenauge", "Schmaler Schwung", "Fallender Schwung", "Doppelter Schwung", "Winehouse",
        "Extra kräftig", "Klassischer Balken", "Offene Flügel", "Arabisch", "Offene Mitte", "Waagerechte Spitze",
        "Schlafzimmerblick", "Fallendes Dreieck", "Halb umrandet", "Sweet & Spicy", "Stumpfes Dreieck", "Fuchs",
        "K-Pop", "Fallend mit Innenwinkel", "Umgekehrter Haken", "Weich verwischt", "Panda", "Schwebende Linie",
        "Innenwinkel", "Kajal rundum", "Perlenreihe", "Sirene"},
    lashes = {"Natürlich", "Getuscht", "Dicht", "Lang", "Ohne", "Puppe", "Katzenauge", "Wispy", "Manga",
        "Volumen", "Dramatisch", "Nur oben", "Nur unten", "Fächer oben", "Unterlid betont", "Offener Blick"},
    browStyle = {"Natürlich", "Gefüllt", "Scharf gezeichnet", "Hochgebürstet", "Gebleicht", "Mit Schlitz", "Ohne",
        "Bleistiftdünn"},
    lipStyle = {"Satin", "Matt", "Gloss", "Ombré", "Dunkle Kontur", "Verwischt", "Überzeichnet", "Lack",
        "Metallic", "Glitzer", "Nur Konturenstift", "Gebissen"},
    complexion = {"Ohne", "Ebenmäßig", "Mattiert", "Porzellan", "Taufrisch", "Leichenblass", "Nur Concealer"},
    contour = {"Ohne", "Dezent", "Definiert", "Stark", "Nur Wangen", "Nur Nase", "Bronzer"},
    highlighter = {"Ohne", "Dezent", "Strahlend", "Eisig", "Gold", "Rosé", "Glass Skin"},
    facePaint = {"Ohne", "Strasssteine", "Glitzertränen", "Sterne", "Herzen", "Bunte Sprossen", "Balken unter den Augen",
        "Augenband", "Clown", "Harlekin", "Totenkopf", "Halber Totenkopf", "Corpse Paint", "Katze", "Leopard",
        "Spinnennetz", "Zugenähter Mund", "Pop-Art", "Goldriss", "Schuppen", "Vampir", "Blitz", "Schmetterling",
        "Streifen auf den Wangen"},
}

-- These colours come from the palette of the salon. Choice one keeps the colour of the style.
Cosmetics.dyed = {eyeAccent = "Passend zum Lidschatten", linerColor = "Schwarz", lashColor = "Schwarz",
                  paintColor = "Wie Motiv"}
for key, first in pairs(Cosmetics.dyed) do Cosmetics.labels[key] = {first, unpack(Dyes.labels.hairDye, 2)} end

-- The first swatch leaves the skin unpainted.
Cosmetics.pigments = {
    lipstick = {false, 0xd96375, 0xed5238, 0xc71321, 0xa31f52, 0x6e111c, 0xa14a40, 0x6b214d,
        0xc4896f, 0xf28a6b, 0xf0561d, 0xd41f8e, 0x6a2c9c, 0x2344b5, 0x0f2158, 0x17131a},
    eyeshadow = {false, 0xedbf82, 0xa15729, 0x99597d, 0x5e2957, 0x5e7d5c, 0x263b61, 0x332e36,
        0xf3e3cf, 0xd9a02f, 0xf07fb0, 0xa81f2c, 0x1fa7a8, 0x2448c4, 0x0f7a4c, 0x120f13},
    blush = {false, 0xff8247, 0xed4a66, 0xcf331c, 0xff9e78, 0xff5a4a, 0xc96a72, 0x9e2348,
        0x7d2c55, 0xb0688c, 0xe0245e, 0xffa3b5, 0xa8623a, 0xb5402a, 0xb48ad6, 0xcf9478},
}

-- Later choices do not fit the slots they were published with. Every new slot has its width in bits.
Cosmetics.higher = {{"eyeStyle", 8, 2}, {"blush", 4, 2}, {"eyeliner", 4, 3}, {"lashes", 4, 2}}
Cosmetics.fields = {{"eyeAccent", 8}, {"shadowFinish", 2}, {"linerColor", 8}, {"lashColor", 8}, {"browStyle", 3},
    {"lipStyle", 4}, {"blushStyle", 4}, {"complexion", 3}, {"contour", 3}, {"highlighter", 3}, {"facePaint", 5},
    {"paintColor", 8}}

-- A placement shows nothing without its colour. The editor picks this one with it.
Cosmetics.needs = {eyeStyle = {"eyeshadow", 3}, eyeAccent = {"eyeshadow", 3}, shadowFinish = {"eyeshadow", 3},
                   blushStyle = {"blush", 3}, linerColor = {"eyeliner", 3}, paintColor = {"facePaint", 4}}

-- Smoky styles use black kohl when no shadow is chosen. The other ones need a colour.
local kohl, black, brown, mascara = 0x131013, 0x0b0709, 0x38190f, 0x0b0808
local motifs = {[2] = 0xf4f6ff, [3] = 0xe9f2ff, [4] = 0xffd76a, [5] = 0xe5355f, [6] = 0xffc24d, [7] = 0x151317, [8] = 0x16131a,
    [9] = 0x2a5fd0, [10] = 0xb3122a, [14] = 0x161114, [15] = 0xb9742c, [16] = 0x141014, [17] = 0x2a0d10, [18] = 0xe0485e,
    [19] = 0xe5b040, [20] = 0x27b3a6, [21] = 0x7d0712, [22] = 0xd6202c, [23] = 0x2f7fe0, [24] = 0x2a6cc4}

-- Mix two colours of a palette.
local function mixed(a, b, share)
    local result = 0
    for _, place in ipairs({65536, 256, 1}) do
        local x, y = math.floor(a / place) % 256, math.floor(b / place) % 256
        result = result + place * math.floor(x + (y - x) * share + 0.5)
    end
    return result
end

local function dye(look, key, fallback)
    return Dyes.colors[look[key]] or fallback
end

-- The face takes a colour and a style in each zone of the shader. Its variant keeps beard and freckles in the low six
-- bits, the seventh one marks make-up.
function Cosmetics.apply(look, skin, brows)
    local shadow = Cosmetics.pigments.eyeshadow[look.eyeshadow]
    local smoky = look.eyeStyle > 1 and look.eyeStyle < 5
    local zones = {
        {1, shadow or kohl, (shadow or smoky) and look.eyeStyle or 0},
        {2, dye(look, "eyeAccent", mixed(shadow or kohl, 0xffe9cf, 0.62)), look.shadowFinish - 1},
        {3, dye(look, "linerColor", look.eyeliner == 2 and brown or black), look.eyeliner - 1},
        {4, Cosmetics.pigments.lipstick[look.lipstick] or 0, look.lipStyle - 1 + (look.lipstick > 1 and 16 or 0)},
        {5, Cosmetics.pigments.blush[look.blush] or 0, look.blush > 1 and look.blushStyle or 0},
        {6, dye(look, "paintColor", motifs[look.facePaint] or 0), look.facePaint - 1},
        {7, brows, Cosmetics.drawnBrows(look) and look.browStyle - 1 + 8 * (look.brows - 1) or 0},
        {8, 0, look.complexion - 1 + 8 * (look.contour - 1) + 64 * (look.highlighter - 1)},
    }
    local painted = false
    for i, zone in ipairs(zones) do painted = painted or i ~= 2 and zone[3] > 0 end
    skin.zones, skin.variant = painted and zones or nil, skin.variant % 64 + (painted and 64 or 0)
end

-- Pencil and gel replace the loose hairs. A shaved brow leaves nothing.
function Cosmetics.drawnBrows(look)
    return look.browStyle > 1 and look.browStyle ~= 5 and look.browStyle ~= 7
end

function Cosmetics.brows(look, color)
    if look.browStyle == 5 then return mixed(color, 0xf2d9b4, 0.85) end
    return look.browStyle == 1 and color or nil
end

-- False lashes have an atlas of their own. The coat adds 16 for them, 32 hides the upper and 64 the lower lashes.
-- The rest is the length in steps of 128.
local glued = {[6] = {"doll", 256}, [7] = {"cat", 256}, [8] = {"wispy", 256}, [9] = {"manga", 384}, [10] = {"volume", 256},
               [11] = {"drama", 384}, [12] = {"volume", 64 + 128}, [13] = {"drama", 32}, [14] = {"cat", 64 + 384},
               [15] = {"under", 0}, [16] = {"doll", 64 + 384}}

-- Return the texture of the lashes, their coat and the colour of the mascara. Shaved lids have none.
function Cosmetics.lashes(look)
    local style = look.lashes
    if style == 5 then return end
    local color = dye(look, "lashColor", style == 2 and 0x0f0907 or mascara)
    if style < 5 then return "lashes.png", look.lashColor > 1 and math.max(1, style - 1) or style - 1, color end
    local form = glued[style]
    return "lashes-" .. form[1] .. ".png", 16 + form[2], color
end

-- Bits 20 to 22 carry how lean the body is, bit 23 the rig. Every piece of bare skin shows the same bones.
function Cosmetics.bones(look, parts)
    local code = 2^20 * (Figure.lean(look) + 8 * (2 - look.body))
    for _, part in ipairs(parts) do
        local variant = part.variant or 0
        if part.kind == 1 then
            -- A negative sign marks skin below open fabric. Keep the fabric marker in the low bits.
            local sign = variant < 0 and -1 or 1
            part.variant = sign * (math.abs(variant) % 2^20 + code)
        end
    end
end

return Cosmetics
