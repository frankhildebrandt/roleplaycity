-- The wing shares the restaurant's west wall. All offsets are threshold-local metres.
local Doors = require("games.linden.placements.schiebetueren")

local function office(site)
    site:place("polizei_schreibtisch", {x = -10.78, z = -2.29, yaw = 90})
    site:place("polizei_drehstuhl", {x = -9.84, z = -2.29, yaw = -90})
    site:place("restaurant_notebook", {x = -10.8, z = -2.29, lift = 0.761, yaw = 90})
    site:place("restaurant_dienstplan", {x = -11.298, z = -2.29, lift = 1.36, yaw = 90})
    site:place("polizei_schreibtischlampe", {x = -11.01, z = -1.604, yaw = 132, lift = 0.761})
    site:place("polizei_becher", {x = -10.584, z = -1.81, lift = 0.761, yaw = 111})
    site:place("restaurant_buch", {x = -10.659, z = -2.848, lift = 0.761, yaw = 78})
    site:place("restaurant_stift", {x = -10.62, z = -2.959, lift = 0.81, yaw = 106})
    site:place("wanduhr", {x = -10.487, z = -3.787, lift = 1.83, scale = 0.82})
    site:place("polizei_regal", {x = -8.063, z = -1.607, yaw = -90})
    for i, count in ipairs({10, 7, 9, 5}) do
        site:row("polizei_ordner", {x = -8.07, z = -2.134, yaw = -90, count = count,
                                    dz = 0.099, lift = 0.19 + (i - 1) * 0.42})
    end
    site:place("restaurant_vase", {x = -8.068, z = -1.315, lift = 1.908})
    site:place("restaurant_strandflieder", {x = -8.068, z = -1.315, lift = 2.05, scale = 0.324})
end

local function washroom(site)
    site:place("polizei_wc", {x = -10.578, z = -9.043})
    site:place("polizei_papierhalter", {x = -11.287, z = -8.54, yaw = 90, lift = 0.63})
    site:place("polizei_waschbecken", {x = -8.095, z = -8.372, yaw = -90})
    site:place("polizei_spiegel", {x = -7.834, z = -8.372, yaw = -90, lift = 1.162})
    site:place("krankenhaus_spender", {x = -7.815, z = -9.08, yaw = -90, lift = 1.309})
    site:place("motel_handtuchhalter", {x = -7.814, z = -7.478, yaw = -90, lift = 1.32})
    site:place("restaurant_bild", {x = -10.57, z = -9.445, lift = 1.115, scale = 0.638})
end

local function doorway(site, z, side, sign)
    site:place("restaurant_trennwand", {x = -9.05, z = z})
    Doors.place(site, "restaurant_schiebetuer", {x = -9.05, z = z}, -1.29)
    site:place(sign, {x = -9.05, z = z + side * 0.169, lift = 2.686,
                      yaw = side == 1 and 0 or 180, scale = 0.694})
end

return function(site)
    site:place("restaurant_seitenfluegel", {x = -7.8, z = -5.1})
    site:place("restaurant_wegweiser", {x = -7.464, z = -5.1, yaw = 90, lift = 2.87})
    site:place("restaurant_bild", {x = -11.252, z = -5.1, lift = 1.317, yaw = 90})
    site:place("restaurant_panorama", {x = -7.456, z = -2.67, lift = 1.514, yaw = 90})
    site:place("restaurant_panorama", {x = -7.456, z = -7.543, lift = 1.514, yaw = -90})
    doorway(site, -3.96, -1, "restaurant_bueroschild")
    doorway(site, -6.24, 1, "restaurant_wc_schild")
    office(site)
    washroom(site)
end
