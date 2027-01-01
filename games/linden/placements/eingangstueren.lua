-- Thresholds in the shell's local frame. A positive swing opens towards local +Z, zero slides.
local entrances = {
    pizzeria_haus = {w = 2.36, h = 2.634, style = "oak", swing = -1},
    lindwurm_haus = {x = -8.294, z = -1.706, yaw = -45, w = 2.4, h = 2.66, style = "oak", swing = -1,
        rear = {x = 7.26, z = -10.25, yaw = 180, w = 1.2, h = 2.36, style = "oak", swing = -1, single = true, manual = true}},
    zweitfaden_haus = {z = -0.51, w = 2.4, h = 2.66, style = "quay", swing = 0},
    marsch_stall = {x = -1.88, z = -11.2, yaw = 90, w = 1.57, h = 2.424, style = "oak", swing = -1, manual = true},
    marsch_kelterei = {x = 5.3, z = -.15, w = 1.87, h = 2.514, style = "oak", swing = -1},
    marsch_pumpenhaus = {z = -.15, w = 2.54, h = 2.924, style = "steel", swing = -1},
    asphalt_trafohaus = {z = -.15, w = 2.4, h = 2.6, style = "steel", swing = -1},
    moewenhof_haus = require("games.linden.placements.moewenhof.doors").entrance,
    speicher_haus = require("games.linden.placements.speicher.doors").entrance,
    lichtflut_haus = require("games.linden.placements.lichtflut.doors").entrance,
    tattoo_haus_stich = {z = -0.15, w = 2.2, h = 2.54, style = "blue", swing = -1},
    tattoo_haus_mohn = {z = -0.15, w = 2.2, h = 2.54, style = "oak", swing = -1},
    friseur_haus = {z = -0.5, w = 2.4, h = 2.62, style = "steel", swing = 0},
    mode_haus_fundstueck = {w = 3, h = 2.8, style = "steel", swing = 0},
    mode_haus_wind = {w = 3, h = 2.8, style = "steel", swing = 0},
    mode_haus_seide = {w = 3, h = 2.8, style = "steel", swing = 0},
    mode_haus_havn = {w = 3, h = 2.8, style = "steel", swing = 0},
    baudi_haus_halle = {w = 5, h = 3.17, style = "steel", swing = 0,
        rear = {x = 28, z = -12, yaw = 90, w = 4, h = 3.17, style = "steel", swing = 0}},
    seehaus = {z = 4.35, w = 2.67, h = 2.66, style = "oak", swing = -1},
    shop_laden = {z = -0.31, w = 2.19, h = 2.67, style = "steel", swing = 0},
    shop_anbau = {z = -4.85, yaw = 180, w = 1.83, h = 2.28, style = "steel", swing = 0},
    waescherei_haus = {z = -0.17, w = 2.32, h = 2.56, style = "quay", swing = -1},
    autohaus_halle = {z = 0.34, w = 3.34, h = 2.91, style = "steel", swing = 0},
    krankenhaus_haus = {z = -0.31, w = 2.85, h = 2.73, style = "clinic", swing = 0},
    krankenhaus_ostfluegel = {x = 5.33, yaw = 90, w = 2.24, h = 2.53, style = "clinic", swing = 0},
    polizei_stadtwache = {w = 2.37, h = 2.55, style = "blue", swing = 1},
    polizei_landwache = {x = -1.45, w = 2.07, h = 2.4, style = "blue", swing = 1},
    polizei_miniposten = {x = -1.38, z = 0.26, w = 1.91, h = 2.38, style = "blue", swing = 1},
    motel_rezeption = {w = 1.81, h = 2.31, style = "oak", swing = -1},
    motel_zimmer = {x = -1.526, z = -0.044, w = 1.204, h = 2.288, model = "motel_tuer",
        swing = -1, single = true, manual = true},
    kneipe_haus = {z = -0.14, w = 1.97, h = 2.352, model = "kneipe_tuer", swing = -1},
    kneipe_anbau = {x = -1.477, z = -0.94, yaw = -90, w = 0.982, h = 2.352,
        model = "kneipe_tuer", swing = 1, single = true, jamb = 0.109},
    restaurant_haus = {z = 0.281, w = 2.27, h = 2.66, model = "restaurant_tuerfluegel", swing = 1,
        rear = {x = 5.45, z = -13.86, yaw = 180, w = 1.99, h = 2.51, style = "oak", swing = 1}},
}

entrances.motel_halle = entrances.motel_rezeption

for _, group in ipairs({
    require("games.linden.placements.eigenheim.doors").entrances,
    require("games.linden.placements.lotsenreihe.doors").entrances,
    require("games.linden.placements.gaengeviertel.doors").entrances,
}) do
    for id, door in pairs(group) do entrances[id] = door end
end

return entrances
