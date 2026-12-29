-- Guests can collect a jar from outside or follow a keeper past the sales counter to the drum.
return function(put, light)
    put("wald_imkerei", 0, -10)
    put("wald_wabengold", 0, -9.783, 0, 4.12)
    put("wald_kasse", -4.18, -10.06, 164, 1.052)
    put("wald_honig", -3.27, -9.7, -4, 1.052)
    put("wald_honig", -2.29, -9.73, 4, 1.052)
    put("shop_hocker", -4.04, -11.85, 32, .024)
    put("inselgut_bank_weiss", -3.64, -16.78, 0, .024)
    put("inselgut_bank_weiss", 3.26, -8.97)
    put("restaurant_arbeitstisch", -4.5, -14.04, 90, .024)
    put("wald_wabe", -4.62, -14.01, 82, .944)
    put("wald_honig", -4.27, -14.03, 90, .944)
    put("wald_schleuder", 3.12, -14.91, -15, .024)
    put("restaurant_arbeitstisch", 2.45, -16.853, 0, .024)
    put("restaurant_spuele", 3.651, -16.853, 0, .024)
    put("wald_wabe", 2.46, -16.82, -5, .944)
    put("wald_wabe", 2.44, -16.55, 4, .944)
    put("krankenhaus_hocker", 4.51, -11.09, -90, .024)
    for i, x in ipairs({-2.6, -.28, 3.18}) do
        light(put("motel_pendelleuchte", x, i == 1 and -11.87 or -13.6, 0, 3.21), -.84, 5.2, 0xffe6aa, .89)
    end
    for _, x in ipairs({-5.095, 5.095}) do
        light(put("kneipe_wandlaterne", x, -9.86, 0, 2.19), .065, 5.65, 0xffc478, .94, .42, true)
    end
    for side = -1, 1, 2 do
        for i = 1, 4 do
            local x, z = side*(8.4+1.79*(i%2)), -2.4-3.68*(i-1)
            put(i%2 == 0 and "wald_stock_blau" or "wald_stock_gelb", x, z, -side*22)
            put("wald_blumen", x+side*.96, z+.6, -side*57)
        end
        put("wald_blumen", side*6.27, -9.71, side*15)
        put("wald_blumen", side*6.32, -11.42, side*84)
    end
end
