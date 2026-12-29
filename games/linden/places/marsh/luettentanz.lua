local function music(site)
    site:put("marsch_tanzdiele", 0, -10)
    site:put("marsch_buehne", 0, -20.64)
    site:put("marsch_luettentanz", 0, -16.893, 0, 2.37)
    site:put("ton_drums", 0, -22.49, 0, .034)
    site:put("ton_keys", -3.286, -20.16, 26, .034)
    site:put("ton_gitarre", 2.312, -20.41, -21, .034)
    site:put("ton_mikro", .65, -18.866, 0, .034)
    for _, sign in ipairs({-1, 1}) do
        site:put("ton_amp", sign*4.116, -18.121, -sign*19, .034)
        site:pendant(sign*3.07, -17.39, 3.51, sign == 1 and 0xffb792 or 0x9fe5ff)
        local lamps = site:put("mode_haus_strahler", sign*2, -23.57, 0, 3.424)
        site:light(lamps, -.27, .71, 5.2, sign == 1 and 0xffaa74 or 0x8bcfff, 1.65)
    end
    for _, z in ipairs({-4.92, -15.08}) do
        for _, x in ipairs({-6, 6}) do
            local pole = site:put("marsch_festmast", x, z)
            site:light(pole, 3.74, 0, 7.7, 0xffbd73, .78, true)
        end
        local row = site:put("ganghof_lichterkette", 0, z, 0, 4.01, 2)
        site:light(row, -1.12, 0, 6.32, 0xffdb94, .71, true)
    end
    for _, x in ipairs({-6, 6}) do site:put("kneipe_wimpelkette", x, -10, 90, 3.79, 2.027) end
end

local function stalls(site)
    for i, sign in ipairs({"wurf", "waffeln", "schank"}) do
        local z = 2.48 - i*6.79
        site:put("marsch_bude", -11.7, z, 90)
        site:put("marsch_" .. sign, -10.02, z, 90, 2.19)
        site:pendant(-11.752, z, 3.128)
        if i == 1 then
            site:put("marsch_dosen", -10.64, z+.354, 90, 1.036)
        elseif i == 2 then
            site:put("marsch_eisen", -10.64, z+.693, 90, 1.036)
            site:put("shop_konfituere", -10.64, z-.124, 90, 1.036)
            site:put("shop_papiertuete", -10.64, z-.724, 95, 1.036)
        else
            site:put("marsch_fass", -12.092, z+1.216, 90, .024)
            for k = 0, 4 do
                site:put("restaurant_glas", -10.55, z+.45-k*.214, 90, 1.036)
            end
        end
    end
end

local function tables(site)
    for _, z in ipairs({-5.62, -12.49, -19.36}) do
        site:put("restaurant_tisch", 11.23, z)
        local candle = site:put("kneipe_windlicht", 11.23, z, 0, .771)
        site:light(candle, .227, 0, 2.69, 0xffbf79, .61)
        for _, sign in ipairs({-1, 1}) do
            for _, x in ipairs({10.77, 11.69}) do
                site:put("restaurant_stuhl", x, z - sign*.984, sign == 1 and 0 or 180)
                site:put("restaurant_glas", x, z - sign*.248, 0, .771)
            end
        end
        site:put("ganghof_hofbaum", 14.457, z, z*23)
    end
end

return function(site)
    music(site)
    stalls(site)
    tables(site)
end
