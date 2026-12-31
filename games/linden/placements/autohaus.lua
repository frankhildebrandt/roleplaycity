local rooms = require("games.linden.placements.autohaus.raeume")
local floor, paving = 0.012, 0.009

local function planter(site, x, z, lift)
    site:place("autohaus_kuebel", {x = x, z = z, lift = lift})
    site:place("autohaus_strandhafer", {x = x, z = z, lift = lift + 0.7065})
end

local function forecourt(site)
    for _, z in ipairs({2, 6}) do
        site:row("autohaus_pflaster", {x = -22, z = z, dx = 4, count = 13})
    end
    site:row("autohaus_pflaster", {x = -22, z = -2, dx = 4, count = 2})
    for _, x in ipairs({14, 18}) do
        site:row("autohaus_pflaster", {x = x, z = -2, dz = -4, count = 4})
    end
    site:place("autohaus_stele", {x = 11.6, z = 4.65, yaw = -12, lift = paving})
    for _, s in ipairs({-1, 1}) do
        planter(site, s * 2.67, 1.12, paving)
        planter(site, s * 11.45, 0.96, paving)
    end
    site:place("autohaus_fassadenschild", {z = 0.263, lift = 3.58})
    site:place("autohaus_hafenuhr", {z = 0.16, lift = 5})
end

local function advice(site, x, z)
    site:place("autohaus_teppich", {x = x, z = z, lift = floor})
    local rug = floor + 0.007
    site:place("autohaus_beratungstisch", {x = x, z = z, lift = rug})
    for _, s in ipairs({-1, 1}) do
        site:place("autohaus_sessel", {x = x + s, z = z, yaw = -90 * s, lift = rug})
    end
    site:place("autohaus_sessel", {x = x, z = z - 1, lift = rug})
    local top = rug + 0.761
    site:place("autohaus_polstermusterbuch", {x = x - 0.05, z = z - 0.175, yaw = -8, lift = top})
    site:place("autohaus_lackfaecher", {x = x + 0.06, z = z + 0.282, yaw = 23, lift = top})
end

local function reception(site)
    site:place("autohaus_verkaufstheke", {z = -11.85, lift = floor})
    site:place("autohaus_sessel", {x = -0.91, z = -13, lift = floor})
    site:place("autohaus_terminal", {x = -0.91, z = -11.82, lift = floor + 1.08})
    site:place("autohaus_auftragsmappe", {x = 1.02, z = -11.872, yaw = -8, lift = floor + 0.806})
    site:place("autohaus_schluessel", {x = 1.36, z = -11.76, yaw = 12, lift = floor + 0.806})
    site:place("autohaus_wandbild", {z = -15.814, lift = 1.386})
    for _, side in ipairs({-1, 1}) do
        local x = side * 2.95
        site:place("autohaus_prospektstaender", {x = x, z = -9, lift = floor})
        for _, shelf in ipairs({0.506, 0.861, 1.216}) do
            site:row("autohaus_prospekt", {x = x - 0.112, z = -8.922, lift = floor + shelf, dx = 0.224, count = 2})
        end
        planter(site, side * 3.55, -14.67, floor)
    end
end

local function showroom(site)
    site:place("autohaus_fahrzeugpodest", {x = -6.66, z = -4.68, yaw = 34, lift = floor})
    site:place("autohaus_kuestenwagen", {x = -6.66, z = -4.68, yaw = 34, lift = floor + 0.184})
    site:place("autohaus_preisaufsteller", {x = -3.51, z = -2.8, yaw = 45, lift = floor})
    site:place("autohaus_felgendisplay", {x = -9.83, z = -15.25, lift = floor})
    site:place("autohaus_lackwand", {x = -7.16, z = -15.25, lift = floor})
    planter(site, -10.73, -13.91, floor)
    planter(site, -10.89, -6.7, floor)
    planter(site, 10.83, -1.17, floor)
    advice(site, 6.65, -4.13)
    advice(site, -6.65, -10.54)
end

local function handover(site)
    site:place("autohaus_uebergabefeld", {x = 7.24, z = -11.5, yaw = 90, lift = floor})
    site:place("autohaus_kuestenwagen", {x = 7.24, z = -11.5, yaw = 90, lift = floor + 0.009})
    site:place("autohaus_schleife", {x = 6.77, z = -11.5, yaw = 44, lift = floor + 0.009 + 1.495})
    site:place("autohaus_uebergabeschild", {x = 12.06, z = -11.5, yaw = 90, lift = 3.444})
    site:place("autohaus_uebergabeschild", {x = 8.19, z = -15.819, lift = 2.21})
    planter(site, 10.63, -8, floor)
end

-- The origin is the centre of the entrance. Leave terrain height and yaw to the object group.
return function(objects, origin)
    for id, offset in pairs({autohaus_sessel = 0.0725, polizei_drehstuhl = 0.0725, polizei_wc = 0.116}) do
        local shape = objects.library[id] or objects:define(id, {})
        shape.seats = shape.seats or {{z = offset}}
    end
    local site = objects:group(origin)
    site:place("autohaus_halle", {})
    forecourt(site)
    showroom(site)
    reception(site)
    handover(site)
    rooms(site, floor, planter)
    for _, z in ipairs({-4, -12}) do
        site:row("autohaus_ringlicht", {x = -6.65, z = z, lift = 3.24, dx = 6.65, count = 3})
    end
    return site
end
