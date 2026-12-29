-- Each short bench is tangent to its row. The open centre aisle runs all the way to the stage.
local function row(put, radius, count, start, spacing)
    for i = 0, count-1 do
        for side = -1, 1, 2 do
            local angle = side*(start+i*spacing)
            local a = math.rad(angle)
            put("wald_rangbank", radius*math.sin(a), -20+radius*math.cos(a), 180+angle)
        end
    end
end

return function(put, light)
    row(put, 6, 3, 22, 24)
    row(put, 9, 5, 15, 14.8)
    row(put, 12, 6, 11, 11.25)
    put("wald_spielplan", -2.57, -3.48, 19)
    put("wald_buehne", 0, -20)
    put("wald_leuchtfeuer", 0, -25.09, 0, .024)
    put("ton_mikro", 2.95, -21.63, 172, .024)
    put("lichtflut_flightcase", -3.94, -26.92, 0, .024)
    put("motel_koffer", -3.95, -26.92, -7, .778)
    put("krankenhaus_hocker", 3.68, -26.97, -90, .024)
    for side = -1, 1, 2 do
        light(put("ganghof_lichterkette", side*2.98, -19.46, 0, 5.5), -.49, 4.65, 0xffca80, .71, .07, true)
        light(put("kneipe_wandlaterne", side*7.23, -19.954, 0, 2.47), .06, 5.7, 0xffc15e, 1, .47, true)
        light(put("kneipe_wandlaterne", side*2.72, -27.37, 0, 2.32), .09, 4.85, 0xffbc7b, .76, .47)
        for i = 1, 2 do
            local fixture = put("wald_rampe", side*(1.97*i+.29), -20.48, 180, .024)
            light(fixture, .46, 6, i == 1 and 0xffcb93 or 0xb9caff, 1.15, .41)
        end
        put("wald_efeu", side*7.49, -20.26, side*57, 0, 1.28)
        put("wald_blumen", side*7.9, -19.38)
        put("wald_blumen", side*9.41, -19.73, side*23)
    end
end
