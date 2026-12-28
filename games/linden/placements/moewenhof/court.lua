local garden = require("games.linden.placements.moewenhof.garden")

-- Two garden courts open off the covered walk. The central line stays clear for passing.
return function(place, light)
    place("moewenhof_schild", 0, 1.601, 0, 2.772)
    place("moewenhof_aushang", -1.90, -1.36, 90, .863)
    place("moewenhof_post", 1.90, -1.36, -90, .961)
    place("motel_fussmatte", 0, -.87, 0, 0, 1.38)
    for _, side in ipairs({-1, 1}) do
        local lantern = place("kneipe_wandlaterne", side*1.526, .003, 0, 2.111)
        light(lantern, 0, .52, 4.93, 0xffd798, .65, true)
        for _, z in ipairs({-3.05, -17.55}) do
            place("motel_fussmatte", side*1.511, z, -side*90)
        end
        place("krankenhaus_gruenpflanze", side*1.32, -7.502)
        local wall = place("kneipe_wandlaterne", side*5.94, -8.403, 180, 2.122)
        light(wall, 0, .535, 5.47, 0xffd898, .54, true)
    end
    garden(place)
    place("motel_bank", -1.434, -21.325, 90)
    place("motel_beistelltisch", -1.477, -22.862)
    place("krankenhaus_blumen", -1.477, -22.862, 0, .557)
    place("kneipe_kuestenbild", -1.891, -21.325, 90, 1.923)
    place("krankenhaus_gruenpflanze", 1.337, -22.912)
    place("polizei_wanduhr", 1.893, -20.516, -90, 1.58)
    for _, z in ipairs({-2.27, -6.31, -11.30, -15.52, -18.64, -21.96}) do
        local fixture = place("moewenhof_leuchte", 0, z, 0, z == -11.30 and 2.89 or 3.028)
        light(fixture, -.342, 0, 5.36, 0xffe6bf, .54, z == -11.30)
    end
end
