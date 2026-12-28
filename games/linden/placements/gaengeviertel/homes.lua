local Homes = {}

local function bed(put, light, x, z, double)
    put(double and "motel_doppelbett" or "motel_einzelbett", x, z)
    for _, offset in ipairs(double and {-.43, .43} or {0}) do
        put("motel_kissen", x+offset, z-.625, 0, .585)
        put("motel_zierkissen", x+offset, z-.625, 0, .585)
    end
    for _, offset in ipairs(double and {-1.35, 1.35} or {-1.05}) do
        put("motel_nachttisch", x+offset, z-.712)
        local lamp = put("motel_tischlampe", x+offset, z-.732, 0, .57)
        light(lamp, .348, .246, 2.4, 0xffc886, .49)
    end
end

function Homes.basin(put, wall, z)
    put("motel_waschtisch", wall-.262, z, -90)
    put("motel_spiegel", wall-.032, z, -90, 1.558)
end

function Homes.wc(put, x, back)
    put("polizei_wc", x, back+.417)
    put("polizei_papierhalter", x+.417, back-.003, 0, .662)
end

local function coffee(put, x, z)
    put("motel_teppich", x, z, 90)
    put("friseur_couchtisch", x, z, 0, .014)
    put("krankenhaus_zeitschrift", x-.12, z-.06, 28, .498)
    put("polizei_becher", x+.196, z+.123, 32, .498)
end

function Homes.flat(put, light)
    put("ganghof_kochzeile", 1.615, -2.16, 90)
    put("polizei_kuehlschrank", 1.626, -3.91, 90)
    put("lichtflut_sofa", 4.843, -.87, 180)
    coffee(put, 4.85, -2.376)
    put("krankenhaus_gruenpflanze", 7.216, -.984)
    put("motel_kuestenbild", 4.804, -.33, 180, 1.935)
    put("tattoo_schrank", 2.142, -5.508)
    put("polizei_wanduhr", 2.151, -5.803, 0, 1.658)
    put("ganghof_vorhang", 3.13, -.443, 180, 1.074)
    put("ganghof_vorhang", 3.04, -9.367, 0, 1.223, .91)
    bed(put, light, 2.88, -8.37, false)
    put("tattoo_schrank", 4.382, -9.024, -90)
    put("motel_koffer", 1.821, -6.68, 11)
    put("motel_dusche", 5.535, -8.938)
    Homes.wc(put, 7.105, -9.5)
    Homes.basin(put, 7.9, -6.91)
    put("motel_handtuchhalter", 4.981, -7.316, 90, 1.34)
end

function Homes.house(put, light)
    put("ganghof_kochzeile", 4.531, -2.81, -90)
    put("polizei_kuehlschrank", 4.513, -.866, -90)
    put("restaurant_rundtisch", 2.55, -2.268)
    put("restaurant_stuhl", 2.584, -1.265, 171)
    put("restaurant_stuhl", 2.732, -3.27, -16)
    put("motel_krug", 2.68, -2.21, 31, .772)
    put("motel_strauss", 2.68, -2.21, 31, 1.024)
    put("cappuccino", 2.357, -2.521, 73, .772)
    put("lichtflut_sofa", -4.319, -2.377, 90)
    coffee(put, -2.817, -2.21)
    put("motel_sessel", -1.833, -3.706, -42)
    put("krankenhaus_gruenpflanze", -4.3, -3.939)
    put("kneipe_kuestenbild", -3.092, -4.496, 0, 1.819)
    put("motel_fussmatte", .45, -1.002)
    put("ganghof_vorhang", -2.36, -8.559, 0, 1.16)
    put("ganghof_vorhang", -4.758, -6.27, 90, 1.005, 1.034)
    bed(put, light, -2.32, -7.54, true)
    put("tattoo_schrank", .121, -5.712, -90)
    put("tattoo_schrank", .121, -6.498, -90)
    put("motel_teppich", -2.336, -5.618)
    put("motel_kuestenbild", -4.87, -7.99, 90, 1.902)
    put("motel_dusche", 1.312, -8.138)
    Homes.wc(put, 2.654, -8.7)
    put("motel_waschtisch", 3.985, -8.433)
    put("motel_spiegel", 3.985, -8.668, 0, 1.548)
    put("motel_handtuchhalter", 4.899, -6.786, -90, 1.334)
    put("krankenhaus_gruenpflanze", 3.875, -5.453)
end

return Homes
