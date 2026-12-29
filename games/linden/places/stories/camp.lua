local interior = require("games.linden.places.stories.interior")

local function pitch(site, color, x, z, yaw)
    local tent = interior(site, "story_zelt_" .. color, {x = x, z = z, yaw = yaw})
    tent:row("story_schlafsack", {x = -1.12, z = -.51, lift = .018, count = 2, dx = 2.24})
    tent:place("motel_koffer", {x = -1.18, z = 1.15, yaw = 7, lift = .018})
    tent:place("story_kuehlbox", {x = 1.41, z = 2.83, yaw = -11})
    tent:place("kneipe_windlicht", {x = -1.51, z = 2.54})
    tent:place("eigenheim_duenengras", {x = -1.21, z = -2.79, yaw = 7, scale = .69})
end

local function wash(site, light)
    local room, shell = interior(site, "story_waschhaus", {x = -11.81, z = 8.6, yaw = 90})
    room:place("polizei_wc", {x = -2.17, z = -2.64, lift = .02})
    room:place("polizei_papierhalter", {x = -3.18, z = -2.37, yaw = 90, lift = .71})
    room:place("motel_handtuchhalter", {x = 3.18, z = -1.15, yaw = -90, lift = 1.42})
    room:place("eigenheim_dusche", {x = 2.13, z = -2.439, lift = .02})
    for side = -1, 1, 2 do
        room:place("polizei_waschbecken", {x = side*.485, z = -2.77, lift = .02})
        room:place("motel_spiegel", {x = side*.485, z = -3.025, lift = 1.63})
    end
    for i = -1, 1 do light(shell, 2.165*i, 2.51, -.71, 3.7, 0xffe6c0, .54) end
end

local function fire(site, light)
    local pit = site:place("story_feuer", {z = 1})
    light(pit, 0, .78, 0, 6.7, 0xff8736, 1.69)
    site:place("story_stamm", {z = 3.85, yaw = 180})
    for side = -1, 1, 2 do
        site:place("story_stamm", {x = side*2.85, z = 1, yaw = -90*side})
        site:row("story_mast", {x = side*3, z = -2, count = 2, dz = 6})
        local cable = site:place("ganghof_lichterkette", {x = side*3, z = 1, yaw = 90, lift = 3.12})
        light(cable, 0, -.62, 0, 4.12, 0xffc583, .56)
    end
    site:place("kneipe_wimpelkette", {z = -2, scale = 1.2, lift = 3.16})
end

-- Keep a sight line from the north gate through the fire circle and on to the lake.
return function(objects, origin, light)
    local site = objects:group(origin)
    site:place("story_glutbucht", {x = 4.48, z = -11.4, yaw = -155})
    site:place("ganghof_fahrrad", {x = -4.7, z = -11.4, yaw = 27})
    site:place("ganghof_fahrrad", {x = -5.3, z = -12.56, yaw = 212})
    site:place("story_holzstapel", {x = -7.52, z = 2.784, yaw = 109})
    site:place("eigenheim_bollerwagen", {x = -6.68, z = 4.52, yaw = -57})
    site:place("eigenheim_duenengras", {x = -11.71, z = 4.32, yaw = 13})
    site:place("eigenheim_duenengras", {x = 4.58, z = -10.92, yaw = 18, scale = .87})
    site:place("eigenheim_duenengras", {x = 11.55, z = 5.95, yaw = 114, scale = .74})
    site:place("eigenheim_duenengras", {x = 12.62, z = -2.22, yaw = 119})
    site:place("eigenheim_strandkiefer", {x = -11.44, z = -12.91, yaw = 63})
    site:place("eigenheim_strandkiefer", {x = 9.16, z = -13.27, yaw = -31, scale = .77})
    pitch(site, "sonne", -9, -4.82, 61)
    pitch(site, "see", -4, 10.1, 157)
    pitch(site, "sonne", 5.94, 10.5, -147)
    pitch(site, "see", 8.84, -5.15, -62)
    wash(site, light)
    fire(site, light)
    site:place("lotsen_deckstuhl", {x = 12.62, z = .15, yaw = 79})
    site:place("lotsen_deckstuhl", {x = 12.39, z = 2.26, yaw = 97})
    site:place("motel_beistelltisch", {x = 12.64, z = 1.185})
    site:place("motel_becher", {x = 12.64, z = 1.185, lift = .557})
    site:row("story_mast", {x = 13.47, z = 5.5, count = 2, dz = 2.67})
    site:place("eigenheim_paddelbrett", {x = 13.385, z = 6.835, yaw = -90})
    site:place("motel_rettungsring", {x = 13.326, z = 5.5, yaw = -90, lift = 2.51})
    site:row("story_mast", {x = -12, z = 14.3, count = 2, dx = 6})
    site:place("ganghof_waesche", {x = -9, z = 14.3, lift = 2.84})
end
