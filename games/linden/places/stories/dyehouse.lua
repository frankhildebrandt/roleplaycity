local interior = require("games.linden.places.stories.interior")

-- The moveable props use the doorway as their origin. The rear room opens only onto the archive.
local function mill(hall, light)
    hall:place("story_werkschild", {z = .392, lift = 4.77})
    hall:place("story_stofflager", {x = 6.46, z = -6.56, lift = .026})
    hall:row("story_stofflager", {x = -9.83, z = -2.95, yaw = 90, lift = .026, count = 2, dz = -4.49})
    hall:row("ganghof_walzbank", {x = -5.42, z = -3.2, yaw = 11, lift = .026, count = 2, dz = -4.29})
    hall:place("ganghof_haspel", {x = -7.76, z = -3.04, yaw = 110, lift = .026})
    hall:place("ganghof_haspel", {x = -7.7, z = -7.28, yaw = 96, lift = .026})
    hall:place("ganghof_werkbank", {x = .32, z = -9.43, lift = .026})
    hall:place("kneipe_barhocker", {x = -.04, z = -8.13, yaw = 166, lift = .026})
    hall:place("baudi_haus_hubwagen", {x = 3.73, z = -2.12, yaw = -21, lift = .026})
    hall:row("story_altpapier", {x = 6.1, z = -2, lift = .026, count = 3, dx = 1.33})
    hall:place("story_altpapier", {x = 6.1, z = -2, lift = 1.226})
    hall:row("story_altpapier", {x = 9.79, z = -12.64, yaw = -90, lift = .026, count = 4, dz = -1.34})
    hall:place("story_stofflager", {x = 7.24, z = -19.58, lift = .026})
    for _, x in ipairs({-4.92, 3.14}) do
        local shade = hall:place("polizei_deckenlicht", {x = x, z = -4.992, lift = 3.786})
        light(shade, 0, -.2, 0, 7.74, 0xffc57d, .72)
    end
end

local function night(hall, light)
    local moon = hall:place("story_mondrad", {x = -3.18, z = -18.76, lift = .026})
    light(moon, 0, 2.4, .94, 5.94, 0xfa49ce, 2.39)
    for _, x in ipairs({-7.75, 1.39}) do
        local desk = hall:place("story_sternpult", {x = x, z = -19.4, lift = .026})
        hall:place("polizei_drehstuhl", {x = x, z = -18.19, yaw = 159, lift = .026})
        light(desk, 0, 1.68, .68, 4.71, 0x51e9ec, 1.65)
    end
    hall:place("lichtflut_sofa", {x = -9.77, z = -14.161, lift = .026, yaw = 90})
    local mark = hall:place("story_nachtfalter", {x = -10.386, z = -14.76, lift = 3.01, yaw = 90})
    light(mark, 0, -.22, .58, 4.6, 0xe841af, 1.28)
    hall:place("motel_beistelltisch", {x = -8.61, z = -12.87, lift = .026})
    hall:place("polizei_transportkoffer", {x = -8.61, z = -12.87, lift = .583, yaw = 76})
    hall:place("polizei_schreibtisch", {x = -2.53, z = -14.4, lift = .026})
    hall:place("polizei_drehstuhl", {x = -2.53, z = -15.5, lift = .026})
    hall:place("polizei_stuhl", {x = -2.27, z = -13.1, yaw = 189, lift = .026})
    local case = hall:place("story_schimmer", {x = -2.7, z = -14.4, lift = .787, yaw = 10})
    light(case, 0, .68, 0, 3.69, 0x9d61fe, 1.56)
    hall:place("polizei_funkgeraet", {x = -1.86, z = -14.58, lift = .787, yaw = 137})
    hall:place("baudi_markt_stammtisch", {x = -6.89, z = -11.142, lift = .026, yaw = 180})
    hall:row("story_schimmer", {x = -7.78, z = -11.23, yaw = 180, lift = .799, count = 3, dx = .889})
    hall:row("polizei_schliessfach", {x = 3.84, z = -11.04, yaw = 180, lift = .026, count = 4, dx = -.61})
end

return function(objects, origin, light)
    for _, model in ipairs({"story_mondrad", "story_sternpult", "story_nachtfalter", "story_schimmer", "story_stofflager"}) do
        if not objects.library[model] then objects:define(model, {range = 42}) end
    end
    local site = objects:group(origin)
    local hall = interior(site, "story_faerberei", {x = 7.6, yaw = 90})
    mill(hall, light)
    night(hall, light)
    site:place("ganghof_schlot", {x = -4.5, z = -13.23, yaw = 90})
    site:place("ganghof_haspel", {x = 10.36, z = -7.471, yaw = 135})
    site:row("ganghof_haspel", {x = 9.72, z = 5.12, count = 3, dz = 1.29, yaw = 76})
    site:row("eigenheim_duenengras", {x = 8.57, z = 5.91, count = 2, dz = 3.31, yaw = 91})
    site:row("eigenheim_duenengras", {x = 8.55, z = -5.45, count = 3, dz = -3.28, yaw = 87})
    site:place("eigenheim_duenengras", {x = 3.21, z = -11.29, yaw = -4})
    site:place("ganghof_fahrrad", {x = 8.493, z = -4.47, yaw = 103})
end
