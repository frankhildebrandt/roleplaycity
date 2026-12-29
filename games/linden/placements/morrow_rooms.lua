local floor = 0.01

-- Face the sliding doors and keep the cross aisle clear of fittings.
local function washroom(site, side, stalls)
    for _, x in ipairs(stalls) do
        site:place("polizei_wc", {x = x, z = -22.43, lift = floor})
        site:place("polizei_papierhalter", {x = x + 0.365, z = -22.867, lift = 0.65})
        site:place("krankenhaus_haltegriff", {x = x, z = -22.867, lift = 1.06})
    end
    local wall, yaw = -5.7 + side * 0.085, side * 90
    for _, z in ipairs({-17.87, -18.68}) do
        site:place("polizei_waschbecken", {x = wall + side * 0.27, z = z, yaw = yaw, lift = floor})
        site:place("polizei_spiegel", {x = wall, z = z, yaw = yaw, lift = 1.16})
        site:place("kneipe_seifenspender", {x = wall + side * 0.15, z = z - side * 0.276,
                                           yaw = yaw, lift = floor + 0.894})
    end
    site:place("krankenhaus_spender", {x = wall, z = -19.22, yaw = yaw, lift = 1.29})
    site:place("motel_handtuchhalter", {x = wall, z = -17.15, yaw = yaw, lift = 1.38})
    site:place("autohaus_treteimer", {x = wall + side * 0.23, z = -17.15, yaw = yaw, lift = floor})
end

local function cooler(site)
    for side = -1, 1, 2 do
        site:row("pizzeria_kuehlregal", {x = -0.5 + side * 1.45, z = -21.94, dz = 1.67,
                                        yaw = -90 * side, count = 3, lift = floor})
    end
    site:place("pizzeria_aggregat", {x = -0.5, z = -22.58, lift = 2.67})
end

local function changingRoom(site)
    site:place("pizzeria_spinde", {x = 3.3, z = -22.51, lift = floor})
    site:place("pizzeria_schuerzen", {x = 1.52, z = -20.38, yaw = 90, lift = 1.88})
    site:place("polizei_umkleidebank", {x = 4.65, z = -20.38, yaw = -90, lift = floor})
    site:place("polizei_spiegel", {x = 5.115, z = -18.53, yaw = -90, lift = 1.16})
    site:place("motel_handtuchhalter", {x = 1.485, z = -18.53, yaw = 90, lift = 1.36})
    site:place("motel_waeschestapel", {x = 2.64, z = -22.5, lift = floor + 2.028})
end

local function office(site)
    local desktop = floor + 0.77
    site:place("polizei_schreibtisch", {x = 7.61, z = -21.33, yaw = 180, lift = floor})
    site:place("polizei_drehstuhl", {x = 7.61, z = -22.29, lift = floor})
    site:place("restaurant_notebook", {x = 7.61, z = -21.40, yaw = 180, lift = desktop})
    site:place("polizei_schreibtischlampe", {x = 6.96, z = -21.12, yaw = 150, lift = desktop})
    site:place("polizei_becher", {x = 7.17, z = -21.52, yaw = 54, lift = desktop})
    site:place("restaurant_buch", {x = 8.19, z = -21.43, yaw = 172, lift = desktop})
    site:place("restaurant_stift", {x = 8.32, z = -21.47, yaw = 161, lift = desktop + 0.05})
    site:place("polizei_pinnwand", {x = 7.61, z = -22.815, lift = 1.34})
    site:place("restaurant_dienstplan", {x = 8.915, z = -19.36, yaw = -90, lift = 1.24})
    site:place("wanduhr", {x = 8.85, z = -19.36, yaw = -90, lift = 2.36, scale = 0.82})
    site:place("polizei_regal", {x = 5.5, z = -21.8, yaw = 90, lift = floor})
    for tier, count in ipairs({8, 6, 9, 5}) do
        site:row("polizei_ordner", {x = 5.51, z = -21.28, yaw = 90, dz = -0.099,
                                    count = count, lift = floor + 0.19 + (tier - 1) * 0.42})
    end
    site:place("pizzeria_basilikum", {x = 5.5, z = -21.53, lift = floor + 1.908})
end

return function(site)
    local stalls = require("games.linden.klint.houses.washrooms")
    washroom(site, -1, stalls.left)
    washroom(site, 1, stalls.right)
    site:place("restaurant_bild", {x = -2.525, z = -18.27, yaw = -90, lift = 1.18})
    cooler(site)
    changingRoom(site)
    office(site)
end
