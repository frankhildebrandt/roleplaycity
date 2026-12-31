-- Leave the central lane clear from the street through the entire photo circle.
return function(put, light, group, floodlight)
    local objects = group.world
    local tyre = objects.library.asphalt_reifensitz or objects:define("asphalt_reifensitz", {})
    tyre.seats = {{z = .04}}
    put("asphalt_treff", 0, 0)
    put("asphalt_fotowand", -1.46, 23.3)
    put("ton_kamera", -3.76, 8.53, -24)
    put("ton_softbox", -4.64, 10.66, -37)
    put("ton_softbox", 4.64, 10.66, 37)
    for _, x in ipairs({-3.82, 0, 3.82}) do light(x-1.46, 21.88, 4.81, 8.5, 0xffc7ad, 1.34, true) end
    light(-7.42, 22.56, 2.45, 5.2, 0x53ffed, 1.15, true)
    light(4.5, 22.56, 2.45, 5.2, 0xff5d92, 1.15, true)
    put("asphalt_schrauberdach", 10, 10)
    put("asphalt_grube", 10, 10)
    put("asphalt_werkzeugwagen", 8.07, 15.11, 72)
    put("ganghof_werkbank", 13.72, 16.57, -90)
    put("asphalt_nusskasten", 13.50, 16.22, -90, .956)
    put("asphalt_prueflehre", 13.41, 16.56, -76, .956)
    put("asphalt_werkstattlappen", 13.54, 16.91, -107, .956)
    put("autohaus_felgendisplay", 12.63, 20.48)
    put("baudi_haus_loescher", 8.12, 20.87, 0, .34)
    for _, side in ipairs({-1, 1}) do
        for _, d in ipairs({10.5, 15.25, 19}) do
            light(10+side*2.293, d, 4.12-(d-10)*.087, 6.85, 0xcdfff3, .92, true)
        end
    end
    for _, d in ipairs({13.4, 15.79, 18.18}) do light(10, d, -.48, 2.37, 0xc5ffef, .72) end
    for _, d in ipairs({4.84, 19.65}) do
        floodlight(-16.87, d, 90, 2.1)
    end
    for _, x in ipairs({-13.29, -9.83}) do
        put("kneipe_fasstisch", x, 20.12)
        put("shop_wasser", x-.16, 20.19, 9, .776)
        put("polizei_becher", x+.23, 19.98, 21, .776)
        put("asphalt_reifensitz", x, 21.25)
        put("asphalt_reifensitz", x, 18.99, 180)
    end
end
