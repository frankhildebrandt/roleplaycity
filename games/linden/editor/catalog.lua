local Beards = require("games.linden.character.beard_catalog")
local BodyHair = require("games.linden.character.body_hair")
local Cosmetics = require("games.linden.character.cosmetics")
local Dyes = require("games.linden.character.dyes")
local Hair = require("games.linden.character.hair_catalog")
local Templates = require("games.linden.editor.templates")
local Catalog = {}

local function slider(key, name, left, right)
    return {key, name, "slider", {left, right}}
end

local function stepper(key, name, values)
    return {key, name, "stepper", values}
end

local function pigment(key, name, groups)
    return {key, name, "swatches", Cosmetics.pigments[key], Cosmetics.labels[key], groups = groups}
end

-- Longer palettes open as tiles, sorted into groups.
local function makeup(classic)
    return {{name = classic, ids = {1, 2, 3, 4, 5, 6, 7, 8}},
            {name = "Auffällig", ids = {9, 10, 11, 12, 13, 14, 15, 16}}}
end

local function dye(key, name, view)
    return {key, name, "swatches", Dyes.colors, Dyes.labels[key], groups = Dyes.families, view = view}
end

local colors = {"Schwarz", "Braun", "Kastanie", "Kupfer", "Blond", "Rosé", "Grau", "Rot", "Violett"}
local beardColors = {"Wie Haarfarbe", unpack(colors)}

Catalog.tabs = {"Basis", "Körper", "Gesicht", "Haare", "Stil"}

local face = {
    {
        title = "Form",
        slider("shape", "Kontur", "Rund", "Kantig"),
        slider("cheeks", "Wangen", "Schmal", "Voll"),
        slider("bones", "Wangenknochen", "Weich", "Markant"),
        slider("jaw", "Kieferwinkel", "Hoch", "Tief"),
        slider("chin", "Kinn", "Fein", "Markant"),
    },
    {
        title = "Augen",
        {"eyes", "Augenfarbe", "swatches", {0x80563c, 0x7d9168, 0x6995b4, 0xa2adb1,
            0x559b92, 0xb28b56, 0x395687, 0xc3dae0},
            {"Braun", "Grün", "Blau", "Grau", "Blaugrün", "Haselnuss", "Tiefblau", "Eisblau"}},
        slider("eyeSize", "Augengröße", "Klein", "Groß"),
        slider("spacing", "Augenabstand", "Eng", "Weit"),
        slider("tilt", "Äußerer Augenwinkel", "Tief", "Hoch"),
        slider("fold", "Lidfalte", "Tief", "Hoch"),
    },
    {
        title = "Nase",
        slider("nose", "Nasenbreite", "Schmal", "Breit"),
        slider("noseLength", "Nasenlänge", "Kurz", "Lang"),
        slider("depth", "Nasentiefe", "Flach", "Ausgeprägt"),
        slider("bridge", "Nasenrücken", "Hohl", "Gewölbt"),
        slider("tip", "Nasenspitze", "Tief", "Hoch"),
    },
    {
        title = "Mund",
        slider("lips", "Lippenfülle", "Schmal", "Voll"),
        slider("width", "Mundbreite", "Schmal", "Breit"),
        slider("mouthY", "Mundposition", "Tief", "Hoch"),
        slider("corners", "Mundwinkel", "Tief", "Hoch"),
        slider("chinHeight", "Kinnlänge", "Kurz", "Lang"),
    },
    {
        title = "Details",
        stepper("brows", "Augenbrauen", {"Gerade", "Geschwungen", "Fein", "Dicht", "Buschig"}),
        slider("browHeight", "Brauenhöhe", "Tief", "Hoch"),
        slider("browTilt", "Brauenwinkel", "Fallend", "Steigend"),
        slider("ears", "Ohrengröße", "Klein", "Groß"),
        stepper("freckles", "Sommersprossen", {"Keine", "Dezent", "Leicht", "Deutlich", "Viele"}),
    },
    {
        title = "Make-up", reset = 1,
        pigment("lipstick", "Lippenstift", makeup("Klassisch")),
        pigment("eyeshadow", "Lidschatten", makeup("Dezent")),
        stepper("eyeStyle", "Augen-Make-up", Cosmetics.labels.eyeStyle),
        pigment("blush", "Rouge"),
        stepper("eyeliner", "Lidstrich", Cosmetics.labels.eyeliner),
        stepper("lashes", "Wimpern", Cosmetics.labels.lashes),
    },
}

-- Two parts of the body share a section. The figure turns towards the part of the selected row.
local function bodyHair(title, ...)
    local rows = {title = title, reset = 1}
    for _, key in ipairs({...}) do
        local area, view = BodyHair.area(key), key .. "Hair"
        rows[#rows + 1] = {area.form, area.title, "stepper", BodyHair.labels[area.form], view = view}
        rows[#rows + 1] = {area.length, "Länge", "stepper", BodyHair.lengths, view = view}
        rows[#rows + 1] = {area.color, "Farbe", "swatches", {false, unpack(BodyHair.palette)}, BodyHair.colors, view = view}
    end
    return rows
end

local intimate = bodyHair("Intim", "intimate")
intimate[#intimate + 1] = {"bodyHairCurl", "Kräuselung am ganzen Körper", "stepper", BodyHair.curls, view = "bodyHair"}
intimate[#intimate + 1] = {"bodyHairFall", "Abstehen am ganzen Körper", "stepper", BodyHair.falls, view = "bodyHair"}

local tabs = {
    {{
        stepper("template", "Vorlage", Templates.names),
        {"body", "Körper", "segments", {"Typ A", "Typ B"}},
        {"profile", "Gesichtsprofil", "segments", {"01", "02", "03"}},
        {"age", "Erscheinungsalter", "segments", {"Jung", "Mittel", "Reif"}},
        {"skin", "Hautton", "swatches", {0xf6d0b1, 0xe7b394, 0xd79c77, 0xb77652, 0x86563d, 0x603e30}},
    }},
    {{
        title = "Proportionen",
        slider("height", "Größe", "Klein", "Groß"),
        slider("build", "Statur", "Schmal", "Kräftig"),
        slider("fitness", "Muskulatur", "Weich", "Athletisch"),
        slider("chest", "Brustkorbumfang", "Schmal", "Breit"),
        slider("bust", "Brustvolumen", "Weniger", "Mehr"),
        slider("neckline", "Dekolleté", "Natürlich", "Angehoben"),
    }, {
        title = "Brustdetails",
        slider("bustL", "Volumen links", "Weniger", "Mehr"),
        slider("bustR", "Volumen rechts", "Weniger", "Mehr"),
        slider("liftL", "Höhe links", "Tiefer", "Höher"),
        slider("liftR", "Höhe rechts", "Tiefer", "Höher"),
        slider("bustGap", "Brustabstand", "Eng", "Weit"),
        slider("cleavage", "Falte im Ausschnitt", "Dezent", "Ausgeprägt"),
    }, {
        title = "Silhouette",
        slider("fullness", "Körperfülle", "Schlank", "Sehr füllig"),
        slider("belly", "Bauch", "Flach", "Rund"),
        slider("hipWidth", "Hüftbreite", "Schmal", "Breit"),
        slider("glutes", "Gesäß", "Flach", "Rund"),
        slider("thighSize", "Oberschenkel", "Schmal", "Kräftig"),
        slider("thighGap", "Oberschenkelabstand", "Eng", "Weit"),
        slider("calfSize", "Waden", "Schmal", "Kräftig"),
        slider("armSize", "Oberarme", "Schmal", "Kräftig"),
    }},
    face,
    {{
        title = "Haare", view = "hair",
        {"hair", "Frisur", "stepper", Hair.labels, catalogue = Hair},
        {"color", "Naturfarbe", "swatches", Dyes.natural, colors},
        dye("hairDye", "Färbung"),
        dye("tipDye", "Verlauf"),
    }, {
        title = "Bart & Brauen", rolled = "Bart", view = "beard",
        {"beardStyle", "Bart", "stepper", Beards.labels, catalogue = Beards, fields = {"beard", "beardCut"}},
        {"beardColor", "Bartfarbe", "stepper", beardColors},
        dye("beardDye", "Bart färben"),
        dye("browDye", "Brauen färben", "portrait"),
    }, bodyHair("Rumpf", "chest", "back"), bodyHair("Arme", "arms", "forearms"), bodyHair("Beine", "legs", "buttocks"), intimate},
    require("games.linden.editor.style"),
}

function Catalog.sectionCount(page)
    return #tabs[page]
end

function Catalog.rows(page, section)
    return tabs[page][section or 1]
end

-- Name what the dice change. Each section about hair has its own roll.
function Catalog.rolled(page, section)
    local rows = tabs[page][section]
    return page == 4 and (rows.rolled or rows.title) or Catalog.tabs[page]
end

-- Visit the saved fields of a page, or only those of one section.
function Catalog.each(page, visit, section)
    if page == 5 then visit("coatClosure") end
    for _, rows in ipairs(section and {tabs[page][section]} or tabs[page]) do
        for _, entry in ipairs(rows) do
            if entry.fields then
                for _, key in ipairs(entry.fields) do visit(key) end
            else
                visit(entry[1])
            end
        end
    end
end

return Catalog
