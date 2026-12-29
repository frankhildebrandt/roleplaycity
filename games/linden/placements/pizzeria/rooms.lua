local function washroom(site)
    site:place("polizei_wc", {x = -8.038, z = -12.031, lift = .012})
    site:place("polizei_papierhalter", {x = -8.69, z = -11.535, yaw = 90, lift = .641})
    site:place("polizei_waschbecken", {x = -6.38, z = -9.33, lift = .012, yaw = -90})
    site:place("polizei_spiegel", {x = -6.111, z = -9.33, yaw = -90, lift = 1.163})
    site:place("krankenhaus_spender", {x = -6.11, z = -10.03, yaw = -90, lift = 1.29})
    site:place("motel_handtuchhalter", {x = -6.111, z = -8.378, yaw = -90, lift = 1.32})
    site:place("restaurant_bild", {x = -8.69, z = -9.19, yaw = 90, lift = 1.189})
    site:place("pflanzkuebel", {x = -6.814, z = -11.844, lift = .012})
    site:place("zitrusbaum", {x = -6.814, z = -11.844, lift = .552, scale = .81})
end

local function stores(site)
    site:row("pizzeria_kuehlregal", {x = -7.688, z = -14.712, lift = .012, count = 4, dx = 1.618})
    site:place("pizzeria_aggregat", {x = -5.676, z = -12.938, lift = 2.727, yaw = 180})
    site:place("pizzeria_aggregat", {x = -.709, z = -13.141, lift = 2.727, yaw = -90})
end

local function changing(site)
    site:place("pizzeria_spinde", {x = 1.009, z = -14.749, lift = .012})
    site:place("pizzeria_schuerzen", {x = 3.236, z = -15.052, lift = 1.88})
    site:place("polizei_umkleidebank", {x = 1.463, z = -13.165, lift = .012, yaw = 180})
    site:place("polizei_spiegel", {x = 4.441, z = -13.29, lift = 1.19, yaw = -90})
    site:place("motel_handtuchhalter", {x = .462, z = -11.931, lift = 1.694, yaw = 180})
end

local function office(site)
    site:place("polizei_schreibtisch", {x = 8.187, z = -13.488, lift = .012, yaw = -90})
    site:place("polizei_drehstuhl", {x = 7.229, z = -13.488, lift = .012, yaw = 90})
    site:place("restaurant_notebook", {x = 8.153, z = -13.488, lift = .773, yaw = -90})
    site:place("polizei_schreibtischlampe", {x = 8.481, z = -14.141, lift = .773, yaw = -57})
    site:place("polizei_becher", {x = 8.016, z = -13.924, lift = .773, yaw = 153})
    site:place("restaurant_buch", {x = 8.091, z = -12.902, lift = .773, yaw = -83})
    site:place("restaurant_stift", {x = 8.036, z = -12.977, lift = .822, yaw = -81})
    site:place("polizei_pinnwand", {x = 8.692, z = -13.461, lift = 1.37, yaw = -90})
    site:place("polizei_regal", {x = 5.576, z = -14.871, lift = .012})
    for i, count in ipairs({8, 6, 9, 5}) do
        site:row("polizei_ordner", {x = 5.062, z = -14.86, lift = .202+(i-1)*.42, count = count, dx = .099})
    end
    site:place("pizzeria_basilikum", {x = 5.581, z = -14.847, lift = 1.92})
    site:place("restaurant_bild", {x = 7.411, z = -15.089, lift = 1.217, scale = .72})
end

return function(site, light)
    washroom(site)
    stores(site)
    changing(site)
    office(site)
    local function ceiling(x, depth, color)
        local fixture = site:place("krankenhaus_leuchte", {x = x, z = -depth, lift = 3.78})
        light(fixture, -.52, 4.846, .79, color or 0xffe6c6)
    end
    ceiling(-7.421, 9.912)
    ceiling(-6.341, 13.612, 0xbcf1ff)
    ceiling(-2.158, 13.612, 0xbcf1ff)
    ceiling(1.825, 13.612)
    ceiling(6.812, 13.612)
end
