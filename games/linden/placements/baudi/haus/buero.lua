local Furniture = require("games.linden.placements.polizei.moebel")

local function desk(site, z, floor)
    local group = Furniture.mount(site, "polizei_schreibtisch", 23.35, z, 90, floor)
    local top = floor + 0.761
    group:place("polizei_drehstuhl", {z = 1.058, lift = floor, yaw = 180})
    group:place("polizei_stuhl", {z = -1.087, lift = floor})
    group:place("baudi_haus_monitor", {x = -0.02, z = -0.134, lift = top})
    group:place("krankenhaus_tastatur", {x = -0.02, z = 0.193, lift = top})
    group:place("baudi_haus_lieferschein", {x = 0.573, z = 0.095, lift = top, yaw = 12})
    group:place("polizei_schreibtischlampe", {x = -0.766, z = -0.239, lift = top, yaw = 34})
    group:place("polizei_becher", {x = -0.509, z = 0.199, lift = top, yaw = -17})
end

local function meeting(site, floor)
    local group = Furniture.mount(site, "polizei_besprechungstisch", 22.31, -45.64, 0, floor)
    for _, s in ipairs({-1, 1}) do
        group:row("polizei_stuhl", {x = s * 1.135, z = -0.53, dz = 1.06, count = 2,
                                    yaw = -90 * s, lift = floor})
        group:place("polizei_becher", {x = s * 0.327, z = -s * 0.47, lift = floor + 0.761, yaw = s * 90})
        group:place("baudi_haus_lieferschein", {x = s * 0.336, z = s * 0.469, lift = floor + 0.761,
                                                yaw = s * 83})
    end
    group:place("krankenhaus_blumen", {lift = floor + 0.764})
end

local function archive(site, floor)
    local shelf = Furniture.mount(site, "polizei_regal", 26.49, -33.405, 180, floor)
    for i, count in ipairs({9, 6, 8, 4}) do
        shelf:row("polizei_ordner", {x = -0.514, z = 0.01, count = count, dx = 0.104,
                                    lift = floor + 0.19 + (i - 1) * 0.42})
    end
    site:row("krankenhaus_schrank", {x = 25.117, z = -33.476, dx = -1.234, count = 2,
                                     lift = floor, yaw = 180})
end

local function staff(site, floor)
    site:row("polizei_schliessfach", {x = 8.53, z = -44.604, count = 6, dz = -0.612, yaw = 90, lift = floor})
    site:place("polizei_umkleidebank", {x = 10.214, z = -46.061, yaw = -90, lift = floor})
    site:place("polizei_spiegel", {x = 10.016, z = -43.946, yaw = 180, lift = 1.066})
    site:place("polizei_kuehlschrank", {x = 11.83, z = -48.23, lift = floor})
    site:row("polizei_kuechenblock", {x = 12.88, z = -48.29, count = 2, dx = 1.2, lift = floor})
    site:place("polizei_spuele", {x = 12.88, z = -48.285, lift = floor + 0.916})
    site:place("polizei_kaffeeautomat", {x = 14.173, z = -48.327, lift = floor + 0.916})
    site:place("polizei_becher", {x = 14.174, z = -48.141, lift = floor + 0.997})
    site:place("polizei_wandregal", {x = 13.607, z = -48.644, lift = 1.684})
    site:row("polizei_becher", {x = 13.161, z = -48.493, count = 5, dx = 0.236, lift = 1.766, yaw = 18})
    site:place("polizei_pinnwand", {x = 13.476, z = -43.948, yaw = 180, lift = 1.154})
end

return function(site, floor)
    desk(site, -36.21, floor)
    desk(site, -40.686, floor)
    archive(site, floor)
    site:place("autohaus_teppich", {x = 22.31, z = -45.64, lift = floor, scale = 1.22})
    meeting(site, floor + 0.009)
    staff(site, floor)
    site:place("baudi_haus_personal", {x = 16.629, z = -46.231, yaw = 90, lift = 2.81})
    site:place("baudi_haus_bauzeichnung", {x = 27.741, z = -45.414, yaw = -90, lift = 1.269, scale = 0.268})
    site:place("polizei_wanduhr", {x = 27.729, z = -45.414, yaw = -90, lift = 2.369})
    site:place("polizei_wartebank", {x = 17.081, z = -41.531, yaw = 90, lift = floor})
    site:place("polizei_pinnwand", {x = 16.647, z = -41.531, yaw = 90, lift = 1.201})
    site:place("baudi_haus_raumplan", {x = 19.671, z = -33.183, yaw = 180, lift = 1.263})
    for _, p in ipairs({{17.332, -33.918}, {26.943, -42.54}, {17.443, -47.88}, {26.964, -47.881}}) do
        site:place("krankenhaus_gruenpflanze", {x = p[1], z = p[2], lift = floor})
    end
end
