local Clothing = require("games.linden.character.clothing")
local Dressing = require("games.linden.editor.dressing")
local Fabrics = require("games.linden.character.fabrics")
local Wardrobe = require("games.linden.character.wardrobe")

local function item(key, name, view)
    return {key, name, "stepper", Clothing.labels[key], view = view}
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
    if key == "stockings" then
        rows[1] = {"stockingLength", "Länge", "stepper", Dressing.lengths, fields = {"stockings"}}
        table.insert(rows, 2, item("stockingsCuff", "Abschluss"))
        rows[5] = item("stockingsWeave", "Gewebe")
    end
    return rows
end

return {
    {
        title = "Oberteil", view = "torso",
        item("outfit", "Oberteil"),
        {"dye", "Farbe des Oberteils", "swatches", Wardrobe.dye,
            {"Original", "Petrol", "Rostrot", "Ocker", "Indigo", "Anthrazit", "Salbei", "Malve"}},
        item("jacket", "Jacke", "jacket"),
        item("neck", "Hals", "neck"),
    },
    {
        title = "Jeans", view = "legs",
        item("trousers", "Hose"),
        {"pants", "Hosenfarbe", "swatches", Wardrobe.pants,
            {"Original", "Marine", "Kakao", "Sand", "Oliv", "Schiefer", "Bordeaux", "Schwarz"}},
        item("lower", "Unterwäsche", "waist"),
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
        item("socks", "Socken", "socks"),
        {"shoeColor", "Hauptfarbe", "swatches", Fabrics.palette, Fabrics.colors},
        {"shoeAccent", "Akzentfarbe", "swatches", Fabrics.palette, Fabrics.colors},
    },
    {
        title = "Hände", view = "hands",
        item("gloves", "Handschuhe"),
        item("wristL", "Handgelenk links", "wristL"),
        item("wristR", "Handgelenk rechts", "wristR"),
    },
    rings("L", "Ringe L"),
    rings("R", "Ringe R"),
    garment("top", "Tops", "jacket", "Shirt oder Bluse"),
    garment("coat", "Jacken", "full", "Jacke oder Mantel"),
    garment("bottom", "Hosen", "legs", "Hosenschnitt"),
    garment("dress", "Kleider", "full", "Kleiderschnitt"),
    garment("bra", "BHs", "jacket", "BH oder Bustier"),
    garment("briefs", "Slips", "waist", "Slip oder Shorts"),
    garment("stockings", "Strümpfe", "hosiery", "Strümpfe"),
    garment("swim", "Baden", "full", "Bademode"),
    garment("costume", "Kostüme", "full", "Kostüm"),
}
