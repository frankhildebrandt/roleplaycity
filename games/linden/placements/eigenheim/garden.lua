local Garden = {}

local function outdoors(site, base)
    return function(id, x, z, yaw, lift, scale)
        site:place(id, {x = x, z = z, yaw = yaw, lift = base+(lift or 0), scale = scale})
    end
end

local function hydrangea(place, x, z, lift)
    place("polizei_topf", x, z, 0, lift)
    place("polizei_hortensie", x, z, 27, (lift or 0)+.532)
end

local function roses(place)
    place("eigenheim_briefkasten", -2.029, 1.421)
    for _, side in ipairs({-1, 1}) do
        local yaw = side < 0 and 180 or 0
        place("eigenheim_gartenzaun", 3.229*side, 1.467)
        place("eigenheim_gartenzaun", 5.519*side, 1.467)
        place("eigenheim_gartenzaun", 6.741*side, .322, 90*side)
        place("eigenheim_rosenhecke", 3.228*side, .757, yaw, 0, .906)
        place("eigenheim_rosenhecke", 5.432*side, .76, 180-yaw, 0, .991)
    end
    place("baudi_hof_giesskanne", 1.899, .65, -44)
    place("eigenheim_wegleuchte", 8.976, .717)
    place("eigenheim_wegleuchte", 8.965, -9.726)
    for i = 0, 3 do
        place("eigenheim_heidehecke", 9.564, -.736-i*2.35, -90, 0, 1.071)
    end
    place("eigenheim_rosenhecke", -9.18, -.127, 90)
    place("eigenheim_heidehecke", -9.374, -2.662, 90, 0, 1.226)
    place("eigenheim_apfelbaum", -10.307, -6.404, 13, 0, .855)
end

local function orchard(place)
    place("eigenheim_fruehstueckshof", 0, 0)
    place("eigenheim_bollerwagen", -7.273, -8.885, 96)
    place("baudi_hof_pflanztisch", -5.228, -11.356, 180)
    place("eigenheim_kraeutertopf", -5.956, -11.417, 180, .82, 1.325)
    place("eigenheim_kraeutertopf", -5.321, -11.217, -43, .82, .989)
    place("baudi_hof_giesskanne", -4.642, -11.52, -153, .82, 1.199)
    place("eigenheim_apfelbaum", -6.479, -15.724, -31, 0, 1.06)
    place("eigenheim_apfelbaum", 6.834, -18.291, 141, 0, 1.157)
    place("eigenheim_rosenhecke", 6.983, -15.518, -117, 0, .883)
    place("eigenheim_rosenhecke", -3.338, -15.998, 17)
    place("eigenheim_heidehecke", 4.528, -20.494, 10, 0, 1.201)
    place("eigenheim_heidehecke", 1.739, -20.603, -6, 0, 1.228)
    place("eigenheim_heidehecke", -1.014, -20.196, -10, 0, 1.124)
    place("kneipe_strandhafer", 6.101, -17.641, -37, 0, .768)
    place("kneipe_strandhafer", -7.304, -15.747, 130)
    place("kneipe_strandhafer", -5.929, -16.435, -32, 0, .771)
end

function Garden.deichhaus(site, base)
    local place = outdoors(site, base)
    roses(place)
    orchard(place)
    hydrangea(place, -2.182, -11.061, .012)
    place("shop_blumenkasten", 5.061, -10.955, 180, .012)
    place("shop_strandblumen", 5.061, -10.955, 180, .482)
    place("motel_bank", -.624, -11.189, 180, .012)
    place("eigenheim_lattentisch", -.63, -12.612, 0, .012)
    place("kneipe_windlicht", -1.295, -12.68, 0, .434)
    place("restaurant_buch", -.879, -12.543, 165, .434)
    place("cappuccino", -.274, -12.487, -168, .434)
    place("eigenheim_flechtstuhl", -1.307, -13.855, 18, .012)
    place("eigenheim_flechtstuhl", .121, -13.739, -15, .012)
end

local function dune(place, x, z, yaw)
    place("eigenheim_duenenbeet", x, z, yaw)
    place("eigenheim_duenengras", x, z, x < 0 and yaw+180 or yaw, .449)
end

local function forecourt(place)
    place("eigenheim_paketstele", 2.227, .982)
    place("eigenheim_wegleuchte", -2.11, 1.074)
    dune(place, -4.672, .993, 0)
    dune(place, 8.708, .972, 0)
    place("eigenheim_heidehecke", -8.787, .741, 0, 0, 1.095)
    place("eigenheim_heidehecke", 4.522, .734, 180, 0, .938)
    place("eigenheim_gartenplatten", 12.212, -3.642)
    place("eigenheim_gartenplatten", 12.212, -14.55)
    place("eigenheim_wegleuchte", 10.891, -4.727)
    place("eigenheim_wegleuchte", 13.425, -12.315)
    place("eigenheim_strandkiefer", 13.439, -4.278, 0, 0, .863)
    place("eigenheim_strandkiefer", -12.956, -6.284, 90, 0, .973)
    for i = 0, 3 do
        place("eigenheim_heidehecke", 14.057, -6.387-2.561*i, -90, 0, 1.144)
    end
    for i = 0, 2 do
        place("eigenheim_heidehecke", -13.373, -8.817-2.524*i, 90, 0, 1.131)
    end
    place("autohaus_strandhafer", -12.785, -5.402, 151)
    place("autohaus_strandhafer", 13.729, -3.368, 34)
    place("autohaus_strandhafer", 13.735, -4.996, 136, 0, .737)
end

local function sunset(place)
    place("eigenheim_paddelbrett", -4.184, -15.605, 180, .41, .728)
    place("motel_wandleuchte", .801, -11.808, 180, 2.265)
    place("motel_wandleuchte", 4.126, -11.808, 180, 2.265)
    place("motel_wandleuchte", -1.447, -15.61, 180, 2.27)
    place("eigenheim_wegleuchte", -.629, -18.411, 0, .012)
    place("eigenheim_wegleuchte", 10.826, -18.309, 0, .012)
    place("eigenheim_terrassensessel", 1.338, -15.583, 164, .012)
    place("eigenheim_terrassensessel", 3.461, -15.629, -163, .012)
    place("motel_beistelltisch", 2.393, -15.784, 0, .012)
    place("kneipe_windlicht", 2.415, -15.835, 0, .569)
    place("kneipe_wasserglas", 2.212, -15.716, 0, .569)
    place("kneipe_wasserglas", 2.594, -15.695, 0, .569)
    hydrangea(place, -.451, -13.159, .012)
    dune(place, -8.124, -16.414, 180)
    dune(place, 6.676, -19.448, 180)
    place("eigenheim_strandkiefer", -9.844, -21.411, -90, 0, 1.147)
    place("eigenheim_strandkiefer", 11.853, -22.624, 180, 0, 1.008)
    place("eigenheim_rosenhecke", -7.588, -22.074, -17, 0, 1.172)
    place("eigenheim_heidehecke", 8.379, -23.668, 9, 0, 1.352)
    place("autohaus_strandhafer", -9.997, -20.481, -31)
    place("kneipe_strandhafer", -8.857, -20.956, 81, 0, .772)
end

function Garden.kuestenvilla(site, base)
    local place = outdoors(site, base)
    forecourt(place)
    sunset(place)
    place("eigenheim_sonnensegel", 7.649, -15.484, 0, .012)
    place("eigenheim_lattentisch", 7.734, -15.083, 0, .012)
    for _, side in ipairs({-1, 1}) do
        local x = 7.734+side*.763
        place("eigenheim_terrassensessel", x, -13.843, 180+side*13, .012)
        place("eigenheim_terrassensessel", x, -16.426, -side*11, .012)
    end
    place("kneipe_windlicht", 7.669, -14.929, 0, .434)
    place("shop_apfelsaft", 8.203, -15.095, -23, .434)
    place("restaurant_glas", 8.431, -14.877, 0, .434)
    place("restaurant_glas", 8.548, -15.287, 0, .434)
    place("kneipe_knabberschale", 7.283, -15.166, 0, .434)
    dune(place, 10.88, -15.594, -90)
end

return Garden
