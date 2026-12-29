-- Centre the stairs on the missing rope section. Both coach aisles bypass the ring.
return function(put, light)
    put("asphalt_remise", 0, 0)
    put("asphalt_gleishaken", 0, .878, 0, 5.52)
    put("asphalt_ring", 0, 10)
    put("asphalt_gong", 0, 15.58)
    put("krankenhaus_hocker", -.06, 16.51)
    put("polizei_wanduhr", 0, 18.553, 0, 2.81)
    for _, side in ipairs({-1, 1}) do
        for _, d in ipairs({8.22, 11.78}) do put("bank", side*6.23, d, -side*90) end
        put("asphalt_boxsack", side*5.49, 16.41)
        for i = 0, 3 do put("polizei_schliessfach", side*(3.28+.61*i), 18.411) end
        for _, d in ipairs({6.2, 10, 13.8}) do light(side*3.18, d, 4, 7.3, 0xffe6bd, 1.18, true) end
        put("baudi_haus_loescher", side*2.35, 18.57, 0, .35)
        put("kneipe_wandlaterne", side*9.35, .986, 0, 3.08)
        light(side*9.35, .43, 3.18, 5.36, 0xffaa61, 1.12, true)
    end
end
