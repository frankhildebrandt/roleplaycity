local Wardrobe = require("games.linden.character.wardrobe")
local Templates = require("games.linden.editor.templates")
local Catalog = {}

local function slider(key, name, left, right)
    return {key, name, "slider", {left, right}}
end

local function stepper(key, name, values)
    return {key, name, "stepper", values}
end

local colors = {"Schwarz", "Braun", "Kastanie", "Kupfer", "Blond", "Rosé", "Grau", "Rot", "Violett"}
local beardColors = {"Wie Haarfarbe", unpack(colors)}

Catalog.tabs = {"Basis", "Körper", "Gesicht", "Haare", "Stil"}
Catalog.sections = {"Form", "Augen", "Nase", "Mund", "Details"}

local face = {
    {
        slider("shape", "Kontur", "Rund", "Kantig"),
        slider("cheeks", "Wangen", "Schmal", "Voll"),
        slider("bones", "Wangenknochen", "Weich", "Markant"),
        slider("jaw", "Kieferwinkel", "Hoch", "Tief"),
        slider("chin", "Kinn", "Fein", "Markant"),
    },
    {
        {"eyes", "Augenfarbe", "swatches", {0x80563c, 0x7d9168, 0x6995b4, 0xa2adb1,
            0x559b92, 0xb28b56, 0x395687, 0xc3dae0},
            {"Braun", "Grün", "Blau", "Grau", "Blaugrün", "Haselnuss", "Tiefblau", "Eisblau"}},
        slider("eyeSize", "Augengröße", "Klein", "Groß"),
        slider("spacing", "Augenabstand", "Eng", "Weit"),
        slider("tilt", "Äußerer Augenwinkel", "Tief", "Hoch"),
        slider("fold", "Lidfalte", "Tief", "Hoch"),
    },
    {
        slider("nose", "Nasenbreite", "Schmal", "Breit"),
        slider("noseLength", "Nasenlänge", "Kurz", "Lang"),
        slider("depth", "Nasentiefe", "Flach", "Ausgeprägt"),
        slider("bridge", "Nasenrücken", "Hohl", "Gewölbt"),
        slider("tip", "Nasenspitze", "Tief", "Hoch"),
    },
    {
        slider("lips", "Lippenfülle", "Schmal", "Voll"),
        slider("width", "Mundbreite", "Schmal", "Breit"),
        slider("mouthY", "Mundposition", "Tief", "Hoch"),
        slider("corners", "Mundwinkel", "Tief", "Hoch"),
        slider("chinHeight", "Kinnlänge", "Kurz", "Lang"),
    },
    {
        stepper("brows", "Augenbrauen", {"Gerade", "Geschwungen", "Fein", "Dicht", "Buschig"}),
        slider("browHeight", "Brauenhöhe", "Tief", "Hoch"),
        slider("browTilt", "Brauenwinkel", "Fallend", "Steigend"),
        slider("ears", "Ohrengröße", "Klein", "Groß"),
        stepper("freckles", "Sommersprossen", {"Keine", "Dezent", "Leicht", "Deutlich", "Viele"}),
    },
}

local tabs = {
    {
        stepper("template", "Vorlage", Templates.names),
        {"body", "Körper", "segments", {"Typ A", "Typ B"}},
        {"profile", "Gesichtsprofil", "segments", {"01", "02", "03"}},
        {"age", "Alter", "segments", {"Jung", "Mittel", "Reif"}},
        {"skin", "Hautton", "swatches", {0xf6d0b1, 0xe7b394, 0xd79c77, 0xb77652, 0x86563d, 0x603e30}},
    },
    {
        slider("height", "Größe", "Klein", "Groß"),
        slider("build", "Statur", "Schmal", "Kräftig"),
        slider("fitness", "Muskulatur", "Weich", "Athletisch"),
    },
    face[1],
    {
        stepper("hair", "Frisur", {"Seitenscheitel", "Kurz", "Zurückgekämmt", "Locken", "Bob",
            "Pferdeschwanz", "Geflochten", "Lang", "Rasiert", "Seitlicher Pony", "Asymmetrischer Bob"}),
        {"color", "Haarfarbe", "swatches", Wardrobe.hair, colors},
        stepper("beard", "Bart", {"Rasiert", "Dreitagebart", "Schnurrbart", "Kurzbart", "Kinnbart",
            "Koteletten", "Vollbart"}),
        stepper("beardColor", "Bartfarbe", beardColors),
    },
    {
        stepper("outfit", "Kleidung", {"Hemd & Jeans", "Steppjacke", "Anzug", "T-Shirt",
            "Sweatshirt", "Streifenhemd", "Latzhose"}),
        {"dye", "Oberteil", "swatches", Wardrobe.dye,
            {"Original", "Petrol", "Rostrot", "Ocker", "Indigo", "Anthrazit", "Salbei", "Malve"}},
        {"pants", "Hose", "swatches", Wardrobe.pants,
            {"Original", "Marine", "Kakao", "Sand", "Oliv", "Schiefer", "Bordeaux", "Schwarz"}},
        stepper("glasses", "Brille", {"Keine", "Schwarz", "Lesebrille", "Rund"}),
    },
}

function Catalog.rows(page, section)
    if page == 3 then return face[section or 1] end
    return tabs[page]
end

function Catalog.each(page, visit)
    for section = 1, page == 3 and #face or 1 do
        for _, entry in ipairs(Catalog.rows(page, section)) do visit(entry[1]) end
    end
end

return Catalog
