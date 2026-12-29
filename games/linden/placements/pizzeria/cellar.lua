local Levels = require("games.linden.levels")
local Cellar = require("games.linden.island.cellar")
local Dining = require("games.linden.placements.pizzeria.dining")

return function(objects, origin, light)
    local site = Levels.storey(objects):group(origin)
    Levels.deck(site, Cellar.left, Cellar.right, Cellar.back, Cellar.front, Cellar.pitch)
    site:place("pizzeria_keller", {z = Cellar.front})
    local stairs = site:place("pizzeria_treppe", {x = -5, z = -12.45})
    Levels.flight(objects, stairs, .90, 0, 4.50)

    site:row("pizzeria_weinregal", {x = -2.709, z = -5.436, yaw = 180, count = 4, dx = 1.806, lift = .012})
    for _, side in ipairs({-1, 1}) do
        for _, depth in ipairs({6.664, 9.432}) do
            site:place("pizzeria_weinregal", {x = side*3.553, z = -depth, yaw = -90*side, lift = .012})
        end
        local lamp = site:place("restaurant_laterne", {x = side*3.734, z = -8.03, lift = 1.06, yaw = -90*side})
        light(lamp, .29, 4.42, .61, 0xffaa52, .574)
    end
    site:row("pizzeria_fass", {x = -.308, z = -13.285, count = 4, dx = .997, lift = .012})
    site:place("pizzeria_fassprobe", {x = 1.188, z = -13.773, lift = 1.565, scale = .86})
    Dining.table(site, -.191, 9.51, 0, "wine")
    light(site:place("kneipe_haengelampe", {x = -.191, z = -9.51, lift = 2.441, scale = .684}),
          -.82, 4.19, .68, 0xffb965)
    for _, x in ipairs({-3.225, 3.249}) do
        local lamp = site:place("restaurant_laterne", {x = x, z = -13.794, lift = 1.207})
        light(lamp, .28, 4.21, .71, 0xffb361, .561)
    end
    local lantern = site:place("restaurant_laterne", {x = -5.881, z = -10.402, lift = 2.495, yaw = 90})
    light(lantern, .286, 3.64, .62, 0xffc867, .577)
end
