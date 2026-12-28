local number = require("games.linden.character.packs")

-- The position in this catalogue is the chosen beard. Append entries to preserve previous characters.
-- After the mesh, an entry may tell how much stubble the skin shows around it: some or a lot.
local Beards = {
    title = "Bärte", field = "beardStyle", original = 7,
    lengths = {"Kurz", "Mittel", "Lang"},
    styles = {"Stoppeln", "Schnurrbart", "Kinnbart", "Backenbart", "Vollbart"},
}

Beards.cuts = {
    {"Rasiert", 1, 1},
    {"Dreitagebart", 1, 1, nil, 1},
    {"Schnurrbart", 1, 2, "chevron"},
    {"Kurzbart", 1, 5, "boxed"},
    {"Kinnbart", 1, 3, "goatee"},
    {"Koteletten", 1, 4, "sideburns"},
    {"Vollbart", 2, 5, "fullbeard", 2},
    {"Zehntagebart", 1, 1, "heavy", 1},
    {"Bleistiftbart", 1, 2, "pencil"},
    {"Walrossbart", 2, 2, "walrus"},
    {"Hufeisenbart", 2, 2, "horseshoe"},
    {"Zwirbelbart", 2, 2, "handlebar"},
    {"Kaiserbart", 2, 2, "kaiser"},
    {"Englischer Schnurrbart", 2, 2, "english"},
    {"Dalí", 2, 2, "dali"},
    {"Fliege", 1, 3, "soul"},
    {"Ziegenbart", 2, 3, "billy"},
    {"Henriquatre", 1, 3, "circle"},
    {"Van Dyck", 2, 3, "vandyke"},
    {"Ankerbart", 1, 3, "anchor"},
    {"Balbo", 1, 3, "balbo"},
    {"Hollywood", 1, 5, "hollywood"},
    {"Kinnriemen", 1, 4, "strap"},
    {"Backenbart", 2, 4, "chops"},
    {"Franz-Joseph-Bart", 2, 4, "joseph"},
    {"Verdi", 2, 5, "verdi"},
    {"Garibaldi", 2, 5, "garibaldi", 2},
    {"Entenschwanz", 2, 5, "ducktail", 2},
    {"Gabelbart", 3, 5, "fork", 2},
    {"Wikingerbart", 3, 5, "norse", 2},
    {"Langer Vollbart", 3, 5, "flowing", 2},
    {"Rauschebart", 3, 5, "wizard", 2},
}

-- The first beards share a symbol with the hair colour. All later ones have a field of their own.
function Beards.chosen(look)
    return look.beardCut > 1 and look.beardCut + Beards.original - 1 or look.beard
end

-- Return the field and the value that save a chosen beard.
function Beards.slot(id)
    if id > Beards.original then return "beardCut", id - Beards.original + 1 end
    return "beard", id
end

return number(Beards)
