-- Group the visible picker indices without moving any of the released storage slots.
local function group(name, ...)
    return {name = name, ids = {...}}
end

local function trade(...)
    return {name = "Betriebe", brand = "Faltensteg", ids = {...}}
end

local function revier(...)
    return {name = "Revier", brand = "Kaimasche", ids = {...}}
end

local groups = {
    top = {
        group("Korsagen", 1, 2, 3, 4), group("Crops", 5, 6, 7, 8, 9),
        group("Shirts", 20, 21, 22, 26, 12, 24, 35, 36, 39, 40, 42), group("Blusen", 14, 15, 16, 23, 25, 31, 32, 33, 38),
        group("Sport", 10, 11, 13, 17, 18, 19), group("Neckholder", 27, 28, 29, 30, 46),
        group("Sommer", 34, 37, 41), group("Nachtleben", 43, 44, 45, 47, 48, 49, 50, 51, 52, 53, 54),
        group("Tidenbruch", 55, 56, 57, 58, 59, 60, 61, 62),
        trade(63, 64),
        revier(65, 66, 67),
        {name = "Dienst & Werft", brand = "Schottmaß", ids = {68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79}},
        {name = "Bar & Büro", brand = "Federkai", ids = {80, 81, 82, 83, 84, 85, 86, 87}},
        {name = "Livemusik", brand = "Bruchlicht", ids = {88, 89, 90, 91, 92, 93, 94, 95, 96, 97}},
    },
    vest = {
        group("Klassisch", 1, 2, 3, 4, 5, 6, 7), group("Tidenbruch", 8, 9, 10),
        trade(11, 12),
        {name = "Kielripp", brand = "Kielripp", ids = {13, 14, 15, 16, 17, 18}},
    },
    coat = {
        group("Freizeit", 1, 2, 5, 6, 7, 8, 23, 24, 26, 27, 32, 33, 52, 53), group("Westen", 3, 9, 15, 28, 39),
        group("Arbeit", 11, 12, 13, 14, 16, 22), group("Bühne", 19, 20, 21, 31, 35, 36, 37),
        group("Geschlossen", 4, 10, 17, 18), group("Outdoor", 29, 34, 38, 51),
        group("Business", 25, 30, 50), group("Kutten", 40, 41, 42, 43, 44, 45, 46, 47, 48, 49),
    },
    trouserCut = {
        group("Shorts", 1, 2, 3, 7, 12, 15, 37, 38, 39), group("Eng", 4, 5, 6),
        group("Sport", 8, 9, 10), group("Freizeit", 11, 13, 14),
        group("Arbeit", 16, 17, 18, 40, 41), group("Weit", 19, 20, 21, 22),
        group("Jeans", 23, 24, 25, 26, 27, 44, 46, 48), group("Stoff", 28, 29, 30, 31, 32, 36),
        group("Cargo", 33, 34, 35), group("Mode", 42, 43, 45, 47),
        group("Nachtleben", 49, 50, 51, 52, 53, 54, 55, 56, 57, 58),
        {name = "Kiez", brand = "Gassenlot", ids = {59, 60, 61, 62}},
        {name = "Revierwechsel", brand = "Kantwasser", ids = {63, 64, 65, 66, 67, 68}},
        {name = "Kontor", brand = "Satzkontor", ids = {69, 70, 71, 72, 73, 74}},
        {name = "Punk", brand = "Gegenlitze", ids = {75, 76, 77, 78}},
        {name = "Skate & Street", brand = "Rollensturz", ids = {79, 80, 81, 82}},
        {name = "Hafen & Werkstatt", brand = "Kranlasche", ids = {83, 84, 85, 86, 87, 88}},
        {name = "Feierabend", brand = "Bogenhain", ids = {89, 90, 91, 92, 93, 94}},
    },
    shorts = {
        group("Sport", 1, 2, 3),
        {name = "Überzieher", brand = "Halbflut", ids = {4, 5, 6}},
        {name = "Betriebe", brand = "Saumsprung", ids = {7, 8}},
        {name = "Revierwechsel", brand = "Kantwasser", ids = {9}},
        {name = "Kontor", brand = "Satzkontor", ids = {10}},
        {name = "Skate & Street", brand = "Rollensturz", ids = {11}},
        {name = "Hafen & Werkstatt", brand = "Kranlasche", ids = {12}},
        {name = "Feierabend", brand = "Bogenhain", ids = {13, 14}},
        {name = "Punk", brand = "Gegenlitze", ids = {15}},
    },
    dress = {
        group("Alltag", 1, 2, 3, 4, 5, 6, 10, 13, 25), group("Kurz", 7, 16, 18, 22),
        group("Abendmode", 8, 9, 12, 15, 21, 23, 24, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37,
            48, 49, 50, 51, 52, 53, 54, 55),
        group("Thema", 11, 14, 17, 19, 20), group("Nachtleben", 38, 39, 40, 41, 42, 43, 44, 45, 46, 47),
        trade(56),
        revier(57, 58),
    },
    costume = {
        group("Fest", 1, 2, 3, 4, 5, 6, 7, 8), group("Fantasie", 9, 10, 11, 12, 13, 14, 15, 16),
        group("Tiere", 17, 18, 19),
        {name = "Overalls", brand = "Werksiel", ids = {20, 21, 22, 23}},
        trade(24),
        revier(25),
        {name = "Backbord", brand = "Dockfalte", ids = {26, 27, 28, 29, 30, 31, 32, 33, 34, 35}},
    },
    foundation = {
        group("BHs", 1, 4, 5, 6, 10, 11, 12, 15, 16), group("Bustiers", 2, 7, 9, 14), group("Sport", 3, 8, 13),
        group("Rückenfrei & Träger", 17, 18, 19, 20, 21, 22),
        group("Rollenmode", 23, 24, 25),
        {name = "Betriebe", brand = "Fadengang", ids = {26}},
    },
    briefs = {
        group("Slips", 1, 4, 5, 30, 31, 32, 6, 7, 8, 10, 12, 16, 17, 18),
        group("Tangas", 22, 23, 24, 25, 14), group("Stringtangas", 26, 27, 28, 29, 15),
        group("Shorts", 2, 3, 9, 11, 13),
        group("Rollenmode", 19, 20, 21),
        {name = "Betriebe", brand = "Fadengang", ids = {33}},
        {name = "Backbord", brand = "Luvkern", ids = {34, 35, 36, 37, 38, 39, 40, 41}},
    },
    swimTop = {
        group("Bikinis", 1, 2, 3, 4, 5, 6, 12, 13, 14), group("Schwimmshirts", 7, 8, 9, 10, 11),
    },
    swimBottom = {
        group("Slips", 1, 2, 4, 7, 8, 12, 13, 14), group("Shorts", 3, 5, 6, 9, 10, 11),
        {name = "Revierwechsel", brand = "Kantwasser", ids = {15}},
        {name = "Wassersport", brand = "Pegelzug", ids = {16, 17, 18, 19, 20, 21, 22, 23}},
    },
    stockingLength = {
        group("Kurz", 1, 2, 3, 4, 5, 6, 7, 8, 9), group("Knielang", 10, 11, 12),
        group("Overknees", 13, 14, 15, 16, 17, 18, 19, 20, 21), group("Strumpfhosen", 22, 23),
        group("Rollenmode", 24, 25, 26),
        {name = "Betriebe", brand = "Fadengang", ids = {27}},
        {name = "Backbord", brand = "Peilrippe", ids = {28, 29, 30, 31, 32, 33, 34, 35}},
    },
    socks = {
        group("Klassisch", 1, 2, 3, 4), group("Rollenmode", 5, 6, 7, 8),
    },
    shoePair = {
        group("Klassisch", 1, 2, 3, 4, 10, 11, 12, 13, 14, 35, 36, 37, 38), group("Sport", 5, 6, 7, 8, 9, 39, 40, 41, 42),
        group("Stiefel", 15, 16, 17, 18, 19, 20, 21, 22, 23, 43, 44), group("Sommer", 24, 25, 26, 27, 28, 29),
        group("Absätze", 30, 31, 32, 33, 34, 45, 46, 47, 48, 49, 50),
    },
    skirt = {
        group("Mini", 1, 2, 3, 4, 5, 6), group("Kurz", 7, 8, 9, 10, 11),
        group("Midi", 12, 13, 14, 15, 16), group("Maxi", 17, 18, 19, 20, 21),
        {name = "Betriebe", brand = "Saumsprung", ids = {22, 23}},
        {name = "Revierwechsel", brand = "Kantwasser", ids = {24}},
    },
    mask = {group("Klassisch", 1, 2, 3, 4)},
    headwear = {
        group("Caps", 1, 18, 19, 20, 21, 22, 23, 24, 25),
        group("Hüte", 2, 4, 5, 8, 13, 14), group("Mützen", 3, 6, 7, 9, 10, 15),
        group("Fest", 11, 12, 16, 17),
    },
    eyewear = {group("Klarglas"), group("Sonnenbrillen")},
    belt = {
        group("Leder", 1, 2, 3, 4, 5, 6, 7), group("Metall", 8, 9, 10, 11),
        group("Funktion", 12, 13, 14, 15, 16), group("Schmuck", 17, 18, 19, 20, 21),
        {name = "Betriebe", brand = "Flohgold", ids = {27, 28}},
        {name = "Viertel", brand = "Sielschloss", ids = {22, 23, 24, 25, 26}},
        {name = "Revier", brand = "Hakenort", ids = {29, 30}},
        {name = "Kaizeug", brand = "Faltmaß", ids = {31, 32}},
    },
    armwear = {
        group("Sport", 1, 2, 3, 4, 5), group("Club", 6, 7, 8, 9, 15, 16),
        group("Zierstulpen", 10, 11, 12, 13, 14, 17),
        group("Abendmode", 23, 24, 25, 26, 27, 28, 29, 30, 31),
        {name = "Betriebe", brand = "Seifenlot", ids = {32}},
        {name = "Viertel", brand = "Stichlot", ids = {18, 19, 20, 21, 22}},
        {name = "Revier", brand = "Faustwerk", ids = {33, 34}},
        {name = "Kaizeug", brand = "Griffbogen", ids = {35, 36, 37, 38, 39, 40}},
    },
}

local Eyewear = require("games.linden.character.accessories.eyewear")
for cut = 1, 51 do
    local ids = groups.eyewear[Eyewear.clear(cut) and 1 or 2].ids
    ids[#ids+1] = cut
end
local jewellery = {
    group("Klassisch", 1, 2, 3, 4),
    {name = "Schichtwechsel", brand = "Molenbruch", ids = {5, 6, 7, 8}},
    {name = "Revierwechsel", brand = "Lotfaden", ids = {9, 10, 11, 12}},
    {name = "Herren", brand = "Salzgold", ids = {13, 14, 15, 16}},
}
for _, key in ipairs(require("games.linden.character.details").jewellery) do groups[key] = jewellery end

local collections = require("games.linden.brands.collections")
for _, family in ipairs(collections.masks.groups) do
    groups.mask[#groups.mask + 1] = family
end
for _, family in ipairs(collections.hats.groups) do
    groups.headwear[#groups.headwear + 1] = family
end
for _, family in ipairs(collections.coats.groups) do
    groups.coat[#groups.coat + 1] = family
end
-- The first four tiles are barefoot and the three original colour sets. Cut 1 selects these.
for _, family in ipairs(collections.shoes.groups) do
    local ids = {}
    for i, cut in ipairs(family.ids) do ids[i] = cut + 3 end
    groups.shoePair[#groups.shoePair + 1] = {name = family.name, brand = family.brand, ids = ids}
end

-- Keep the published picker positions, including fields whose visible indices differ from save slots.
local Dressing = require("games.linden.editor.dressing")
local labels = require("games.linden.character.clothing").labels
local function append(field, name, first, choices)
    local ids = {}
    for i = first, #choices do ids[#ids + 1] = i end
    if #ids == 0 then return end
    local list = groups[field]
    list[#list + 1] = {name = name, ids = ids}
end

groups.suit = {group("Klassisch", 1, 2, 3, 4, 5, 6, 7)}
append("suit", "Klint", 8, Dressing.suits)
local corsets = groups.top[1].ids
for cut = 98, 122 do corsets[#corsets + 1] = cut end
append("top", "Klint", 123, labels.top)
append("trouserCut", "Klint", 95, Dressing.bottoms)
append("foundation", "Klint", 27, Dressing.bras)
append("shoePair", "Klint", 196, Dressing.pairs)
for field, first in pairs({dress = 59, skirt = 25, coat = 146, briefs = 42, swimTop = 15, swimBottom = 24,
                           headwear = 50, eyewear = 52, belt = 33, armwear = 41}) do
    append(field, "Klint", first, labels[field])
end

return groups
