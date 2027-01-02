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
        local skin, underwear
        assert(parts[parts.skirt] == parts.worn.dress)
        for i, piece in ipairs(parts) do
            if parts.worn.dress.transparent then
                assert(piece.mesh.name ~= "dressTrim5", "Duplicate skin above the lining")
            end
            if piece.transparent and (piece == parts.worn.bra or piece == parts.worn.briefs) then
                assert(skin and i < parts.skirt)
                underwear = true
            end
            if piece.variant and piece.variant < 0 then
                assert(not underwear and i < parts.skirt)
                skin = skin or piece.texture
                assert(piece.kind == 1 and piece.texture == skin and skin.ink == ink)
            end
        end
        assert(parts.worn.dress.transparent == (skin ~= nil))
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
    assert(look.dress == 5 and worn.briefs.transparent and mixed.swimBottom19.shape == "strip")
    assert(mixed.swimTop9.shape == "nipple" and mixed.swimBottom19.dye == worn.briefs.color)

    Dressing.set(look, "foundation", 5)
    look.braCloth, look.braChestCover = 16, 6
    Dressing.set(look, "briefs", 1)
    local upper = fitted("first")
    assert(look.dress == 5 and upper.swimTop9.shape == "half" and upper.swimBottom19.shape == "crotch")
    Dressing.set(look, "briefs", 17)
    look.briefsCloth = 1
    local painted, closed = fitted("first")
    assert(not painted.briefs17 and closed.briefs.mesh.name == "briefs17" and not closed.briefs.transparent)
    look.body, look.bra = 1, 17
    local male = fitted("first")
    assert(not male.swimTop9 and not male.briefs17)
    look.dressSheer = 2
    assert(not fitted("first"))

    -- The restored skin follows the neckline of its bra, or it bulges through the middle of the cloth.
    local open = Look.neutral()
    open.body, open.bra, open.braCloth, open.bust = 2, 107, 18, 9
    open.outfit, open.trousers, open.top = 8, 8, 1
    local _, layers = wardrobe.fit(open)
    local restored
    for _, piece in ipairs(layers) do
        if piece.variant == -128 and piece.mesh.name == "torsoBare" then restored = piece end
    end
    assert(restored)

    -- Below an open skirt the whole waist replaces the one rolled in for a closed waistband.
    open.skirt, open.skirtCloth, open.skirtSheer, open.briefs, open.braCloth = 34, 13, 7, 28, 1
    local _, skirted = wardrobe.fit(open)
    local waists = 0
    for _, piece in ipairs(skirted) do
        if piece.mesh.name:match("^waist") then
            waists = waists + 1
            assert(piece == skirted.waist and piece.mesh.name == "waist5" and piece.variant == -128)
        end
    end
    assert(waists == 1 and skirted.worn.briefs.mesh.name == "briefs28" and not skirted.worn.briefs.transparent)

    -- A closed skirt still shows the waistband of briefs that reach above it, in front of the bare waist.
    open.skirtSheer, open.skirtCloth = 2, 1
    for _, top in ipairs({1, 4}) do
        open.top = top
        local _, closed = wardrobe.fit(open)
        local belly = top == 1 and closed.waist or closed.trim
        assert(not closed.worn.skirt.transparent and closed.worn.briefs.mesh.name == "briefs28")
        assert(belly.accent == (top == 1 and 0x830000 or 0xfe0000) and belly.variant >= 0)
    end
    open.top = 20
    local _, tucked = wardrobe.fit(open)
    assert(not tucked.worn.briefs)

    -- The bare waist of every short top steps behind briefs, with and without a skirt and through closed or open cloth.
    for body, seam in ipairs({0x8f0000, 0xfe0000}) do
        for _, top in ipairs({2, 7, 8, 224, 225, 227, 228}) do
            for cloth = 1, 15, 14 do
                for _, skirt in ipairs({1, 34}) do
                    open.body, open.top, open.topCloth, open.skirt = body, top, cloth, skirt
                    local _, short = wardrobe.fit(open)
                    assert(short.worn.briefs and short.trim.accent == seam, top)
                    assert(short.trim.key == nil and (skirt > 1 or short.hips.rolled == (top == 2 or nil)), top)
                end
            end
        end
    end

    -- Hidden briefs are gathered below a corset and lie in the bed that carries its leather.
    open.body, open.top, open.topCloth, open.skirt, open.harness = 2, 8, 1, 34, 12
    local _, laced = wardrobe.fit(open)
    local briefs, leather
    for i, piece in ipairs(laced) do
        if piece == laced.worn.briefs then briefs = i end
        if piece.mesh.name == "harness12" then leather = i end
    end
    assert(briefs < leather and laced[briefs].key:find("harness12", 1, true))
    assert(laced[leather].key:find(laced[briefs].key, 1, true))

    local function neckline(key) return key:match("^[^:]*:[^:]*:[^:]*:[^:]*:([^:]*)") end
    assert(restored and neckline(restored.key) == "1" and neckline(layers.worn.bra.key) == "1")

    -- Fastening overwrites the inner cloth accent. Only the skin should need a depth offset.
    local layered = Look.neutral()
    layered.body, layered.bra, layered.top, layered.bust = 2, 181, 255, 8
    layered.outfit, layered.trousers, layered.briefs = 8, 8, 28
    for _, coat in ipairs({1, 80, 32}) do
        layered.coat = coat
        local _, outfit = wardrobe.fit(layered)
        assert(outfit.worn.bra.mesh.name == "bra181" and not outfit.worn.bra.accent)
        assert(outfit.trim.accent == 0xfe0000 or outfit.trim.accent == 0xff0000)
        if coat > 1 then assert(outfit.worn.coat.key:find(outfit.worn.bra.key, 1, true)) end
    end

    -- Switching cuts or stiffness changes only the outer mesh.
    layered.coat, layered.bra, layered.trousers = 1, 10, 2
    local foundation
    for _, cut in ipairs({227, 8, 2, 108, 255, 20, 1}) do
        layered.top, layered.topCloth = cut, 3
        local _, knit = wardrobe.fit(layered)
        foundation = foundation or knit.worn.bra.mesh
        assert(knit.worn.bra.mesh == foundation, cut)
        if cut > 1 then
            layered.topCloth = 6
            local _, denim = wardrobe.fit(layered)
            assert(denim.worn.bra.mesh == foundation)
            assert(knit.worn.top.mesh.foundation == foundation and denim.worn.top.mesh.foundation == foundation)
            assert(knit.worn.top.mesh.conformity == 1 and denim.worn.top.mesh.conformity == 0)
        end
    end

    -- A cropped shirt with a visible waistband must retain both depth offsets.
    layered.trousers, layered.bottom, layered.top = 8, 8, 7
    local _, crop = wardrobe.fit(layered)
    assert(crop.trim.accent == 0xfe0000 and crop.worn.bra and crop.worn.briefs)
    layered.bra = 17
    local _, waistOnly = wardrobe.fit(layered)
    assert(waistOnly.trim.accent == 0x830000)

    -- Changing draw order must not transfer the fastener or the glove pose to another mesh.
    look.dressSheer, look.coat, look.armwear, look.armEnd = 1, 6, 34, 3
    local _, parts = wardrobe.fit(look)
    assert(parts[parts.coat] == parts.worn.coat and parts[parts.skirt] == parts.worn.dress)
    assert(parts.underCoat[1] == parts.skirt)
    assert(parts[parts.mittens.left].mesh.name == "boxGloveL")
    assert(parts[parts.mittens.right].mesh.name == "boxGloveR")
end
