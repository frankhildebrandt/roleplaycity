local function market(place)
    place("fruit", -16, -63)
    place("flowers", 3.65, -65.6)
    place("bread", -20.1, -75)

    place("tree", -26.4, -74)
    place("tree", 8.6, -68.7)
    place("tree", -31, -64)
    place("banner", -12.7, -65.8)
    place("banner", -4.1, -70.3)
    place("lamp", -23.6, -73.5)
    place("lamp", 12.6, -72.4)
    place("pot", -12.6, -61.5)
    place("pot", 0.62, -63.1)
    place("pot", -16.7, -73.7)
    place("bench", -16.3, -56.2)
    place("bench", 4.1, -57.2)
    place("bench", -27.8, -63.8)
    place("pot", -25.2, -63.8)
    place("lamp", -33.2, -64)
end

-- Group seats under street trees and leave clear crossings at each junction.
return function(place)
    market(place)
    require("games.linden.scenery.city.places.market")(place)
    require("games.linden.scenery.city.places.courts")(place)
    require("games.linden.scenery.city.places.wharf")(place)
    require("games.linden.scenery.city.places.west")(place)
    require("games.linden.scenery.city.places.villages")(place)
    require("games.linden.scenery.city.places.lanes")(place)
    require("games.linden.scenery.city.places.bend")(place)
    require("games.linden.scenery.city.places.quayside")(place)
    require("games.linden.places.summer.plan").place(place)
    local function garden(x, z, s)
        place("tree", x, z)
        place("bench", x + s * 3.1, z)
        place("pot", x + s * 5.75, z)
        place("lamp", x - s * 2.1, z)
    end
    garden(-99, -61, 1)
    garden(55, -34, -1)
    garden(-79, -34, 1)
    garden(26, -117, -1)
    garden(-24, 53, 1)
    garden(92, 136, -1)
    garden(-144, 152, 1)
    garden(144, -117, 1)

    for _, z in ipairs({-163, -124, -78, -21, 33, 85, 156, 185}) do
        place("lamp", -116, z)
        place("tree", -100, z + 2.7)
    end
    for _, z in ipairs({-151, -85, -18, 28, 91, 168}) do
        place("lamp", 115, z)
        place("tree", 100.5, z)
    end
    for _, x in ipairs({-168, -141, -83, 91, 139, 179}) do
        place("lamp", x, 5.7)
        place("tree", x + 3.7, 17.1)
    end
    for _, x in ipairs({-179, -128, -66, -17, 18, 68, 127, 165}) do
        place("lamp", x, -103.5)
        place("lamp", x + 5.5, 120.8)
    end
end
