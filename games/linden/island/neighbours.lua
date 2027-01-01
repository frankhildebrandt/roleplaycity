-- Place shop names, cottage widths and open passages (negative metres) along a street.
local plots, lot = {}, 0

-- A table {metres, former plots} leaves room for a walk-in house and keeps the seeds of the rest of the island.
local function joined(entry)
    return type(entry) == "string" or type(entry) == "table"
end

local function row(street, axis, fixed, facing, start, lots)
    local rotated = axis == "x"
    local right = rotated and -facing or facing
    local offset, previous = start, nil
    for i, entry in ipairs(lots) do
        local shop, taken = type(entry) == "string", type(entry) == "table"
        local width = shop and 10 or taken and entry[1] or entry
        if taken then
            lot, previous = lot + entry[2], nil
        elseif width > 0 then
            local seed = 13483 + lot * 379
            lot = lot + 1
            local center = offset + width / 2
            local depth = shop and 9.5 or 9.6
            local building = {
                street = street, seed = seed, facing = facing, yaw = rotated and 90 or 0,
                x = rotated and fixed or center, z = rotated and center or fixed,
                w = rotated and depth or width, d = rotated and width or depth,
                kind = shop and "frontage" or "captain", name = shop and entry or nil,
                h = shop and 10 + (seed % 11) * 0.4 or 7.6 + (seed % 7) * 0.33,
                joinLeft = shop and joined(lots[i - right]),
                joinRight = shop and joined(lots[i + right]),
            }
            if previous and shop then building.adjoins = previous end
            plots[#plots + 1] = building
            previous = shop and building or nil
        else
            previous = nil
        end
        offset = offset + math.abs(width)
    end
end

-- Lindenstadt. Leave passages to the old workshop courtyards between groups of shops.
row("Nordwall", "z", -172,-1, -184, {"Wollstube Tilly", "Lindenlicht", "Feinwerk", -4, "Ton & Tasse", "Möwenpost", "Zum Raben"})
row("Nordwall", "z", -172,-1, -94, {13,-4,14})
-- The Lindwurm pharmacy stands on the corner of Marktgasse. Optik Lenz moved across the street.
row("Nordwall", "z", -172,-1, -41, {"Backstube Mahn", "Käseecke", -5, "Lesezeichen", "Bock & Sohn", {20, 2}})
row("Nordwall", "z", -172,-1, 41, {"Optik Lenz",-7,13,-4,14})
row("Nordwall", "z", -172,-1, 117, {"Dielen & Co", "Altes Kino", -6, 14,-4,13,-5,12})
row("Am Markt", "z", -125,1, -183, {"Posthorn", "Knopfloch"})
row("Am Markt", "z", -125,1, -92, {"Stadtbote", "Frischemarkt", "Krämer"})
row("Am Markt", "z", -125,1, -41, {"Papier & Feder", "Tiedje", "Hof Reese", -4, "Drei Linden", "Galerie Rot", "Leihbücherei"})
row("Am Markt", "z", -125,1, 41, {"Blumen Voss", "Feinkost Hahn", -6, "Uhren Lange", "Fleetleder", "Mützenmacher"})
row("Am Markt", "z", -125,1, 117, {13,-5,12,-6, "Lampenlager", "Velten", "Sattlerei", "Neue Zeit"})
row("Kleine Zeile", "z", -56,1, -141, {"Friedas Eis", "Lüttje Welt"})
row("Kleine Zeile", "z", -56,1, -41, {"Inselkräuter", "Alte Münze"})
row("Kleine Zeile", "z", -56,1, 40, {"Filmrolle", "Korn & Kern"})
row("Kleine Zeile", "z", -28,-1, -98, {"Café Gold", "Bücher Ehlers"})
row("Kleine Zeile", "z", -28,-1, 117, {13})
row("Lindenkai", "z", 26,-1, -184, {"Lindenbad", "Klangraum", -3.5, "Anker & Lot", "Am Kamin", "Tangente", "Das Deck"})
row("Lindenkai", "z", 26,-1, 78, {"Uferladen", "Eis am Kai"})
row("Lindenkai", "z", 26,-1, 116, {"Hafenbrot", "Café Fünf", -4, "Südwind", "Flaschenpost", "Perlentaucher", -4, 13})
row("Kanalweg", "z", 47,1, -13, {"Grauer Kater", "Sielräder"})
row("Kanalweg", "z", 47,1, 38, {13})
row("Kanalweg", "z", 47,1, 179, {"Pantry", "Faltboot"})
row("Rosenkamp", "z", 114,1, 117, {12,-4,13,-6,12})
row("Rosenkamp", "z", 142,-1, -183, {12,-5,14,-4,12,-6,13})
row("Rosenkamp", "z", 142,-1, -97, {"Atelier Mertens", "Bügelstube", "Rosenrot"})
row("Rosenkamp", "z", 142,-1, -40, {13,-6,12,-3,13,-5,12})
row("Rosenkamp", "z", 142,-1, 40, {13,-4,12,-4,12})
row("Rosenkamp", "z", 142,-1, 119, {12,-5,14,-3,13,-6,"Glas Heuer","Farben Timm"})
row("Südring", "z", 194,1, -183, {"Ahrens & Söhne", "Radio Behr"})
row("Südring", "z", 194,1, -4, {12,-3,13})
row("Südring", "z", 194,1, 116, {13,-3,12})
row("Osterallee", "x", 222,-1, -116, {14,-5,12,-6,13,-12,"Formblech", "Polster Jensen", -4,"Holm & Kroll","Wollstube Tilly"})
row("Osterallee", "x", 222,-1, 30, {13,-5,14,-4,12,-7,14,-5,13,-4,12})

-- The fishing harbour faces a working quay. The beach road has wider garden gates.
row("Westhafen", "z", -715,1, -3497, {"Fisch Kühl","Kutterstube","Kabeljau",-4,"H. Öster","Liek & Tau",-7,13,-5,12,-4,14})
row("Westhafen", "z", -685,-1, -3568, {"Krabbenkiste","Aalrauch",-4,"Kiosk Nuri","Am Ponton","Seenebel"})
row("Westhafen", "z", -685,-1, -3460, {"Räucherei","Schiffszwieback","Lotsenblick",-5,12,-6,13,-4,14,-12,12})
row("Seestraße", "z", -2105,1, 3005, {14,-5,12,-8,13,-6,"Strandperle","Badehaus","Dünengras"})
row("Seestraße", "z", -2105,1, 3157, {"Jollenclub","Muscheln","Friedas Eis",-4,"Wellenbrecher","Korbrand",-6,13})
row("Seestraße", "z", -2075,-1, 3004, {"Lido Bar","Windspiel",-7,13,-6,12,-5,13})
row("Seestraße", "z", -2075,-1, 3173, {12,-4,13,-5,13})
row("Oststrand", "x", 3255,-1, -2068, {12,-5,14,-6,13,-4,12,-5,13})
row("Werftstraße", "z", 3455,1, 293, {"Schiffsbedarf","Dock 3"})
row("Werftstraße", "z", 3455,1, 430, {"Packstube","Zollhaus",-7,"Trockendock","Hafenschänke"})
row("Werftstraße", "z", 3485,-1, 294, {"Seemannsgarn","Ballast","Kaikante",-5,"Achterdeck","Kettenzug"})
row("Werftstraße", "z", 3485,-1, 437, {"Takelwerk","Westol",-6,"Lotsenkaffee","U. Prange"})
row("Kranweg", "x", 436,-1, 3388, {12,-5,14,-4,13})

-- Inland villages follow the roads, with gaps for tracks to the fields.
row("Nordkap", "x", -977,1, -6520, {13,-8,12,-5,14,-12,"Kap Tee",-6,13,-5,12})
row("Nordkap", "x", -943,-1, -6498, {12,-5,13,-10,14,-7,12,-6,14})
row("Tannenpass", "x", -937,1, -4009, {13,-7,14,-5,12,-8,"Waldcafé"})
row("Tannenpass", "x", -903,-1, -3984, {14,-6,13,-7,12,-9,13})
row("Tannengrund", "x", -2883,-1, -2798, {12,-6,13,-7,"Forsthaus",-9,13})
row("Tannengrund", "x", -2883,-1, -2645, {13,-6,12,-7,14})
row("Mühlweg", "x", 663,1, -1632, {14,-5,13,-6,"Kornkammer",-4,12})
row("Mühlweg", "x", 697,-1, -1636, {12,-4,14,-7,12})
row("Mühlweg", "z", -1557,1, 549, {13,-5,12,-4,14,-6,"Hof Reese",-4,13})
row("Salzmarsch", "x", 853,1, 1458, {12,-9,14,-6,12,-8,"Milchkanne",-6,13})
row("Salzmarsch", "x", 887,-1, 1491, {14,-5,12,-7,14,-4,12,-12,13})
row("Westermarsch", "x", -1283,-1, 1483, {13,-5,14,-7,12,-8,"Kleeblatt"})
return plots
