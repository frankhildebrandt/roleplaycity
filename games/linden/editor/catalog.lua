local Beards = require("games.linden.character.beard_catalog")
local BodyHair = require("games.linden.character.body_hair")
local Cosmetics = require("games.linden.character.cosmetics")
local Hair = require("games.linden.character.hair_catalog")
local Wardrobe = require("games.linden.character.wardrobe")
local Templates = require("games.linden.editor.templates")
local Catalog = {}

local function slider(key, name, left, right)
    return {key, name, "slider", {left, right}}
end

local function stepper(key, name, values)
    return {key, name, "stepper", values}
end

-- Match the pigment order in cosmetics.glsl. The first swatch leaves the skin unpainted.
local function pigment(key, name, ...)
    return {key, name, "swatches", {false, ...}, Cosmetics.labels[key]}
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
        stepper("glam", "Wirkung", Cosmetics.labels.glam),
        pigment("lipstick", "Lippenstift", 0xd96375, 0xed5238, 0xc71321, 0xa31f52, 0x6e111c, 0xa14a40, 0x6b214d),
        pigment("eyeshadow", "Lidschatten", 0xedbf82, 0xa15729, 0x99597d, 0x5e2957, 0x5e7d5c, 0x263b61, 0x332e36),
        pigment("blush", "Rouge", 0xff703b, 0xf04561, 0xbd472b),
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
        title = "Kopf", view = "hair",
        {"hair", "Frisur", "stepper", Hair.labels, catalogue = Hair},
        {"color", "Haarfarbe", "swatches", Wardrobe.hair, colors},
        {"hairTint", "Tönung", "swatches", Hair.dyes, Hair.tints},
        {"beardStyle", "Bart", "stepper", Beards.labels, catalogue = Beards, view = "beard", fields = {"beard", "beardCut"}},
        {"beardColor", "Bartfarbe", "stepper", beardColors, view = "beard"},
    }, bodyHair("Rumpf", "chest", "back"), bodyHair("Arme", "arms", "forearms"), bodyHair("Beine", "legs", "buttocks"), intimate},
    require("games.linden.editor.style"),
}

function Catalog.sectionCount(page)
    return #tabs[page]
end

function Catalog.rows(page, section)
    return tabs[page][section or 1]
end

function Catalog.each(page, visit)
    if page == 5 then visit("coatClosure") end
    for _, rows in ipairs(tabs[page]) do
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
