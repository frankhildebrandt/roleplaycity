return function(put, light)
    put("fishery_wache")
    put("fishery_westgrund", 0, .01, 0, 4.93)
    put("fishery_slip", 0, -10)
    put("fishery_uebungsboot", 0, -17.31)
    put("fishery_westen", -4.675, -6.71, 90, .02)
    put("ganghof_seekarte", 4.674, -4.01, -90, 1.22)
    put("ganghof_ruder", 4.31, -7.47, -90, .02)
    put("bank", 4.14, -3.48, -90, .02)
    put("bank", -4.14, -2.91, 90, .02)
    for side = -1, 1, 2 do
        put("kneipe_rettungsring", side * 4.08, .01, 0, 1.79)
        light(put("kneipe_wandlaterne", side * 4.08, .01, 0, 3.13), .04, .62, 5, 0xffc882, .88, true)
        light(put("kneipe_haengelampe", side * 2.26, -6.33, 0, 5.42), -.98, 0, 7.3, 0xffefd3, 1.05)
        light(put("kneipe_wandlaterne", side * 4.08, -9.81, 180, 3.18), .04, .62, 6, 0xffbc68, 1, true)
    end
    return 19, 34
end
