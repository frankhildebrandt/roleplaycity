local function counter(site, light)
    site:place("pizzeria_theke", {x = 1.29, z = -7.30, lift = .012})
    site:place("restaurant_klingel", {x = -.671, z = -7.079, lift = 1.092})
    site:place("restaurant_buch", {x = -.157, z = -7.309, lift = 1.092, yaw = 164})
    site:place("restaurant_stift", {x = -.037, z = -7.36, lift = 1.141, yaw = 154})
    site:place("pizzeria_basilikum", {x = 3.281, z = -7.143, lift = 1.092})
    for i = 0, 2 do
        site:place("pizzeria_karton", {x = 2.754, z = -7.312, lift = 1.092+i*.058, yaw = i*4})
    end
    for _, x in ipairs({.691, 1.317, 1.943}) do
        site:place("restaurant_brett", {x = x, z = -7.267, lift = 1.092, scale = .9})
        site:place("pizzeria_moewenrot", {x = x, z = -7.267, lift = 1.131, yaw = x*13})
    end
    for _, x in ipairs({-.52, 1.29, 3.10}) do
        light(site:place("kneipe_haengelampe", {x = x, z = -6.37, lift = 3.78, scale = 1.16}), -.79, 3.76, .52)
    end
end

local function prep(site)
    site:row("restaurant_arbeitstisch", {x = 4.311, z = -7.882, yaw = 180, count = 3, dx = 1.2, lift = .012})
    site:place("pizzeria_teiglinge", {x = 4.31, z = -7.921, lift = .932})
    site:place("pizzeria_zutaten", {x = 5.51, z = -7.741, lift = .932})
    site:place("restaurant_brett", {x = 6.56, z = -7.966, lift = .932})
    site:place("restaurant_kochmesser", {x = 6.638, z = -8.063, lift = .975, yaw = 193})
    site:place("pizzeria_basilikum", {x = 7.071, z = -7.774, lift = .932})
    site:place("restaurant_bord", {x = 5.517, z = -7.625, lift = 1.56, yaw = 180})
    site:row("restaurant_vorrat", {x = 4.732, z = -7.63, lift = 1.8985, count = 7, dx = .253})
end

local function line(site)
    for i, unit in ipairs({"spuele", "herd", "arbeitstisch"}) do
        site:place("restaurant_" .. unit, {x = 8.243, z = -7.15-i*1.2, lift = .012, yaw = -90})
    end
    site:place("restaurant_abzug", {x = 8.117, z = -9.55, lift = 2.06, yaw = -90, scale = .866})
    site:place("restaurant_topf", {x = 8.43, z = -9.319, lift = .973})
    site:place("restaurant_deckel", {x = 8.43, z = -9.319, lift = 1.168})
    site:place("restaurant_pfanne", {x = 8.04, z = -9.85, lift = .973, yaw = -50})
    site:row("restaurant_vorrat", {x = 8.44, z = -10.426, lift = .932, count = 3, dz = -.247})
    site:place("restaurant_krug", {x = 8.103, z = -11.06, lift = .932})
end

return function(site, light)
    counter(site, light)
    prep(site)
    line(site)
    local oven = site:place("pizzeria_ofen", {x = 1.26, z = -10.53, lift = .012})
    light(oven, 1.31, 3.58, 1.13, 0xff6e28, 1.23)
    site:place("pizzeria_schieber", {x = -.244, z = -11.632, lift = .012})
    site:place("restaurant_kuehlschrank", {x = -1.274, z = -11.215, lift = .012})
    for _, x in ipairs({-2.61, 5.17}) do
        light(site:place("krankenhaus_leuchte", {x = x, z = -9.61, lift = 3.78}), -.53, 5.61, .78, 0xffecd4)
    end
end
