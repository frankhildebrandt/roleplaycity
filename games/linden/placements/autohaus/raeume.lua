local Doors = require("games.linden.placements.schiebetueren")

local function office(site, floor)
    local rug = floor + 0.007
    local top = rug + 0.761
    site:place("autohaus_teppich", {x = -2.2, z = -18.64, lift = floor, scale = 0.86})
    site:place("polizei_schreibtisch", {x = -2.2, z = -18.64, lift = rug, yaw = -90})
    site:place("polizei_drehstuhl", {x = -1.18, z = -18.64, lift = rug, yaw = -90})
    site:place("autohaus_sessel", {x = -3.24, z = -18.64, lift = rug, yaw = 90})
    site:place("autohaus_terminal", {x = -2.22, z = -18.81, lift = top, yaw = -90})
    site:place("polizei_schreibtischlampe", {x = -2.41, z = -19.37, lift = top, yaw = 32})
    site:place("polizei_becher", {x = -1.96, z = -19.25, lift = top, yaw = -12})
    site:place("autohaus_lackfaecher", {x = -2.32, z = -18.19, lift = top, yaw = 17})
    site:place("autohaus_schluessel", {x = -1.97, z = -18.06, lift = top, yaw = -81})
    site:place("autohaus_lackwand", {x = -6.22, z = -18.11, lift = floor, yaw = 90})
    site:place("polizei_regal", {x = 0.59, z = -20.32, lift = floor})
    for i, count in ipairs({8, 4, 7, 5}) do
        site:row("polizei_ordner", {x = 0.05, z = -20.31, lift = floor + 0.19 + (i - 1) * 0.42,
                                    count = count, dx = 0.1})
    end
    site:place("autohaus_wandbild", {x = 1.59, z = -18.52, lift = 1.34, yaw = -90, scale = 0.55})
    site:place("autohaus_uebergabeplan", {x = -1.65, z = -16.17, lift = 1.2, yaw = 180})
    site:place("autohaus_hafenuhr", {x = 0.21, z = -16.17, lift = 1.72, yaw = 180, scale = 0.39})
    site:place("autohaus_ringlicht", {x = -2.5, z = -18.47, lift = 2.56, scale = 0.81})
end

local function washroom(site, floor)
    site:place("polizei_wc", {x = 5.79, z = -20.16, lift = floor})
    site:place("polizei_papierhalter", {x = 6.54, z = -19.72, lift = 0.66, yaw = -90})
    site:place("polizei_waschbecken", {x = 3.24, z = -20.29, lift = floor})
    site:place("polizei_spiegel", {x = 3.24, z = -20.53, lift = 1.157})
    site:place("krankenhaus_spender", {x = 3.93, z = -20.53, lift = 1.27})
    site:place("autohaus_treteimer", {x = 3.96, z = -20.29, lift = floor})
    site:place("motel_handtuchhalter", {x = 1.854, z = -19.37, lift = 1.37, yaw = 90})
    site:place("autohaus_ringlicht", {x = 4.18, z = -18.47, lift = 2.65, scale = 0.71})
end

local function doorway(site, x, sign)
    Doors.place(site, "autohaus_schiebetuer", {x = x, z = -16}, 1.44)
    site:place(sign, {x = x, z = -15.816, lift = 2.56})
end

return function(site, floor, planter)
    site:place("autohaus_anbau", {z = -16})
    doorway(site, -4.8, "autohaus_bueroschild")
    doorway(site, 4.8, "autohaus_wcschild")
    office(site, floor)
    washroom(site, floor)
    planter(site, -5.86, -19.93, floor)
    planter(site, 0.87, -16.88, floor)
    planter(site, 2.45, -16.94, floor)
end
