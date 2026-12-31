-- The boards of a bundle end 1.1155 m above its base. The skids of a second one stand on them, beside the straps.
local bundle = 1.37
local stacked = 1.1155 * bundle

-- Two exits on the yellow centre lane. Cut boards leave on the opposite side to the log stacks.
return function(put, light)
    put("wald_halle", 0, -12)
    put("wald_saegewerk", 0, -11.64, 0, 5.3)
    put("wald_abscheider", -11.2, -22)
    put("wald_gatter", 3.2, -20, 0, .024)
    put("ganghof_werkbank", -6.05, -18.3, 90, .024)
    put("baudi_haus_hubwagen", -3.64, -16.3, -15, .024)
    put("baudi_haus_loescher", 4.12, -12.13, 180, .024)
    for i, z in ipairs({-8.5, -16.2, -23.9}) do
        put("wald_rundholz", 10.1, z)
        put("wald_rundholz", 13.5, z-.48, i%2*180)
        put("baudi_haus_holzpaket", -10.8, -8.5-i*1.3, 0, 0, bundle)
    end
    put("baudi_haus_holzpaket", -10.8, -12.4, 0, stacked, bundle)
    put("baudi_haus_saecke", -8.58, -14.8)
    put("baudi_haus_saecke", -8.5, -15.75)
    put("bank", -5.05, -11.3)
    put("bank", -6.25, -24.8, 90, .024)
    put("kneipe_fasstisch", -4.4, -24.8, 0, .024)
    put("baudi_haus_lieferschein", -4.4, -24.8, -60, .8)
    put("krankenhaus_becher", -4.2, -24.56, 12, .8)
    for side = -1, 1, 2 do
        for _, z in ipairs({-16, -24}) do
            light(put("baudi_haus_lichtband", side*2.88, z, 0, 4.25), -.12, 6.8, 0xffe6bb, .94)
        end
        light(put("kneipe_wandlaterne", side*3.54, -11.75, 0, 3.38), 0, 6, 0xffb264, 1.16, .64, true)
    end
end
