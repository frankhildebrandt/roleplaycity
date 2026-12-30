-- Thornbuckle sells each cut in its own finish and colours. A row lists
-- name, category, occasion, price = cents, finish = 1, color = 3, metal = 19.
-- The three series of scripts/characters/harness follow each other with ten cuts each.
local rows = {}

local function series(first, cuts)
    for i, row in ipairs(cuts) do rows[first + i - 1] = row end
end

-- Classic leather
series(2, {
    {"Torwache · Bulldog-Harness", "Harness", "Club", price = 14900, finish = 1, color = 23, metal = 19},
    {"Sprosse · H-Harness", "Harness", "Club", price = 17900, finish = 1, color = 6, metal = 62},
    {"Brückenpfeiler · Y-Harness", "Harness", "Club", price = 16900, finish = 1, color = 23, metal = 19},
    {"Meldereiter · Koppel mit Schulterriemen", "Harness", "Street", price = 15900, finish = 1, color = 39, metal = 62},
    {"Nachtkurier · Schulterholster", "Schulter", "Street", price = 22900, finish = 1, color = 42, metal = 63},
    {"Eichenfass · Nietenkoppel", "Mieder", "Street", price = 13900, finish = 1, color = 6, metal = 19},
    {"Kesselhaus · Schnallenmieder", "Mieder", "Avantgarde", price = 28900, finish = 1, color = 57, metal = 62},
    {"Dachschiefer · Schulterplatten", "Schulter", "Avantgarde", price = 31900, finish = 1, color = 3, metal = 20},
    {"Doppelmond · Plattenharness", "Harness", "Club", price = 21900, finish = 1, color = 49, metal = 19},
    {"Glockenseil · Halsband mit Riemen", "Halsband", "Abend", price = 11900, finish = 4, color = 23, metal = 19},
})

-- Gothic
series(12, {
    {"Nachtmesse · Unterbrustkorsage", "Mieder", "Avantgarde", price = 21900, finish = 1, color = 23, metal = 19},
    {"Maßwerk · Kathedralharness", "Harness", "Avantgarde", price = 16900, finish = 1, color = 23, metal = 20},
    {"Altweibersommer · Spinnennetz", "Harness", "Club", price = 18500, finish = 2, color = 23, metal = 19},
    {"Rippenbogen · Rippenharness", "Harness", "Club", price = 19500, finish = 1, color = 2, metal = 20},
    {"Rabenkragen · Federkragen", "Halsband", "Avantgarde", price = 14500, finish = 4, color = 23, metal = 20},
    {"Mondwechsel · Kettenkragen", "Kette", "Abend", price = 12900, finish = 4, color = 98, metal = 19},
    {"Vesper · Taillenformer", "Mieder", "Street", price = 17500, finish = 1, color = 49, metal = 63},
    {"Schwalbennest · Trägermieder", "Mieder", "Abend", price = 23900, finish = 4, color = 106, metal = 19},
    {"Totengräber · Corsagenweste", "Mieder", "Avantgarde", price = 32000, finish = 1, color = 3, metal = 62},
    {"Dornenhecke · Bogenmieder", "Mieder", "Avantgarde", price = 28900, finish = 1, color = 105, metal = 19},
})

-- Clubwear
series(22, {
    {"Basslinie · Stachelharness", "Harness", "Club", price = 14900, finish = 2, color = 23, metal = 19},
    {"Pfeilschnell · Riemenmieder", "Mieder", "Club", price = 12900, finish = 3, color = 102, metal = 19},
    {"Nachtgitter · Käfigrücken", "Harness", "Club", price = 18900, finish = 3, color = 23, metal = 19},
    {"Notaus · Zippergürtel", "Mieder", "Club", price = 21900, finish = 2, color = 46, metal = 19},
    {"Querschläger · Schrägriemen", "Schulter", "Avantgarde", price = 16500, finish = 2, color = 23, metal = 22},
    {"Silberregen · Kettenharness", "Kette", "Abend", price = 17500, finish = 1, color = 23, metal = 19},
    {"Bollwerk · Stachelschultern", "Schulter", "Club", price = 24500, finish = 2, color = 23, metal = 19},
    {"Rautenfunk · Gittermieder", "Mieder", "Club", price = 19900, finish = 3, color = 66, metal = 22},
    {"Dornenkeil · Spitzenkragen", "Halsband", "Avantgarde", price = 15900, finish = 1, color = 23, metal = 19},
    {"Dreiklang · Dreieckharness", "Harness", "Club", price = 17900, finish = 2, color = 87, metal = 19},
})

return rows
