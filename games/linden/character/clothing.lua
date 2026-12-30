local Collection = require("games.linden.character.collection")
local Clothing = {}

-- Indices are shared by the editor, rendering and saved characters. Append new choices deliberately.
local wrist = {"Frei", "Armbanduhr", "Lederband", "Armreif", "Doppelniete", "Festmacher", "Spätschicht", "Séparée",
               "Nullzeit", "Nachtpass", "Apfelblüte", "Schaumsaum",
               "Logenuhr", "Zugöse", "Schichtholz", "Querbolzen"}
local ear = {"Frei", "Stecker", "Creole", "Anhänger"}
local ring = {"Frei", "Silber", "Gold", "Schwarz", "Sechskant", "Drahtrest", "Lichtpunkt", "Türsiegel",
              "Wellenritt", "Vollpegel", "Jawort", "Triebspitze",
              "Blaue Stunde", "Kieferbruch", "Kugellauf", "Achtknoten"}
Clothing.labels = {
    outfit = {"Hemd", "Steppjacke", "Sakko", "T-Shirt", "Sweatshirt", "Streifenhemd", "Latz & Shirt", "Unterhemd"},
    trousers = {"Jeans", "Denim", "Anzughose", "Freizeithose", "Chino", "Stoffhose", "Arbeitshose", "Ohne Hose"},
    lower = {"Boxer · Marine", "Boxer · Rost", "Shorts · Streifen", "Shorts · Schwarz", "Grundschicht"},
    jacket = {"Ohne Jacke", "Steppjacke", "Sakko", "Arbeitsjacke"},
    gloves = {"Keine", "Schwarzes Leder", "Braunes Leder", "Strick"},
    shoes = {"Klassisch", "Weiß", "Braun", "Ohne Schuhe"},
    socks = {"Anthrazit", "Weiß", "Marine gestreift", "Ohne Socken",
             "Deichfaden · Bootssocke", "Krachgarn · Ska", "Taktstrom · Puls", "Molenklub · Raute"},
    neck = {"Frei", "Kette", "Halstuch", "Schal", "Nadelbruch", "Lotsenknoten", "Lichttreppe", "Türgold",
            "Strandfeuer", "B-Seite", "Wildbau", "Waldlicht",
            "Nachtkrawatte", "Hausverbot", "Kickflip", "Wurfanker",
            "Goldöse · Sternenschleife", "Picknick · Satinschleife", "Schlagzeile · Silberstern", "Rotfuchs · Gliederketten",
            "Abendebbe · Goldperle"},
    hat = {"Keine", "Cap", "Mütze", "Hut"},
    glasses = {"Keine", "Schwarz", "Lesebrille", "Rund"},
    mask = {"Keine", "Stoffmaske", "Medizinisch", "Bandana"},
    wristL = wrist, wristR = wrist, earL = ear, earR = ear,
}
for cut, model in pairs(require("games.linden.brands.collections").masks.models) do
    Clothing.labels.mask[cut] = model.label
end
for _, side in ipairs({"L", "R"}) do
    for i = 1, 5 do Clothing.labels["ring" .. side .. i] = ring end
end

for key, labels in pairs(Collection.labels) do Clothing.labels[key] = labels end

-- Eight symbols for the additional garment slots. The original dye, pants, outfit and glasses stay in the base.
Clothing.groups = {
    {"trousers", "lower"}, {"jacket", "gloves", "shoes"}, {"socks", "neck", "hat"},
    {"mask", "wristL", "wristR"}, {"earL", "earR", "ringL1"}, {"ringL2", "ringL3", "ringL4"},
    {"ringL5", "ringR1", "ringR2"}, {"ringR3", "ringR4", "ringR5"},
}

-- A v1 or v2 suit always starts with its matching trousers and no extra layers.
function Clothing.defaults(look)
    Collection.defaults(look)
    for _, group in ipairs(Clothing.groups) do
        for _, key in ipairs(group) do look[key] = 1 end
    end
    look.trousers = look.outfit
end

-- Limit accessories so the character's own features remain visible.
function Clothing.generate(look, pick)
    Clothing.defaults(look)
    if pick(3) == 1 then look.trousers = pick(7) end
    look.lower, look.socks, look.shoes = pick(4), pick(4), pick(3)
    if pick(6) == 1 then look.jacket = 1 + pick(3) end
    if pick(4) == 1 then look.hat = 1 + pick(3) end
    if pick(5) == 1 then look.neck = 1 + pick(3) end
    if pick(3) == 1 then look.wristL = 1 + pick(3) end
    if pick(3) == 1 then look.earL, look.earR = 1 + pick(3), 1 + pick(3) end
    if pick(3) == 1 then look["ring" .. (pick(2) == 1 and "L" or "R") .. pick(5)] = 1 + pick(3) end
end

return Clothing
