-- Group the visible picker indices without moving any of the released storage slots.
local function group(name, ...)
    return {name = name, ids = {...}}
end

return {
    top = {
        group("Korsagen", 1, 2, 3, 4), group("Crops", 5, 6, 7, 8, 9),
        group("Shirts", 20, 21, 22, 26, 12, 24), group("Blusen", 14, 15, 16, 23, 25),
        group("Sport", 10, 11, 13, 17, 18, 19),
    },
    coat = {
        group("Freizeit", 1, 2, 5, 6, 7, 8), group("Westen", 3, 9, 15),
        group("Arbeit", 11, 12, 13, 14, 16, 22), group("Bühne", 19, 20, 21),
        group("Geschlossen", 4, 10, 17, 18),
    },
    trouserCut = {
        group("Shorts", 1, 2, 3, 7, 12, 15), group("Eng", 4, 5, 6),
        group("Sport", 8, 9, 10), group("Freizeit", 11, 13, 14),
        group("Arbeit", 16, 17, 18), group("Weit", 19, 20, 21, 22),
    },
    dress = {
        group("Alltag", 1, 2, 3, 4, 5, 6, 10, 13), group("Kurz", 7, 16, 18, 22),
        group("Abend", 8, 9, 12, 15, 21, 23, 24), group("Thema", 11, 14, 17, 19, 20),
    },
    costume = {
        group("Fest", 1, 2, 3, 4, 5, 6, 7, 8), group("Fantasie", 9, 10, 11, 12, 13, 14, 15, 16),
        group("Tiere", 17, 18, 19),
    },
    foundation = {
        group("BHs", 1, 4, 5, 6, 10, 11, 12, 15, 16), group("Bustiers", 2, 7, 9, 14), group("Sport", 3, 8, 13),
    },
    briefs = {
        group("Slips", 1, 4, 5, 6, 7, 8, 10, 12), group("Shorts", 2, 3, 9, 11, 13),
    },
    swimTop = {
        group("Bikinis", 1, 2, 3, 4, 5, 6, 12, 13, 14), group("Schwimmshirts", 7, 8, 9, 10, 11),
    },
    swimBottom = {
        group("Slips", 1, 2, 4, 7, 8, 12, 13, 14), group("Shorts", 3, 5, 6, 9, 10, 11),
    },
    stockingLength = {
        group("Kurz", 1, 2, 3, 4, 5, 6, 7, 8, 9), group("Knielang", 10, 11, 12),
        group("Overknees", 13, 14, 15, 16, 17, 18, 19, 20, 21), group("Strumpfhosen", 22, 23),
    },
    shoePair = {
        group("Klassisch", 1, 2, 3, 4, 10, 11, 12, 13, 14), group("Sport", 5, 6, 7, 8, 9),
        group("Stiefel", 15, 16, 17, 18, 19, 20, 21, 22, 23), group("Sommer", 24, 25, 26, 27, 28, 29),
        group("Absätze", 30, 31, 32, 33, 34),
    },
}
