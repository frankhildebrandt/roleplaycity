local Dressing = require("games.linden.editor.dressing")
local Look = require("games.linden.character.look")
local Slots = require("games.linden.editor.slots")

-- Capture the atlas on the body across outfit changes, including legacy outer cover fields.
return function(wardrobe)
    local look = Look.neutral()
    look.body, look.dress, look.dressCloth, look.dressColor = 2, 5, 16, 9
    look.bra, look.briefs, look.lower = 17, 1, 5
    look.dressChestCover, look.dressHipCover = 5, 4
    local function fitted(ink)
        local _, parts = wardrobe.fit(Look.decode(Look.encode(look)), ink)
        assert(parts.worn.dress and not parts.worn.dress.texture.mask)
        local skin
        for _, piece in ipairs(parts) do
            if piece.variant == -64 then
                skin = skin or piece.texture
                assert(piece.kind == 1 and piece.texture == skin and skin.ink == ink)
            end
        end
        return skin and skin.mask, parts.worn
    end

    assert(not Slots.entry("dressChestCover") and not Slots.entry("topChestCover"))
    assert(not Slots.entry("bottomHipCover") and not Dressing.available(look, "dressHipCover"))
    local mask = fitted("first")
    assert(mask.swimTop9.shape == "nipple" and mask.swimBottom19.shape == "crotch")
    assert(fitted("second") ~= mask)

    Dressing.set(look, "briefs", 5)
    look.briefsCloth, look.briefsHipCover = 17, 6
    local mixed, worn = fitted("first")
    assert(look.dress == 5 and worn.briefs and mixed.swimBottom19.shape == "strip")
    assert(mixed.swimTop9.shape == "nipple" and mixed.swimBottom19.dye == worn.briefs.color)

    Dressing.set(look, "foundation", 5)
    look.braCloth, look.braChestCover = 16, 6
    Dressing.set(look, "briefs", 1)
    local upper = fitted("first")
    assert(look.dress == 5 and upper.swimTop9.shape == "half" and upper.swimBottom19.shape == "crotch")
    Dressing.set(look, "briefs", 17)
    look.briefsCloth = 1
    assert(fitted("first").briefs17)
    look.body, look.bra = 1, 17
    local male = fitted("first")
    assert(not male.swimTop9 and male.briefs17)
    look.dressSheer = 2
    assert(not fitted("first"))
end
