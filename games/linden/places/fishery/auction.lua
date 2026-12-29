return function(put, light)
    put("fishery_halle")
    put("fishery_losflut", 0, .05, 0, 4.86)
    put("baudi_hof_transportwagen", -5.84, 1.55, -65)
    put("fishery_fangkiste", -5.74, 1.505, 25, .322, .82)
    put("fishery_fangkiste", -4.13, 1.11, 6)
    put("fishery_los", 0, -14.371, 0, 3.42)
    put("fishery_waage", 0, -11.65, 0, .017)
    put("fishery_fangkiste", 0, -11.494, 0, .7455)
    put("restaurant_arbeitstisch", 2.45, -11.8, 0, .017)
    put("restaurant_klingel", 2.07, -11.54, 0, .937)
    put("kneipe_reservierungsbuch", 2.61, -11.63, 168, .937)
    for side = -1, 1, 2 do
        for row = 1, 3 do
            put("fishery_rang", side * (1 + 2 * row), -6, -side * 90)
            put("fishery_fangkiste", side * (3.3 + 1.49 * row), -12.64, row * 3, .017)
        end
        light(put("kneipe_wandlaterne", side * 3.71, .18, 0, 2.77), .03, .57, 5, 0xffc882, .85)
        for _, z in ipairs({-6, -11}) do
            local lamp = put("kneipe_haengelampe", side * 2.83, z, 0, 5.31)
            light(lamp, -.96, 0, 7.1, 0xffdfae, .88)
        end
    end
    return 19.2, 14.62
end
