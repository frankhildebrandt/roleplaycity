local floor = .024

local function reception(put, light)
    put("krankenhaus_empfang", 0, -15.68, 0, floor)
    put("krankenhaus_schild_empfang", 0, -15.168, 0, .453)
    put("krankenhaus_klingel", .61, -15.4, 0, 1.107)
    put("krankenhaus_uhr", -2.191, -18.37, 0, 2.4)
    put("wald_baederplan", 2.13, -18.31, 0, 1.67)
    put("wald_akten", -.91, -15.43, -7, 1.107)
    put("wald_akten", .24, -14.72, 26, floor)
    put("wald_akten", 1.54, -15.73, 171, .829)
    put("krankenhaus_aufnahmemappe", 2.41, -16.38, 63, floor)
    put("krankenhaus_hocker", -.92, -17.32, 0, floor)
    for i = 0, 2 do put("krankenhaus_wartestuhl", 3.17+i*1.04, -12.961, 180-i*5, floor) end
    light(put("kneipe_windlicht", -1.72, -15.47, 0, 1.107), .19, 5.68, 0xffb35e, 1.16)
    light(put("krankenhaus_leuchte", 4.25, -15.85, 0, 4.136), -.61, 6, 0x9acfca, .62)
end

local function rooms(put, light)
    for _, x in ipairs({-10, -6.16}) do
        put("eigenheim_wanne", x, -17.34, 0, floor)
        put("wald_sole", x, -18.33, 0, floor)
    end
    put("krankenhaus_trennwand", -8.13, -17.08, 87, floor)
    put("krankenhaus_waschplatz", -11.39, -14.36, 90, floor)
    put("krankenhaus_hocker", -9.93, -13.27, 159, floor)
    put("krankenhaus_rollwagen", -5.51, -13.14, 197, floor)
    put("krankenhaus_schale", -5.53, -13.14, 202, .9655)
    light(put("krankenhaus_leuchte", -8.67, -15.56, 0, 4.136), -.61, 6, 0x9bbbae, .86)
    for i, x in ipairs({-2.18, 1.72}) do
        put("wald_eisenbett", x, -23.514, i == 1 and -7 or 13, floor)
        put("krankenhaus_nachttisch", x+1.22, -24.44, 0, floor)
    end
    put("krankenhaus_infusionsstaender", -3.32, -24.1, 0, floor)
    put("krankenhaus_trennwand", 4.6, -23.06, 63, floor)
    put("krankenhaus_schrank", 6.31, -24.18, -90, floor)
    put("krankenhaus_wartestuhl", 6.17, -20.34, -73, floor)
    put("wald_akten", -1.35, -22.04, 35, floor)
    light(put("kneipe_windlicht", -.96, -24.43, 0, .821), .19, 6.4, 0xffac5b, 1.08)
    put("krankenhaus_rollwagen", -9.05, -22.88, 52, floor)
    put("krankenhaus_waschplatz", -11.36, -23.15, 90, floor)
    put("krankenhaus_schrank", -6.15, -24.53, -3, floor)
    put("wald_akten", -7.46, -21.11, -32, floor)
    put("wald_farn", -10.14, -20.42, 0, floor, 1.3)
    put("wald_efeu", -10.29, -18.72, 180, floor, 1.34)
    put("wald_ranken", -8.07, -19.03, 0, 4.293)
end

local function garden(put, light)
    put("wald_wintergarten", 12, -9)
    put("inselgut_bank", 15.981, -14.525, -90, floor)
    put("inselgut_bank", 11.124, -19.925, 0, floor)
    put("krankenhaus_tisch", 15.87, -16.31, 0, floor)
    put("krankenhaus_zeitschrift", 15.812, -16.46, 22, .56)
    light(put("kneipe_windlicht", 15.84, -16.09, 0, .56), .21, 5.75, 0xffa45d, 1.31)
    light(put("kneipe_windlicht", 9.84, -19.85, 0, floor), .21, 4.6, 0xff9543, 1)
    for _, p in ipairs({{7.28,-8.84}, {9.39,-8.808,0,.91}, {14.42,-8.841}, {16.897,-8.811},
                        {9.124,-20.71}, {14.995,-20.69}, {7.254,-12.67,90}, {16.77,-17.85,-90}}) do
        put("wald_efeu", p[1], p[2], p[3], 0, p[4] or 1.132)
    end
    for _, p in ipairs({{8.742,-8.971}, {15.27,-8.973}, {11.85,-20.99}, {16.92,-11.93,-90},
                        {14.836,-14.2,0,5.55}, {8.679,-16.619,0,5.31}}) do
        put("wald_ranken", p[1], p[2], p[3], p[4] or 3.431)
    end
    for i, p in ipairs({{8,-10.51}, {9.805,-10.14}, {14.55,-10.63}, {16.17,-12.021}, {16,-18.48},
                        {14.87,-19.35}, {8.76,-19.866}, {7.988,-18.283}, {8.78,-8.26}, {16.08,-7.77}}) do
        put("wald_farn", p[1], p[2], i*37, 0, 1.26)
    end
end

return function(put, light)
    put("wald_kurklinik", 0, -12)
    put("wald_badehaus", 0, -12)
    put("wald_efeu", -2.48, -8.699, 0, 0, 1.197)
    put("wald_efeu", -11.832, -11.65, 0, 0, 1.492)
    put("wald_efeu", -6.24, -11.598, 0, 0, 1.35)
    put("wald_farn", -11.38, -10.78, 0, 0, 1.68)
    put("wald_farn", 5.78, -10.76, 33, 0, 1.48)
    put("wald_ranken", -7.97, -11.55, 0, 4.468)
    light(put("kneipe_wandlaterne", 2.46, -8.77, 0, 2.617), .06, 5.5, 0xffb474, .88, .41, true)
    reception(put, light)
    rooms(put, light)
    garden(put, light)
end
