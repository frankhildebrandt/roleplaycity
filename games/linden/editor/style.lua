local Clothing = require("games.linden.character.clothing")
local Dressing = require("games.linden.editor.dressing")
local Fabrics = require("games.linden.character.fabrics")
local Wardrobe = require("games.linden.character.wardrobe")

local function item(key, name, view)
    return {key, name, "stepper", Clothing.labels[key], view = view}
end

local function palette(key, label, view)
    return {key, label or "Farbe", "swatches", Fabrics.palette, Fabrics.colors, view = view}
end

local function custom(slot)
    return {slot .. "Color", "Farbpalette", "swatches", Fabrics.custom, Clothing.labels[slot .. "Color"]}
end

local function rings(side, title)
    local rows = {title = title, view = "rings" .. side}
    for i, name in ipairs({"Daumen", "Zeigefinger", "Mittelfinger", "Ringfinger", "Kleiner Finger"}) do
        rows[i] = item("ring" .. side .. i, name)
    end
    return rows
end

local function garment(key, title, view, label)
    local rows = {
        title = title, view = view,
        item(key, label or title),
        {key .. "Color", "Stofffarbe", "swatches", Fabrics.palette, Fabrics.colors},
        item(key .. "Print", "Muster"),
    }
    if key == "swim" then
        rows[1] = {"suit", "Badeanzug", "stepper", Dressing.suits, fields = {"swim"}}
    elseif key == "bra" then
        rows[1] = {"foundation", "BH oder Bustier", "stepper", Dressing.bras, fields = {"bra"}}
    elseif key == "top" then
        rows[4] = item("topMotif", "Aufdruck")
    elseif key == "bottom" then
        rows[1] = {"trouserCut", "Hosenschnitt", "stepper", Dressing.bottoms, fields = {"bottom"}}
    elseif key == "stockings" then
        rows[1] = {"stockingLength", "Länge", "stepper", Dressing.lengths, fields = {"stockings"}}
        table.insert(rows, 2, item("stockingsCuff", "Abschluss", "cuff"))
        rows[5] = item("stockingsWeave", "Gewebe")
    end
    return rows
end

return {
    {
        title = "Shirts", view = "torso",
        {"shirt", "Klassisches Shirt", "stepper", Dressing.shirts, fields = {"outfit"}},
        {"dye", "Shirtfarbe", "swatches", Wardrobe.dye,
            {"Original", "Petrol", "Rostrot", "Ocker", "Indigo", "Anthrazit", "Salbei", "Malve"}},
        item("shirtPrint", "Muster"),
        item("shirtMotif", "Aufdruck"),
        custom("shirt"),
    },
    {
        title = "Jeans", view = "legs",
        item("trousers", "Hose"),
        {"pants", "Hosenfarbe", "swatches", Wardrobe.pants,
            {"Original", "Marine", "Kakao", "Sand", "Oliv", "Schiefer", "Bordeaux", "Schwarz"}},
        custom("trousers"),
        item("trousersPrint", "Hosenmuster"),
    },
    {
        title = "Kopf", view = "head",
        item("hat", "Kopfbedeckung"),
        item("glasses", "Brille", "portrait"),
        item("mask", "Maske", "portrait"),
        item("earL", "Ohrring links", "earL"),
        item("earR", "Ohrring rechts", "earR"),
    },
    {
        title = "Schuhe", view = "feet",
        {"shoePair", "Schuhmodell", "stepper", Dressing.pairs, fields = {"shoes", "shoeCut"}},
        {"shoeColor", "Hauptfarbe", "swatches", Fabrics.palette, Fabrics.colors},
        {"shoeAccent", "Akzentfarbe", "swatches", Fabrics.palette, Fabrics.colors},
    },
    {
        title = "Hände", view = "hands",
        item("gloves", "Handschuhe"),
        item("wristL", "Handgelenk links", "wristL"),
        item("wristR", "Handgelenk rechts", "wristR"),
        item("glovesPrint", "Handschuhmuster"),
        custom("gloves"),
    },
    rings("L", "Ringe L"),
    rings("R", "Ringe R"),
    garment("top", "Tops", "shirt", "Oberteil"),
    garment("coat", "Jacken", "jacket", "Jacke oder Mantel"),
    garment("bottom", "Hosen", "legs", "Hosenschnitt"),
    garment("dress", "Kleider", "full", "Kleiderschnitt"),
    garment("bra", "BHs", "foundation", "BH oder Bustier"),
    garment("briefs", "Slips", "briefs", "Slip oder Shorts"),
    garment("stockings", "Strümpfe", "hosiery", "Strümpfe"),
    garment("swim", "Einteiler", "suit"),
    garment("costume", "Kostüme", "full", "Kostüm"),
    garment("swimTop", "Badetops", "foundation", "Bikini oder Top"),
    garment("swimBottom", "Badehosen", "waist", "Badehose"),
    garment("jacket", "Sakkos", "jacket", "Klassische Jacke"),
    garment("shorts", "Shorts", "legs", "Überziehshorts"),
    garment("vest", "Unterhemden", "vest", "Unterhemd"),
    garment("skirt", "Röcke", "legs", "Rock"),
    {
        title = "Hüte & Caps", view = "head",
        item("headwear", "Kopfbedeckung"), palette("hatColor"),
    },
    {
        title = "Brillen", view = "portrait",
        item("eyewear", "Fassung"), palette("frameColor", "Gestellfarbe"),
    },
    {
        title = "Gürtel", view = "belt",
        item("belt", "Gürtel"), palette("beltColor", "Band"), palette("buckleColor", "Schließe"),
    },
    {
        title = "Stulpen", view = "arms",
        item("armwear", "Armstulpen"), item("armSide", "Seite"), item("armEnd", "Hand"),
        palette("armColor", "Stofffarbe"), item("armPrint", "Muster"),
    },
    {
        title = "Tierköpfe", view = "mascot",
        item("mascotHead", "Tierkopf"), custom("mascot"),
    },
    {
        title = "Boxer", view = "waist",
        item("lower", "Unterwäsche"), custom("lower"), item("lowerPrint", "Wäschemuster"),
    },
    {
        title = "Socken", view = "socks",
        item("socks", "Socken"), custom("socks"), item("socksPrint", "Sockenmuster"),
    },
    {title = "Hals", view = "neck", item("neck", "Halsschmuck")},
}
