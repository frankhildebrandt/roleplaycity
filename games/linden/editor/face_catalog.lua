local Cosmetics = require("games.linden.character.cosmetics")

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

-- Pages of one area share a button in the upper row. The turn shows the figure from a helpful side, in radians.
return {
    {
        area = "Kopf", title = "Umriss",
        slider("shape", "Kontur", "Rund", "Kantig"),
        slider("headOval", "Ovales Gesicht", "Neutral", "Oval"),
        slider("headOblong", "Längliches Gesicht", "Neutral", "Länglich"),
        slider("headDiamond", "Rautenform", "Neutral", "Raute"),
        slider("headPear", "Birnenform", "Neutral", "Unten breit"),
        slider("headHeart", "Herzform", "Neutral", "Oben breit"),
    },
    {
        area = "Kopf", title = "Schädel", turn = 0.8,
        slider("headWidth", "Kopfbreite", "Schmal", "Breit"),
        slider("headHeight", "Kopfhöhe", "Niedrig", "Hoch"),
        slider("headDepth", "Kopftiefe", "Kurz", "Lang"),
        slider("headBack", "Hinterkopf", "Flach", "Ausgeprägt"),
        slider("headAngle", "Gesichtsneigung", "Zurück", "Vor"),
        slider("headFat", "Gesichtsfülle", "Schmal", "Voll"),
    },
    {
        area = "Kopf", title = "Stirn", turn = 0.8,
        slider("foreheadHeight", "Stirnhöhe", "Niedrig", "Hoch"),
        slider("foreheadSlope", "Stirnwölbung", "Flach", "Gewölbt"),
        slider("foreheadDepth", "Stirnlage", "Zurück", "Vor"),
        slider("temples", "Schläfen", "Schmal", "Voll"),
    },
    {
        area = "Kopf", title = "Wangen",
        slider("cheeks", "Wangen", "Schmal", "Voll"),
        slider("cheekInner", "Innere Wangen", "Hohl", "Voll"),
        slider("cheekHeight", "Wangenhöhe", "Tief", "Hoch"),
        slider("bones", "Wangenknochen", "Weich", "Markant"),
        slider("jaw", "Kieferwinkel", "Hoch", "Tief"),
        slider("jawDrop", "Kieferlinie", "Straff", "Tief"),
    },
    {
        area = "Kopf", title = "Kinn",
        slider("chin", "Kinn", "Fein", "Markant"),
        slider("chinHeight", "Kinnlänge", "Kurz", "Lang"),
        slider("chinForward", "Kinnlage", "Zurück", "Vor"),
        slider("chinPoint", "Spitzes Kinn", "Neutral", "Spitz"),
        slider("chinCleft", "Kinngrübchen", "Fein", "Breit"),
        slider("doubleChin", "Doppelkinn", "Straff", "Voll"),
    },
    {
        area = "Augen", title = "Lage",
        {"eyes", "Augenfarbe", "swatches", {0x80563c, 0x7d9168, 0x6995b4, 0xa2adb1,
            0x559b92, 0xb28b56, 0x395687, 0xc3dae0},
            {"Braun", "Grün", "Blau", "Grau", "Blaugrün", "Haselnuss", "Tiefblau", "Eisblau"}},
        slider("eyeSize", "Augengröße", "Klein", "Groß"),
        slider("spacing", "Augenabstand", "Eng", "Weit"),
        slider("eyeHeight", "Augenhöhe", "Tief", "Hoch"),
        slider("tilt", "Äußerer Augenwinkel", "Tief", "Hoch"),
        slider("eyeInner", "Innerer Augenwinkel", "Tief", "Hoch"),
    },
    {
        area = "Augen", title = "Öffnung",
        slider("lidInner", "Öffnung innen", "Schmal", "Offen"),
        slider("lidMiddle", "Öffnung Mitte", "Schmal", "Offen"),
        slider("lidOuter", "Öffnung außen", "Schmal", "Offen"),
        slider("eyePushInner", "Augenbreite innen", "Schmal", "Breit"),
        slider("eyePushOuter", "Augenbreite außen", "Schmal", "Breit"),
    },
    {
        area = "Augen", title = "Lider",
        slider("fold", "Lidfalte", "Tief", "Hoch"),
        slider("foldAngle", "Faltenwinkel", "Fallend", "Steigend"),
        slider("foldVolume", "Faltenfülle", "Hohl", "Voll"),
        slider("epicanthus", "Innenlidfalte", "Offen", "Bedeckt"),
    },
    {
        area = "Augen", title = "Unterlid",
        slider("bagVolume", "Tränensack", "Glatt", "Voll"),
        slider("bagHeight", "Höhe", "Tief", "Hoch"),
        slider("bagDepth", "Augenschatten", "Hohl", "Vor"),
    },
    {
        area = "Augen", title = "Brauen",
        stepper("brows", "Augenbrauen", {"Gerade", "Geschwungen", "Fein", "Dicht", "Buschig"}),
        slider("browHeight", "Brauenhöhe", "Tief", "Hoch"),
        slider("browTilt", "Brauenwinkel", "Fallend", "Steigend"),
        slider("browDepth", "Brauenwulst", "Flach", "Ausgeprägt"),
    },
    {
        area = "Nase", title = "Form", turn = 1.05,
        slider("nose", "Nasenbreite", "Schmal", "Breit"),
        slider("noseLength", "Nasenlänge", "Kurz", "Lang"),
        slider("depth", "Nasentiefe", "Flach", "Ausgeprägt"),
        slider("noseVolume", "Nasenfülle", "Fein", "Kräftig"),
        slider("noseForward", "Nasenlage", "Zurück", "Vor"),
        slider("noseY", "Nasenhöhe", "Tief", "Hoch"),
    },
    {
        area = "Nase", title = "Rücken", turn = 1.05,
        slider("bridge", "Nasenrücken", "Hohl", "Gewölbt"),
        slider("noseHump", "Nasenhöcker", "Glatt", "Ausgeprägt"),
        slider("noseGreek", "Stirnansatz", "Eingezogen", "Gerade"),
        slider("noseRoot", "Breite oben", "Schmal", "Breit"),
        slider("noseLower", "Breite unten", "Schmal", "Breit"),
        slider("nosePress", "Stauchung", "Gestaucht", "Gestreckt"),
    },
    {
        area = "Nase", title = "Spitze", turn = 1.05,
        slider("tip", "Nasenspitze", "Tief", "Hoch"),
        slider("tipWidth", "Spitzenbreite", "Schmal", "Breit"),
        slider("septum", "Nasensteg", "Fallend", "Steigend"),
        slider("noseBase", "Nasenbasis", "Tief", "Hoch"),
    },
    {
        area = "Nase", title = "Flügel",
        slider("nostrilWidth", "Nasenflügel", "Schmal", "Breit"),
        slider("nostrilFlare", "Blähung", "Eng", "Weit"),
        slider("nostrilAngle", "Flügelhöhe", "Tief", "Hoch"),
    },
    {
        area = "Mund", title = "Form",
        slider("lips", "Lippenfülle", "Schmal", "Voll"),
        slider("width", "Mundbreite", "Schmal", "Breit"),
        slider("mouthY", "Mundposition", "Tief", "Hoch"),
        slider("mouthHeight", "Mundhöhe", "Flach", "Hoch"),
        slider("mouthDepth", "Mundwölbung", "Flach", "Gewölbt"),
        slider("mouthForward", "Mundlage", "Zurück", "Vor"),
    },
    {
        area = "Mund", title = "Oberlippe",
        slider("upperVolume", "Fülle", "Schmal", "Voll"),
        slider("upperHeight", "Höhe", "Niedrig", "Hoch"),
        slider("upperWidth", "Breite", "Schmal", "Breit"),
        slider("upperMiddle", "Mitte", "Tief", "Hoch"),
        slider("cupidBow", "Amorbogen", "Flach", "Betont"),
        slider("cupidWidth", "Breite des Bogens", "Schmal", "Breit"),
    },
    {
        area = "Mund", title = "Unterlippe",
        slider("lowerVolume", "Fülle", "Schmal", "Voll"),
        slider("lowerHeight", "Höhe", "Niedrig", "Hoch"),
        slider("lowerWidth", "Breite", "Schmal", "Breit"),
        slider("lowerMiddle", "Mitte", "Tief", "Hoch"),
    },
    {
        area = "Mund", title = "Winkel",
        slider("corners", "Mundwinkel", "Tief", "Hoch"),
        slider("upperCorner", "Oberlippe außen", "Tief", "Hoch"),
        slider("lowerCorner", "Unterlippe außen", "Tief", "Hoch"),
        slider("philtrum", "Lippenrinne", "Flach", "Betont"),
        slider("dimples", "Grübchen", "Tief", "Glatt"),
        slider("laughLines", "Lachfalten", "Am Mund", "Zur Nase"),
    },
    {
        area = "Ohren", title = "Größe", turn = 1.2,
        slider("ears", "Ohrengröße", "Klein", "Groß"),
        slider("earHeight", "Ohrenhöhe", "Kurz", "Lang"),
        slider("earDepth", "Ohrenbreite", "Schmal", "Breit"),
        slider("earLobe", "Ohrläppchen", "Klein", "Groß"),
    },
    {
        area = "Ohren", title = "Stellung", turn = 0.6,
        slider("earWing", "Abstand oben", "Anliegend", "Abstehend"),
        slider("earFlap", "Abstand gesamt", "Anliegend", "Abstehend"),
        slider("earTurn", "Drehung", "Zurück", "Vor"),
        slider("earForward", "Lage", "Zurück", "Vor"),
        slider("earY", "Ansatz", "Tief", "Hoch"),
    },
    {
        area = "Ohren", title = "Form", turn = 1.2,
        slider("earPointed", "Spitz", "Neutral", "Spitz"),
        slider("earRound", "Rund", "Neutral", "Rund"),
        slider("earSquare", "Eckig", "Neutral", "Eckig"),
        slider("earTriangle", "Dreieckig", "Neutral", "Dreieckig"),
    },
    {
        area = "Make-up", title = "Make-up", reset = 1,
        pigment("lipstick", "Lippenstift", 0xd96375, 0xed5238, 0xc71321, 0xa31f52, 0x6e111c, 0xa14a40, 0x6b214d),
        pigment("eyeshadow", "Lidschatten", 0xedbf82, 0xa15729, 0x99597d, 0x5e2957, 0x5e7d5c, 0x263b61, 0x332e36),
        pigment("blush", "Rouge", 0xff703b, 0xf04561, 0xbd472b),
        stepper("eyeliner", "Lidstrich", Cosmetics.labels.eyeliner),
        stepper("lashes", "Wimpern", Cosmetics.labels.lashes),
        stepper("freckles", "Sommersprossen", {"Keine", "Dezent", "Leicht", "Deutlich", "Viele"}),
    },
}
