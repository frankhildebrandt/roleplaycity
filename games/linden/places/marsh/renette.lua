local function grove(site)
    for row = 0, 3 do
        for line = 0, 2 do
            local x, z = -11.4 - line*6.28, -2.25 - row*6.74
            local turn = line*77 + row*41
            site:put("eigenheim_apfelbaum", x, z, turn, 0, .91 + (turn%7)*.025)
        end
    end
    site:put("inselgut_bank_weiss", -17.58, -7.51)
    site:put("eigenheim_bollerwagen", -10.21, -6.33, -29)
    site:put("marsch_lesekiste", -16, -3.64, 13)
    site:put("marsch_lesekiste", -14.26, -3.93, -7)
    site:put("marsch_lesekiste", -22.2, -14.1, 40)
end

local function shop(site)
    site:put("marsch_laden", 7.1, -8.939, 0, 2.674)
    site:put("shop_kassenmodul", 7.3, -14.38, 0, .024)
    site:put("shop_papiertuete", 8.15, -14.33, 12, .954)
    site:put("shop_obstkiste", 6.63, -14.37, 0, .954)
    for i = 0, 3 do
        site:put("shop_apfel", 6.43 + i*.12, -14.26, 42*i, .98)
        site:put("shop_birne", 6.43 + i*.12, -14.44, 49*i, .98)
    end
    for i = 0, 2 do
        site:put("shop_apfelsaft", 7.12 + i*.149, -14.37, 8*i, .954)
        site:put("shop_konfituere", 7.39 + i*.146, -14.14, 14*i, .954)
    end
    for i = 0, 1 do
        local x = 5.55 + i*3.23
        site:put("shop_regalfeld", x, -17.65, 0, .024)
        for level = 0, 3 do
            local id = (level+i)%2 == 0 and "shop_apfelsaft" or "shop_konfituere"
            for j = -2, 2 do site:put(id, x+j*.202, -17.55, j*3, .224+level*.34) end
        end
    end
    site:put("ganghof_rosen", 5.16, -8.36)
    site:put("ganghof_rosen", 9.02, -8.36)
    site:pendant(7.21, -12.06, 3.62)
    site:pendant(7.21, -16.12, 3.62)
end

return function(site)
    site:put("marsch_kelterei", 1.8, -9)
    site:put("marsch_renette", -1.34, -8.873, 0, 3.92)
    site:put("marsch_presse", -.31, -15.26, 0, .024)
    for i = 0, 2 do site:put("marsch_fass", -5.56, -11.94-i*1.52, 90, .024) end
    site:put("marsch_lesekiste", 2.99, -10.84, -8, .024)
    site:put("marsch_lesekiste", 2.56, -16.97, 7, .024)
    site:put("ganghof_werkbank", -3.51, -17.41, 0, .024)
    site:put("marsch_lesekiste", -4.39, -7.54, 7)
    site:put("marsch_lesekiste", -2.99, -7.26, -10)
    site:put("inselgut_bank", -7.14, -4.62, 66)
    site:put("inselgut_bank", 5.24, -4.44, -55)
    site:put("kneipe_fasstisch", 4.64, -2.38)
    site:put("shop_apfelsaft", 4.59, -2.37, -24, .776)
    site:put("restaurant_glas", 4.87, -2.28, 0, .776)
    grove(site)
    shop(site)
    site:lantern(-2.28, -8.94, 0)
    site:lantern(3.88, -8.86, 0)
    for _, x in ipairs({-3.59, 1.39}) do site:pendant(x, -13.27, 3.62) end
end
