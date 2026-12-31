local Catalogue = require("games.linden.brands.collections")
local Eyewear = require("games.linden.character.accessories.eyewear")

-- All numbers here are published cuts, including the individually wearable trousers.
local function line(name, brand, first, last, later)
    local ids = {}
    for cut = first, last or first do ids[#ids + 1] = cut end
    ids[#ids + 1] = later
    return {name = name, brand = brand, ids = ids}
end

local function trade(first, last)
    return line("Betriebe", "Faltensteg", first, last)
end

local function revier(first, last)
    return line("Revier", "Kaimasche", first, last)
end

local function streetwear(catalogue, first, last)
    local lines = {unpack(catalogue.groups)}
    lines[#lines + 1] = line("Streetwear", nil, first, last)
    return lines
end

local collections = {
    coat = streetwear(Catalogue.coats, 236),
    mask = Catalogue.masks.groups,
    headwear = streetwear(Catalogue.hats, 74, 77),
    shoePair = streetwear(Catalogue.shoes, 257, 258),
    top = {
        line("Nachtleben", nil, 43, 54),
        line("Tidenbruch", "Tidenbruch", 55, 62),
        trade(63, 64), revier(65, 67),
        line("Dienst & Werft", "Schottmaß", 68, 79),
        line("Bar & Büro", "Federkai", 80, 87),
        line("Livemusik", "Bruchlicht", 88, 97),
        line("Streetwear", nil, 223, 229, 280),
        line("Underboob", nil, 250, 269),
    },
    vest = {
        line("Tidenbruch", "Tidenbruch", 8, 10), trade(11, 12),
        line("Kielripp", "Kielripp", 13, 18),
    },
    trouserCut = {
        line("Nachtleben", nil, 51, 60),
        line("Kiez", "Gassenlot", 61, 64),
        line("Revierwechsel", "Kantwasser", 65, 70),
        line("Kontor", "Satzkontor", 71, 76),
        line("Punk", "Gegenlitze", 77, 80),
        line("Skate & Street", "Rollensturz", 81, 84),
        line("Hafen & Werkstatt", "Kranlasche", 85, 90),
        line("Feierabend", "Bogenhain", 91, 96),
        line("Streetwear", nil, 173, 177, 198),
    },
    shorts = {
        line("Überzieher", "Halbflut", 4, 6),
        line("Betriebe", "Saumsprung", 7, 8),
        line("Revierwechsel", "Kantwasser", 9),
        line("Kontor", "Satzkontor", 10),
        line("Skate & Street", "Rollensturz", 11),
        line("Hafen & Werkstatt", "Kranlasche", 12),
        line("Feierabend", "Bogenhain", 13, 14),
        line("Punk", "Gegenlitze", 15),
    },
    skirt = {
        line("Betriebe", "Saumsprung", 22, 23),
        line("Revierwechsel", "Kantwasser", 24),
        line("Streetwear", nil, 49, 50),
    },
    dress = {
        line("Brautmode", nil, 26, 37), line("Nachtleben", nil, 38, 47),
        line("Couture", nil, 48, 55), trade(56), revier(57, 58),
        line("Streetwear", nil, 119, 120),
    },
    costume = {
        line("Overalls", "Werksiel", 20, 23), trade(24), revier(25),
        line("Backbord", "Dockfalte", 26, 35), line("Streetwear", nil, 36),
    },
    foundation = {
        line("Rollenmode", nil, 24, 26), line("Betriebe", "Fadengang", 27),
        line("Underboob", nil, 388, 400),
    },
    briefs = {
        line("Rollenmode", nil, 19, 21), line("Betriebe", "Fadengang", 33),
        line("Backbord", "Luvkern", 34, 41),
    },
    swimBottom = {
        line("Revierwechsel", "Kantwasser", 15), line("Wassersport", "Pegelzug", 16, 23),
    },
    stockingLength = {
        line("Rollenmode", nil, 24, 26), line("Betriebe", "Fadengang", 27),
        line("Backbord", "Peilrippe", 28, 35), line("Streetwear", nil, 36, 37),
    },
    socks = {line("Rollenmode", nil, 5, 8)},
    belt = {
        line("Viertel", "Sielschloss", 22, 26), line("Betriebe", "Flohgold", 27, 28),
        line("Revier", "Hakenort", 29, 30), line("Kaizeug", "Faltmaß", 31, 32),
    },
    harness = {
        line("Klassisches Leder", "Thornbuckle", 2, 11), line("Gothic", "Thornbuckle", 12, 21),
        line("Clubwear", "Thornbuckle", 22, 31),
    },
    armwear = {
        line("Viertel", "Stichlot", 18, 22), line("Abendmode", nil, 23, 31),
        line("Betriebe", "Seifenlot", 32), line("Revier", "Faustwerk", 33, 34),
        line("Kaizeug", "Griffbogen", 35, 40),
    },
}

collections.eyewear = {}
for i, maker in ipairs(require("games.linden.brands.optics")) do
    local frames = {name = maker.name, brand = maker.name, ids = {}}
    for cut = 1, #Eyewear.names do
        if Eyewear.brand[cut] == maker.id then frames.ids[#frames.ids+1] = cut end
    end
    collections.eyewear[i] = frames
end

local jewellery = {
    line("Schichtwechsel", "Molenbruch", 5, 8),
    line("Revierwechsel", "Lotfaden", 9, 12),
    line("Herren", "Salzgold", 13, 16),
}
for _, key in ipairs(require("games.linden.character.details").jewellery) do collections[key] = jewellery end
collections.neck = {unpack(jewellery)}
collections.neck[#jewellery+1] = line("Streetwear", nil, 17, 21)

return collections
