local Production = {}

-- Face the engineer towards the live room, with the isolation booth just to their right.
function Production.control(place)
    place("ton_regie", -8.75, -12.06)
    place("polizei_drehstuhl", -8.75, -10.98, 180)
    place("ton_rack", -10.41, -12.02, 12)
    place("ton_rack", -7.09, -12.02, -12)
    place("lichtflut_sofa", -10.27, -8.43, 180)
    place("ton_mikro", -3.19, -12.31)
    for _, x in ipairs({-4.01, -2.74}) do place("lichtflut_absorber", x, -10.305, 180, .58) end
    place("lichtflut_absorber", -1.504, -12.898, -90, .58)
    for i = 0, 2 do
        place("lichtflut_absorber", -12.694, -8.95-i*1.56, 90, .5)
        place("lichtflut_absorber", -11.62+i*1.46, -7.805, 180, .91)
    end
end

function Production.live(place)
    place("lichtflut_teppich", -9, -19.86)
    place("ton_drums", -9, -19.67, 180, .008)
    place("krankenhaus_hocker", -9, -20.74, 0, .008)
    place("ton_keys", -11.97, -16.96, 90)
    place("krankenhaus_hocker", -11.1, -16.96, -90)
    place("ton_mikro", -7.87, -16.77, 180)
    place("ton_mikro", -5.33, -17.86, 155)
    for i = 0, 1 do
        place("ton_amp", -6.23+i*1.63, -21.86)
        place("ton_gitarre", -5.55+i*1.63, -21.76, 8)
    end
    place("lichtflut_sofa", -2.13, -19.45, -90)
    for i = 0, 6 do place("lichtflut_absorber", -11.66+i*1.512, -22.496, 0, .54) end
    for i = 0, 4 do place("lichtflut_absorber", -12.695, -15.23-i*1.533, 90, .29) end
    for i = 0, 2 do place("lichtflut_absorber", -1.505, -17.97-i*1.503, -90, .98) end
end

function Production.mix(place)
    place("ton_mix", 10.6, -12.56)
    place("polizei_drehstuhl", 10.6, -11.56, 180)
    place("ton_rack", 9.17, -12.49, 8)
    place("lichtflut_sofa", 12.11, -9.51, -90)
    for i = 0, 2 do
        place("lichtflut_absorber", 9.29+i*1.305, -13.845, 0, .54)
        place("lichtflut_absorber", 8.505, -9.15-i*1.61, 90, .52)
    end
    place("lichtflut_absorber", 12.695, -12.16, -90, .56)
end

function Production.store(place)
    for i = 0, 2 do
        place("lichtflut_flightcase", 7.78, -8.74-i*1.21, -90)
        place("lichtflut_flightcase", 7.78, -8.74-i*1.21, -90, .754)
    end
    place("ton_rack", 5.32, -13.37)
    place("ton_rack", 6.04, -13.37)
    place("ton_gitarre", 5.15, -11.84, 90)
    place("ton_amp", 5.13, -10.94, 90)
    place("ton_softbox", 7.62, -13.11, 22)
end

function Production.video(place, light)
    place("lichtflut_hohlkehle", 7.26, -22.36)
    place("ton_kamera", 7.26, -16.68)
    for _, side in ipairs({-1, 1}) do
        local box = place("ton_softbox", 7.26+side*2.83, -17.68, side*39)
        light(box, 1.68, -.52, 5.12, 0xfff9ec, .48)
    end
    place("polizei_schreibtisch", 1.99, -19.38, 90)
    place("polizei_drehstuhl", 2.95, -19.38, -90)
    place("polizei_notebook", 2.04, -19.38, 90, .761)
    place("polizei_formular", 1.92, -19.9, 84, .761)
    place("lichtflut_flightcase", 11.6, -14.62)
    place("lichtflut_flightcase", 10.39, -14.62)
end

return Production
