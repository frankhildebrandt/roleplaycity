local Rooms = require("games.linden.placements.moewenhof.rooms")

-- A small sailor's flat with a two-seat breakfast corner and a single berth.
local function backbord(place, light)
    Rooms.kitchen(place, -1, 0, false)
    place("bistrotisch", -6.193, -1.132)
    place("bugholzstuhl", -7.053, -1.132, 90)
    place("bugholzstuhl", -6.193, -1.992)
    place("cappuccino", -6.393, -1.117, 124, .779)
    place("krankenhaus_zeitschrift", -6.075, -1.277, 19, .779)
    place("lichtflut_sofa", -8.934, -2.687, 90)
    place("motel_teppich", -7.64, -2.831, 90)
    place("friseur_couchtisch", -7.629, -2.851, 0, .013)
    place("kneipe_wasserglas", -7.643, -2.824, 0, .497)
    place("kneipe_rettungsring", -8.322, -4.481, 0, 1.792)
    place("moewenhof_kommode", -4.916, -4.236)
    place("krankenhaus_blumen", -4.364, -4.222, 29, .764)
    place("motel_kuestenbild", -4.921, -4.451, 0, 1.739)
    Rooms.reading(place, light, -8.944, -.904)
    Rooms.ceiling(place, light, -4.216, -2.273, 0xffe6c6)
    Rooms.ceiling(place, light, -7.584, -2.246, 0xffe3bd)

    Rooms.bed(place, light, -8.34, -6.48, 90, true)
    place("moewenhof_schrank", -5.846, -7.197, 90)
    place("moewenhof_druck", -9.446, -6.48, 90, 1.328)
    Rooms.ceiling(place, light, -7.271, -6.347, 0xffdab2)
    Rooms.bath(place, light, -1, -8.1)
end

-- Apricot plaster, tea at the window, a linen wardrobe and a clay-red sofa.
local function bernstein(place, light)
    Rooms.kitchen(place, 1, 0, true)
    place("bistrotisch", 6.799, -1.128)
    for _, side in ipairs({-1, 1}) do
        place("bugholzstuhl", 6.799+side*.86, -1.128, -side*90)
        place("cappuccino", 6.799+side*.294, -1.128+side*.058, side*90, .779)
    end
    place("dessertteller", 6.773, -1.246, 0, .779)
    place("croissant", 6.773, -1.246, 23, .791)
    place("moewenhof_sofa", 8.85, -3.985)
    place("moewenhof_teppich", 8.856, -2.656)
    place("friseur_couchtisch", 8.823, -2.68, 0, .009)
    place("krankenhaus_blumen", 8.786, -2.614, -14, .493)
    place("moewenhof_regal", 4.824, -4.301)
    place("moewenhof_druck", 8.852, -4.487, 0, 1.34)
    place("krankenhaus_gruenpflanze", 9.73, -.918)
    Rooms.ceiling(place, light, 4.274, -2.196, 0xffdfae)
    Rooms.ceiling(place, light, 8.384, -2.357, 0xffd79c)

    Rooms.bed(place, light, 8.70, -6.98, 0)
    place("moewenhof_schrank", 5.846, -7.197, -90)
    place("motel_kuestenbild", 8.821, -8.064, 0, 1.925)
    place("motel_teppich", 8.577, -5.368, 0, 0, .733)
    Rooms.ceiling(place, light, 7.678, -6.414, 0xffd59c)
    Rooms.bath(place, light, 1, -8.1)
end

return function(place, light)
    backbord(place, light)
    bernstein(place, light)
end
