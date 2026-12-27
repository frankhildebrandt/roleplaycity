-- The counter is offset from the sightline between the entrance and the rear lounge.
local function reception(put)
    put("friseur_empfang", 3.55, -3.05)
    put("restaurant_klingel", 2.45, -2.82, 0, 1.04)
    put("speicher_dispo", 2.99, -3.04, 165, 1.04)
    put("speicher_laptop", 3.73, -3.1, 180, 1.04)
    put("polizei_becher", 4.39, -3.21, 174, 1.04)
    put("polizei_drehstuhl", 3.74, -4.04)
    put("speicher_tagesplan", 5.974, -3.09, -90, 1.36)
    put("krankenhaus_uhr", 5.974, -1.47, -90, 2.22)
    put("krankenhaus_gruenpflanze", 5.31, -.96)
    put("kneipe_polsterbank", -2.54, -2.69, 90)
    put("speicher_platten", -2.974, -2.69, 90, 1.39)
    put("friseur_couchtisch", -1.35, -3.44)
    put("krankenhaus_zeitschrift", -1.42, -3.52, 16, .484)
    put("kneipe_wasserglas", -1.17, -3.37, 0, .484)
    put("krankenhaus_gruenpflanze", -2.29, -.95)
    put("mode_haus_haken", -2.974, -4.67, 90, 1.62)
end

-- Leave space on both sides of each visitor for the operator to get around the desk.
local function office(put, x, management)
    put("polizei_schreibtisch", x, -2.44, 180)
    put("polizei_drehstuhl", x, -1.47, 180)
    put("polizei_stuhl", x, -3.44)
    put("speicher_laptop", x+.08, -2.47, 0, .761)
    put("polizei_schreibtischlampe", x+.73, -2.17, 211, .761)
    put("polizei_becher", x-.34, -2.63, 180, .761)
    put("speicher_dispo", x-.64, -2.38, 17, .761)
    put("polizei_regal", x-2.04, -2.46, 90)
    for row = 0, 3 do
        for i = 0, 4 do
            put("polizei_ordner", x-2.024, -2.13-i*.102, 90, .19+row*.42)
        end
    end
    put("krankenhaus_gruenpflanze", x+1.53, -.97)
    if management then
        put("kneipe_kuestenbild", x+2.17, -2.67, -90, 1.87)
    else
        put("speicher_tagesplan", x+2.17, -2.67, -90, 1.34)
    end
end

local function washroom(put, x)
    put("polizei_wc", x+.74, -.72, 180, .004)
    put("polizei_papierhalter", x+1.424, -.98, -90, .66)
    put("polizei_waschbecken", x-1.142, -2.14, 90, .004)
    put("polizei_spiegel", x-1.425, -2.14, 90, 1.18)
    put("krankenhaus_spender", x-1.425, -2.76, 90, 1.45)
    put("autohaus_treteimer", x-1.12, -3.12, 0, .004)
    put("mode_haus_haken", x+1.424, -3.63, -90, 1.62)
end

local function lounge(put)
    put("kneipe_polsterbank", -2.74, -19.53, 90)
    put("speicher_platten", -3.173, -19.5, 90, 1.54)
    put("friseur_couchtisch", -1.33, -19.53)
    put("polizei_becher", -1.48, -19.36, 90, .484)
    put("krankenhaus_zeitschrift", -1.27, -19.67, -19, .484)
    put("polizei_kuechenblock", 1.19, -20.91)
    put("polizei_kuechenblock", 2.392, -20.91)
    put("polizei_kaffeeautomat", 1.19, -20.92, 0, .916)
    put("polizei_becher", 1.19, -20.732, 0, .997)
    put("polizei_spuele", 2.392, -20.91, 0, .916)
    put("polizei_kuehlschrank", 2.76, -18.64, -90)
    put("kneipe_rettungsring", .04, -21.274, 0, 2.01)
end

return function(put)
    reception(put)
    office(put, -10, true)
    office(put, -5.4)
    washroom(put, 7.65)
    washroom(put, 10.75)
    lounge(put)
    for _, sign in ipairs({-1, 1}) do
        put("kneipe_rettungsring", sign*12.296, -6.84, -90*sign, 1.86)
    end
end
