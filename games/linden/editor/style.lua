local Clothing = require("games.linden.character.clothing")
local Dressing = require("games.linden.editor.dressing")
local Fabrics = require("games.linden.character.fabrics")
local Materials = require("games.linden.character.materials")
local Wardrobe = require("games.linden.character.wardrobe")

local function item(key, name, view)
    return {key, name, "stepper", Clothing.labels[key], view = view}
end

local function palette(key, label, view)
    return {key, label or "Farbe", "swatches", Fabrics.palette, Fabrics.colors, view = view}
end

local function custom(slot)
    return {slot .. "Color", "Farbe", "swatches", Fabrics.custom, Clothing.labels[slot .. "Color"]}
end

-- Only foundation pieces offer a cover shape.
local function sewn(slot, rows)
    rows[#rows + 1] = {slot .. "Cloth", "Stoff", "stepper", Materials.names}
    rows[#rows + 1] = {slot .. "Sheer", "Blickdichte", "slider", Materials.stages}
    if not Materials.foundation[slot] then return rows end
    local chest, hip = slot .. "ChestCover", slot .. "HipCover"
    local both = Materials.lined[chest] and Materials.lined[hip]
    if Materials.lined[chest] then
        rows[#rows + 1] = {chest, both and "Futter oben" or "Futter", "stepper", Materials.covers.ChestCover}
    end
    if Materials.lined[hip] then
        rows[#rows + 1] = {hip, both and "Futter unten" or "Futter", "stepper", Materials.covers.HipCover}
    end
    return rows
end

local function rings(side, title)
    local rows = {title = title, view = "rings" .. side, pieces = true}
    for i, name in ipairs({"Daumen", "Zeigefinger", "Mittelfinger", "Ringfinger", "Kleiner Finger"}) do
        rows[i] = item("ring" .. side .. i, name)
    end
    return rows
end

local sewable = {}
for _, slot in ipairs(Materials.slots) do sewable[slot] = true end

local function garment(key, title, view)
    local rows = {
        title = title, view = view,
        item(key, "Schnitt"),
        {key .. "Color", "Farbe", "swatches", Fabrics.palette, Fabrics.colors},
        item(key .. "Print", "Muster"),
    }
    if key == "swim" then
        rows[1] = {"suit", "Schnitt", "stepper", Dressing.suits, fields = {"swim"}}
    elseif key == "bra" then
        rows[1] = {"foundation", "Schnitt", "stepper", Dressing.bras, fields = {"bra"}}
        rows[4] = item("braLift", "Form & Halt")
        rows[5] = item("braGather", "Zusammenschieben")
    elseif key == "top" then
        rows[4] = item("topMotif", "Aufdruck")
        rows[5] = item("corsetFit", "Schnürung & Form")
    elseif key == "dress" then
        rows[4] = item("dressGraphic", "Aufdruck")
    elseif key == "bottom" then
        rows[1] = {"trouserCut", "Schnitt", "stepper", Dressing.bottoms, fields = {"bottom"}}
        rows[4] = item("boxerPattern", "Boxershorts")
    elseif key == "stockings" then
        rows[1] = {"stockingLength", "Länge", "stepper", Dressing.lengths, fields = {"stockings"}}
        table.insert(rows, 2, item("stockingsCuff", "Abschluss", "cuff"))
        rows[5] = item("stockingsWeave", "Gewebe")
    end
    if key == "coat" or key == "jacket" then rows[4] = {key .. "Cloth", "Stoff", "stepper", Materials.names} end
    if sewable[key] then return sewn(key, rows) end
    return rows
end

-- Saved positions and tests address these sections by number. Only append new ones.
return {
    sewn("shirt", {
        title = "Klassiker", view = "torso",
        {"shirt", "Schnitt", "stepper", Dressing.shirts, fields = {"outfit"}},
        {"dye", "Waschgang", "swatches", Wardrobe.dye,
            {"Original", "Petrol", "Rostrot", "Ocker", "Indigo", "Anthrazit", "Salbei", "Malve"}},
        item("shirtPrint", "Muster"),
        item("shirtMotif", "Aufdruck"),
        custom("shirt"),
    }),
    sewn("trousers", {
        title = "Jeans", view = "legs",
        item("trousers", "Schnitt"),
        {"pants", "Waschgang", "swatches", Wardrobe.pants,
            {"Original", "Marine", "Kakao", "Sand", "Oliv", "Schiefer", "Bordeaux", "Schwarz"}},
        custom("trousers"),
        item("trousersPrint", "Muster"),
    }),
    {
        title = "Klassiker", view = "head",
        item("hat", "Modell"),
    },
    {
        title = "Schuhe", view = "feet",
        {"shoePair", "Modell", "stepper", Dressing.pairs, fields = {"shoes", "shoeCut"}},
        {"shoeColor", "Hauptfarbe", "swatches", Fabrics.palette, Fabrics.colors},
        {"shoeAccent", "Akzentfarbe", "swatches", Fabrics.palette, Fabrics.colors},
        item("shoePattern", "Riemen & Absatz"),
    },
    {
        title = "Handschuhe", view = "hands",
        item("gloves", "Modell"),
        item("glovesPrint", "Muster"),
        custom("gloves"),
    },
    rings("L", "Linke Hand"),
    rings("R", "Rechte Hand"),
    garment("top", "Oberteile", "shirt"),
    garment("coat", "Jacken", "jacket"),
    garment("bottom", "Hosen", "legs"),
    garment("dress", "Kleider", "full"),
    garment("bra", "BHs", "foundation"),
    garment("briefs", "Slips", "briefs"),
    garment("stockings", "Strümpfe", "hosiery"),
    garment("swim", "Badeanzüge", "suit"),
    garment("costume", "Kostüme", "full"),
    garment("swimTop", "Badetops", "foundation"),
    garment("swimBottom", "Badehosen", "waist"),
    garment("jacket", "Sakkos", "jacket"),
    garment("shorts", "Shorts", "legs"),
    garment("vest", "Unterhemden", "vest"),
    garment("skirt", "Röcke", "legs"),
    {
        title = "Hüte & Caps", view = "head",
        item("headwear", "Modell"), palette("hatColor"),
    },
    {
        title = "Brillen", view = "portrait",
        item("eyewear", "Modell"), palette("frameColor", "Gestellfarbe"),
    },
    {
        title = "Gürtel", view = "belt",
        item("belt", "Modell"), palette("beltColor", "Band"), palette("buckleColor", "Schließe"),
    },
    {
        title = "Stulpen", view = "arms",
        item("armwear", "Modell"), item("armSide", "Seite"), item("armEnd", "Hand"),
        palette("armColor"), item("armPrint", "Muster"),
    },
    {
        title = "Tierköpfe", view = "mascot",
        item("mascotHead", "Modell"), custom("mascot"),
    },
    sewn("lower", {
        title = "Boxer", view = "waist",
        item("lower", "Schnitt"), custom("lower"), item("lowerPrint", "Muster"),
    }),
    {
        title = "Socken", view = "socks",
        item("socks", "Modell"), custom("socks"), item("socksPrint", "Muster"),
    },
    {title = "Hals", view = "neck", item("neck", "Modell")},
    {title = "Klassiker", view = "portrait", item("glasses", "Modell")},
    {title = "Masken", view = "mask", item("mask", "Modell")},
    {
        title = "Ohrringe", view = "earL", pieces = true,
        item("earL", "Links", "earL"), item("earR", "Rechts", "earR"),
    },
    {
        title = "Armschmuck", view = "wristL", pieces = true,
        item("wristL", "Links", "wristL"), item("wristR", "Rechts", "wristR"),
    },
    {
        title = "Harnesse & Mieder", view = "harness",
        item("harness", "Modell"), item("harnessFinish", "Material"),
        palette("harnessColor", "Riemen"), palette("harnessMetal", "Metall"),
    },
}
