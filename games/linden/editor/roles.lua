local Look = require("games.linden.character.look")
local Ownership = require("games.linden.character.ownership")

-- A look is a fitting-room suggestion. It never sets a job, permissions or permanent ink.
local Roles = {
    {"Kaischicht", {
        headwear = 26, hatColor = 30, top = 55, topColor = 30, coat = 104, coatColor = 61,
        bottom = 64, bottomColor = 85, socks = 5, shoeCut = 149, shoeColor = 30, shoeAccent = 52,
        wristL = 6, gloves = 2, glovesColor = 53,
    }},
    {"Schweißerei", {
        top = 56, topColor = 27, bottom = 64, bottomColor = 28, belt = 22, beltColor = 39, buckleColor = 19,
        mask = 10, armwear = 18, armColor = 6, armEnd = 3, socks = 5, shoeCut = 150, shoeColor = 6, shoeAccent = 52,
    }},
    {"Kellerpunk", {
        top = 57, topColor = 47, coat = 105, coatColor = 23, bottom = 62, bottomColor = 29,
        armwear = 19, armSide = 2, armEnd = 2, armColor = 23, belt = 23, beltColor = 3, buckleColor = 19,
        socks = 6, shoeCut = 151, shoeColor = 3, shoeAccent = 47, neck = 5, ringR3 = 5, earL = 3,
    }},
    {"Flickwerk", {
        headwear = 28, hatColor = 57, top = 58, topColor = 71, topPrint = 81, coat = 106, coatColor = 26,
        coatPrint = 74, bottom = 61, bottomColor = 94, belt = 24, beltColor = 40, buckleColor = 63,
        armwear = 20, armColor = 35, armEnd = 2, socks = 5, shoeCut = 152, shoeColor = 35, shoeAccent = 32,
    }},
    {"Letzte Fähre", {
        headwear = 27, hatColor = 23, mask = 7, top = 59, topColor = 83, coat = 107, coatColor = 30,
        bottom = 63, bottomColor = 22, belt = 25, beltColor = 85, buckleColor = 20,
        socks = 7, shoeCut = 153, shoeColor = 29, shoeAccent = 81, wristR = 7,
    }},
    {"Sielkrähen", {
        top = 60, topColor = 1, coat = 108, coatColor = 48, shorts = 5, shortsColor = 1, mask = 8,
        armwear = 21, armColor = 1, armEnd = 2, armSide = 2, socks = 7, shoeCut = 153, shoeColor = 1,
        shoeAccent = 48, ringR2 = 7,
    }},
    {"Am Spieltisch", {
        eyewear = 37, frameColor = 62, top = 61, topColor = 2, coat = 109, coatColor = 9, coatClosure = 2,
        bottom = 58, bottomColor = 30, belt = 26, beltColor = 23, buckleColor = 62,
        socks = 8, shoeCut = 154, shoeColor = 49, shoeAccent = 62, neck = 8, wristL = 8, ringR5 = 8,
    }},
    {"Nachtkasse", {
        top = 62, topColor = 62, coat = 110, coatColor = 23, skirt = 2, skirtColor = 23,
        stockings = 3, stockingsColor = 23, armwear = 24, armColor = 23, armEnd = 3,
        shoeCut = 27, shoeColor = 23, shoeAccent = 62, neck = 7, ringL4 = 7,
    }},
    {"Werkstatt", {
        costume = 21, costumeColor = 27, headwear = 27, hatColor = 52, mask = 9, gloves = 2, glovesColor = 31,
        socks = 5, shoeCut = 150, shoeColor = 36, shoeAccent = 52, eyewear = 34, frameColor = 30,
    }},
    {"Maskenball", {
        dress = 38, dressColor = 98, mask = 16, armwear = 28, armEnd = 3, armColor = 30,
        shoeCut = 27, shoeColor = 23, shoeAccent = 19, neck = 7, ringR4 = 8,
    }},
    {"Annahme", {
        vest = 12, vestColor = 30, coat = 111, coatColor = 25, coatPrint = 82, headwear = 31, hatColor = 14,
        skirt = 23, skirtColor = 85, skirtPrint = 82, stockings = 27, stockingsColor = 17,
        shoeCut = 156, shoeColor = 17, shoeAccent = 14, eyewear = 38, frameColor = 62,
    }},
    {"Waschschicht", {
        costume = 24, costumeColor = 30, headwear = 31, hatColor = 60, mask = 17, eyewear = 39,
        frameColor = 14, armwear = 32, armSide = 1, armEnd = 3, armColor = 60,
        shoeCut = 156, shoeColor = 30, shoeAccent = 14,
    }},
    {"Wäschetour", {
        vest = 12, vestColor = 14, bottom = 64, bottomColor = 30, belt = 22, beltColor = 23, hat = 2,
        hatColor = 14, wristL = 7, shoeCut = 156, shoeColor = 30, shoeAccent = 17,
    }},
    {"Holzofen", {
        coat = 112, coatColor = 2, headwear = 30, hatColor = 2, shorts = 7, shortsColor = 30, shortsPrint = 81,
        shoeCut = 155, shoeColor = 3, shoeAccent = 47,
    }},
    {"Ofenexpress", {
        top = 63, topColor = 47, headwear = 30, hatColor = 2, eyewear = 40, frameColor = 6,
        shorts = 7, shortsColor = 23, shoeCut = 150, shoeColor = 2, shoeAccent = 47, wristL = 8,
    }},
    {"Gaststube", {
        dress = 56, dressColor = 56, stockings = 27, stockingsColor = 3, shoeCut = 155, shoeColor = 3,
        shoeAccent = 47, neck = 7, ringR4 = 7,
    }},
    {"Nähplatz", {
        vest = 11, vestColor = 32, coat = 113, coatColor = 40, coatPrint = 87, coatClosure = 2,
        mask = 18, eyewear = 38, frameColor = 9, shorts = 8, shortsColor = 30, belt = 28,
        beltColor = 42, buckleColor = 62, shoeCut = 157, shoeColor = 9, shoeAccent = 31,
    }},
    {"Tanzprobe", {
        top = 64, topColor = 27, topPrint = 74, skirt = 22, skirtColor = 47, skirtPrint = 7,
        stockings = 27, stockingsColor = 3, eyewear = 41, frameColor = 9, belt = 27, beltColor = 43,
        buckleColor = 62, shoeCut = 157, shoeColor = 9, shoeAccent = 31, neck = 8,
    }},
    {"Fundstücke", {
        headwear = 32, hatColor = 42, top = 64, topColor = 2, coat = 113, coatColor = 30, coatClosure = 2,
        bottom = 58, bottomColor = 23, belt = 28, beltColor = 42, buckleColor = 62, ringL4 = 7,
        shoeCut = 157, shoeColor = 23, shoeAccent = 2, neck = 7,
    }},
}

local base = {lower = true, lowerColor = true, lowerPrint = true, bra = true, braColor = true, braPrint = true,
              briefs = true, briefsColor = true, briefsPrint = true}

-- Start from the wearer's own measurements and undergarments, even when switching between full outfits.
function Roles.fit(source, index)
    local look = Look.neutral()
    for _, key in ipairs(Look.fields) do
        if base[key] or not Ownership.slot(key) then look[key] = source[key] end
    end
    look.outfit, look.trousers, look.socks, look.shoes = 8, 8, 4, 4
    for key, value in pairs(Roles[index][2]) do look[key] = value end
    return look
end

-- Keep the custom draft as the first choice until the wearer edits a piece.
function Roles.move(editor, delta)
    if editor.mode ~= "shop" or editor.picker then return end
    editor.history:record(editor)
    if not editor.role then editor.custom = editor.draft end
    local index = ((editor.role or 0) + delta) % (#Roles + 1)
    if index == 0 then
        editor.draft, editor.role, editor.custom = editor.custom, nil, nil
    else
        editor.draft, editor.role = Roles.fit(editor.custom, index), index
    end
    editor.preview.zoom = 0
end

return Roles
