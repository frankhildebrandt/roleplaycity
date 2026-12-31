local function collection(put)
    put("waescherei_theke", -3.27, -3.14)
    put("restaurant_klingel", -4.69, -2.91, 0, 1.04)
    put("waescherei_fundsocke", -4.24, -2.97, -21, 1.04)
    put("waescherei_kasse", -3.64, -3.25, 0, 1.04)
    put("shop_kartenleser", -3.56, -2.893, -10, 1.04)
    put("waescherei_paket", -2.37, -3.01, 8, 1.04)
    put("motel_waeschestapel", -1.78, -3.22, -9, 1.04)
    put("waescherei_fachregal", -3.55, -5.93)
    for row = 0, 3 do
        for col = -1, 1 do
            local slot = (row + col) % 4
            if slot ~= 0 then
                local id = slot == 1 and "friseur_tuecher" or "motel_waeschestapel"
                put(id, -3.55 + col*.54, -5.89, 0, .176 + row*.48)
            end
        end
    end
end

local function shop(put)
    collection(put)
    put("shop_fussmatte", 0, -.92)
    put("kneipe_polsterbank", -7.01, -2.05, 90)
    put("krankenhaus_gruenpflanze", -6.79, -.71).fixed = true
    put("krankenhaus_uhr", -7.395, -3.57, 90, 2.26)
    put("waescherei_tafel", 1.724, -5.379, -90, .992)
end

local function office(put)
    put("polizei_schreibtisch", -5.32, -9.19)
    put("polizei_drehstuhl", -5.32, -10.21)
    put("polizei_stuhl", -5.62, -8.13, 180)
    put("speicher_laptop", -5.32, -9.2, 180, .761)
    put("polizei_becher", -4.95, -9.4, -10, .761)
    put("polizei_akten", -4.65, -9.16, -12, .761)
    put("polizei_schreibtischlampe", -6.02, -8.96, 142, .761)
    put("polizei_regal", -3.49, -8.59, -90)
    for row = 0, 3 do
        local y = .19 + .42*row
        for i = 0, 4+row do
            put("polizei_ordner", -3.51, -9.12 + i*.102, -90, y)
        end
        if row < 3 then put("polizei_akten", -3.5, -8.18, -90, y) end
    end
    put("shop_pinnwand", -3.275, -10.23, -90, 1.22)
    put("krankenhaus_gruenpflanze", -6.81, -10.66).fixed = true
end

local function toilet(put)
    put("polizei_wc", -2.28, -10.89)
    put("polizei_papierhalter", -3.01, -10.62, 90, .66)
    put("polizei_waschbecken", -.806, -9.06, -90)
    put("polizei_spiegel", -.552, -9.06, -90, 1.18)
    put("krankenhaus_spender", -.551, -8.45, -90, 1.45)
    put("autohaus_treteimer", -.77, -9.96)
    put("motel_handtuchhalter", -.552, -7.75, -90, 1.42)
    put("mode_haus_haken", -3.025, -7.74, 90, 1.62)
end

return function(put)
    shop(put)
    office(put)
    toilet(put)
end
