-- Separate the operator's chair from the console so it can be approached from either side.
local function control(put)
    put("ton_regie", -5, -12.56, 0, .0114)
    put("polizei_drehstuhl", -5, -11.47, 180, .0114)
    put("ton_rack", -7.66, -13.1, 8)
    put("ton_rack", -2.28, -13.1, -8)
    put("kneipe_polsterbank", -6.12, -8.76, 180)
    put("speicher_platten", -6.12, -8.326, 180, 1.48)
    put("speicher_teppich", -5, -11.89, 0, 0, 1.14)
    put("speicher_absorber", -1.576, -10.93, -90, .71)
    -- Centre the frame between the corridor wall at 8.32 m and the booth sill at 9.40 m.
    put("speicher_absorber", -8.324, -8.86, 90, .71, .86)
end

local function booth(put)
    put("speicher_teppich", -10.43, -11.31, 90)
    put("ton_mikro", -10.17, -11.29, -90, .01)
    put("krankenhaus_hocker", -11.73, -8.97, 180)
    put("speicher_absorber", -9.22, -8.327, 180, .63, .93)
    for _, z in ipairs({-9.46, -11.05, -12.64}) do
        put("speicher_absorber", -12.295, z, 90, .66)
    end
end

local function mixing(put)
    put("ton_mix", 4.64, -12.44)
    put("polizei_drehstuhl", 4.64, -11.42, 180)
    put("ton_rack", 7.02, -13.09, -8)
    put("ton_gitarre", 2.1, -13.24, 13)
    put("speicher_diffusor", 4.64, -13.773, 0, 1.57)
    put("kneipe_polsterbank", 6.03, -8.76, 180)
    put("speicher_platten", 6.03, -8.326, 180, 1.46)
    for _, z in ipairs({-10.12, -11.95}) do
        put("speicher_absorber", 1.576, z, 90, .67)
        put("speicher_absorber", 7.674, z, -90, .67)
    end
end

local function storage(put)
    for _, z in ipairs({-9.49, -10.87, -12.25}) do
        put("speicher_case", 11.87, z, -90)
    end
    put("ton_rack", 8.53, -12.97, 8)
    put("baudi_haus_kartons", 10.27, -13.2)
    put("speicher_case", 8.37, -11.25, 90)
    put("ton_amp", 8.37, -11.25, 90, .796)
    put("ton_gitarre", 8.49, -10.07, 65)
    put("mode_haus_haken", 12.295, -10.79, -90, 1.76)
end

-- Performers face the windows in the shared wall with control and the isolation booth.
local function live(put)
    put("speicher_teppich", -7.98, -19.4, 0, 0, 1.23)
    put("ton_drums", -7.98, -19.42, 180, .0123)
    put("krankenhaus_hocker", -7.98, -20.44, 0, .0123)
    put("ton_keys", -10.36, -16.88, -127)
    put("krankenhaus_hocker", -11.04, -17.39, 53)
    put("ton_mikro", -6.76, -17.24, 180)
    put("ton_amp", -11.68, -18.76, 65)
    put("ton_amp", -4.04, -19.12, -64)
    put("ton_gitarre", -10.65, -20.65, 16)
    put("ton_gitarre", -4.8, -20.65, -23)
    put("speicher_diffusor", -7.99, -21.274, 0, 1.44)
    for _, x in ipairs({-11.38, -9.97, -6.01, -4.61}) do
        put("speicher_absorber", x, -21.274, 0, .71)
    end
    for _, z in ipairs({-15.15, -16.82, -18.49, -20.16}) do
        put("speicher_absorber", -12.295, z, 90, .73)
    end
    put("speicher_absorber", -3.426, -18.96, -90, .73)
end

local function film(put)
    put("speicher_hohlkehle", 8.57, -21.17)
    put("ton_kamera", 8.57, -15.68)
    put("ton_softbox", 6.22, -17.08, -39)
    put("ton_softbox", 10.92, -17.08, 39)
    put("polizei_schreibtisch", 4.54, -19.66)
    put("speicher_monitor", 4.56, -19.86, 0, .761)
    put("krankenhaus_tastatur", 4.56, -19.52, 0, .761)
    put("speicher_klappe", 5.18, -19.72, -21, .761)
    put("polizei_drehstuhl", 4.54, -18.68, 180)
    put("speicher_case", 11.68, -15.19, -90)
    put("speicher_tagesplan", 4.34, -14.026, 180, 1.28)
end

return function(put)
    control(put)
    booth(put)
    mixing(put)
    storage(put)
    live(put)
    film(put)
end
