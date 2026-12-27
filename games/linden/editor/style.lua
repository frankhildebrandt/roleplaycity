local Clothing = require("games.linden.character.clothing")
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
        title = "Hose", view = "legs",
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
        title = "Füße", view = "feet",
        item("shoes", "Schuhe"),
        item("socks", "Socken", "socks"),
    },
    {
        title = "Hände", view = "hands",
        item("gloves", "Handschuhe"),
        item("wristL", "Handgelenk links", "wristL"),
        item("wristR", "Handgelenk rechts", "wristR"),
    },
    rings("L", "Ringe links"),
    rings("R", "Ringe rechts"),
}
