local Sliding = require("games.linden.placements.schiebetueren")

local function bar(put)
    for _, d in ipairs({4.12, 5.92}) do
        put("kneipe_tresen", -4.54, d, 90)
        put("kneipe_regal", -7.06, d, 90)
        for i, id in ipairs({"kneipe_kaigold", "kneipe_sanddorn", "kneipe_roter_priel", "kneipe_wasserglas"}) do
            for j = -1, 1 do put(id, -7.03, d+j*.256, 91+4*j, .98+(i-1)*.48) end
        end
    end
    put("kneipe_zapfanlage", -4.69, 5.01, 90, 1.056)
    put("kneipe_knabberschale", -4.65, 6.37, 0, 1.056)
    put("kneipe_windlicht", -4.68, 3.68, 0, 1.056)
    for i, d in ipairs({3.71, 5.02, 6.33}) do
        put("kneipe_barhocker", -3.58, d, -90)
        put("kneipe_bierdeckel", -4.217, d, 7*i, .81)
        put(i == 2 and "kneipe_wasserglas" or "kneipe_pils", -4.217, d, 90, .8145)
    end
    put("kneipe_stammtisch", 5.57, 4.64, 90)
    put("kneipe_polsterbank", 4.51, 4.64, 90)
    put("kneipe_polsterbank", 6.63, 4.64, -90)
    put("kneipe_windlicht", 5.57, 4.64, 0, .776)
    put("kneipe_wasserglas", 5.23, 5.22, 0, .776)
    put("kneipe_pils", 5.89, 4.29, -12, .776)
end

local function stage(put, light)
    put("asphalt_buehne", 0, 8.6)
    put("ton_mikro", -1.09, 9.16, 180, .51)
    put("ton_drums", 1, 10.91, 0, .51)
    put("krankenhaus_hocker", 1, 11.98, 0, .51)
    put("ton_gitarre", -2.29, 10.82, 17, .51)
    put("ton_amp", -2.73, 12.15, 13, .51)
    for _, side in ipairs({-1, 1}) do
        put("speicher_case", side*2.813, 9.075, 0, .51)
        put("ton_amp", side*2.813, 9.075, -side*10, 1.306)
        light(side*3.25, 12.16, 2.63, 4.52, 0xff4783, .92)
    end
    put("speicher_traverse", 0, 9.34, 0, 4.294)
    for i, colour in ipairs({0xff5d47, 0x69cdff, 0xffac55, 0x38bdee}) do
        light((i-2.5)*1.427, 9.11, 3.13, 5.3, colour, 1.51)
    end
end

local function backstage(put, light, group)
    put("asphalt_kulisse", 0, 12.8)
    Sliding.place(group, "speicher_tuer", {x = 4.95, z = -12.8, lift = .012}, 1.27)
    put("lichtflut_sofa", -3.32, 16.49)
    put("friseur_couchtisch", -3.32, 15.18)
    put("shop_wasser", -3.47, 15.19, 17, .484)
    put("lichtflut_maske", .46, 16.606)
    put("polizei_drehstuhl", .46, 15.59, 180)
    light(.45, 16.06, 1.75, 4.34, 0xffddb4, .94)
    put("ton_gitarre", -5.44, 16.37, 8)
    put("lichtflut_flightcase", -6.91, 15.89, 90)
    put("lichtflut_flightcase", -6.91, 14.37, 90)
    put("asphalt_plakate", -3.33, 17.011, 0, 2.47)
    put("asphalt_ablauf", 2.61, 12.971, 180, 1.77)
    for _, x in ipairs({-4.85, -2.94, -.88}) do put("mode_haus_haken", x, 12.972, 180, 1.61) end
    for i = 1, 4 do put("polizei_schliessfach", i*.62+2.42, 16.68) end
end

return function(put, light, group)
    put("asphalt_trafohaus", 0, 0)
    put("asphalt_trafoturm", 5.374, 2.376, 0, 4.896)
    put("asphalt_reststrom", 0, 0)
    put("asphalt_plakate", -3.07, -.043, 0, 1.643)
    put("asphalt_schaltkasten", 3.076, -.01)
    put("asphalt_plakate", 7.402, 4.664, -90, 2.32)
    put("asphalt_plakate", -7.402, 9.96, 90, 2.32)
    put("baudi_haus_loescher", 2.17, .34, 180, .29)
    put("baudi_haus_loescher", 6.564, 12.536, 0, .29)
    bar(put)
    stage(put, light)
    backstage(put, light, group)
    for _, side in ipairs({-1, 1}) do
        light(side*5.2, -.5, 2.78, 5.44, 0xff985b, 1.11, true)
        light(side*1.98, -1.72, 2.64, 5.13, 0xff4176, 1.15, true)
    end
    light(5.374, -.7, 7.56, 6.08, 0xffbe4a, 1.28, true)
    for _, p in ipairs({{-4.59, 4.22}, {-4.59, 6.78}, {5.57, 4.22}, {0, 1.66},
                        {-5.6, 11.9}, {5.46, 11.9}, {-3.29, 14.46}, {4.81, 14.46}}) do
        put("asphalt_werklicht", p[1], p[2], 0, 4.29)
        light(p[1], p[2], 3.33, 6.64, 0xffbd83, 1.02)
    end
end
