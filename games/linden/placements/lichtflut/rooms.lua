local Rooms = {}

function Rooms.reception(place)
    place("lichtflut_empfang", -2.22, -2.48)
    place("polizei_drehstuhl", -2.22, -3.48)
    place("polizei_notebook", -2.22, -2.58, 180, 1.04)
    place("restaurant_klingel", -1.51, -2.34, 0, 1.04)
    place("polizei_formular", -2.95, -2.46, 11, 1.04)
    place("lichtflut_wegweiser", -4.047, -2.93, 90, .91)
    place("lichtflut_sofa", 3.49, -2.37, -90)
    place("friseur_couchtisch", 1.94, -2.37)
    place("krankenhaus_zeitschrift", 1.95, -2.41, -21, .484)
    place("krankenhaus_gruenpflanze", 3.42, -4.23)
    place("krankenhaus_gruenpflanze", -3.47, -.98)
end

function Rooms.office(place, x)
    place("polizei_schreibtisch", x, -2.36)
    place("polizei_drehstuhl", x, -1.41, 180)
    place("polizei_stuhl", x, -3.33)
    place("polizei_notebook", x, -2.25, 0, .761)
    place("polizei_becher", x+.41, -2.18, 19, .761)
    place("polizei_akten", x-.65, -2.42, 8, .761)
    place("polizei_formular", x+.62, -2.53, -8, .761)
    place("krankenhaus_gruenpflanze", x+1.44, -1.04)
    place("polizei_regal", x-1.67, -3.99, 90)
    for i = 0, 3 do
        place("polizei_akten", x-1.66, -4.28, 90, .19+i*.42)
        for j = 0, 2 do
            place("polizei_ordner", x-1.66, -3.63-.1*j, 90, .19+i*.42)
        end
    end
end

function Rooms.lounge(place)
    place("lichtflut_maske", 4.7, -2.28, 90)
    place("polizei_drehstuhl", 5.61, -2.28, -90)
    place("lichtflut_sofa", 10.1, -4.37)
    place("lichtflut_sofa", 10.1, -.96, 180)
    place("lichtflut_teppich", 10.1, -2.66)
    place("friseur_couchtisch", 10.1, -2.66, 0, .008)
    place("krankenhaus_zeitschrift", 10.14, -2.73, 33, .492)
    place("polizei_becher", 9.91, -2.5, 29, .492)
    place("krankenhaus_gruenpflanze", 12.06, -4.26)
    place("krankenhaus_gruenpflanze", 7.24, -1.02)
end

function Rooms.kitchen(place)
    place("polizei_kuehlschrank", -4.16, -9.57)
    place("polizei_kuechenblock", -3.15, -9.62)
    place("polizei_kuechenblock", -1.948, -9.62)
    place("polizei_spuele", -1.948, -9.61, 0, .916)
    place("polizei_kaffeeautomat", -3.34, -9.64, 0, .916)
    place("polizei_becher", -3.34, -9.452, 0, .997)
    place("polizei_becher", -2.87, -9.59, 23, .916)
end

function Rooms.wc(place, z, back)
    place("polizei_wc", 4.07, z-1.31, -90)
    place("polizei_papierhalter", 3.79, back+.004, 0, .64)
    place("polizei_waschbecken", 4.19, z, -90)
    place("polizei_spiegel", 4.496, z, -90, 1.18)
    place("krankenhaus_spender", 4.496, z-.54, -90, 1.39)
end

return Rooms
