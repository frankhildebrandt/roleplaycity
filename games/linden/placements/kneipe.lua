-- Anchor the complete pub at the middle of the front threshold. All dimensions are metres.
local Lamps = require("games.linden.placements.lamps")
local seating = require("games.linden.placements.seating")
local annex = require("games.linden.placements.kneipe_anbau")
local tableTop, barTop, guestTop = 0.776, 1.056, 0.81

local function planter(site, x, z)
    site:place("kneipe_pflanzfass", {x = x, z = z})
    site:place("kneipe_strandhafer", {x = x, z = z, lift = 0.51})
end

local function building(site)
    site:place("kneipe_haus", {})
    site:place("kneipe_hausschild", {z = 0.306, lift = 3.78})
    site:place("kneipe_wappen", {z = 0.278, lift = 5.12})
    site:place("kneipe_ausleger", {x = -5.38, z = 0.208, lift = 3.14})
    for _, s in ipairs({-1, 1}) do
        site:place("kneipe_tuer", {x = s * 1.017, z = -0.14, yaw = 90})
        site:place("kneipe_wetterdach", {x = s * 3.48, z = 0.178, lift = 3.078})
        site:place("kneipe_wimpelkette", {x = s * 2.5, z = -4.64, lift = 3.107})
        planter(site, s * 5.27, 0.687)
    end
end

local function drink(site, x, z, y, id, yaw)
    site:place("kneipe_bierdeckel", {x = x, z = z, lift = y, yaw = yaw})
    site:place(id, {x = x, z = z, lift = y + 0.0045, yaw = yaw})
end

local function dresser(site, x, s)
    site:place("kneipe_regal", {x = x, z = -9.159})
    local function stock(id, start, height, count, step)
        site:row(id, {x = x + s * start, z = -9.155, lift = height, dx = s * step, count = count})
    end
    stock("kneipe_kaigold", -0.54, 0.98, 3, 0.173)
    stock("kneipe_wasserglas", 0.096, 0.98, 5, 0.125)
    stock("kneipe_sanddorn", -0.537, 1.46, 4, 0.15)
    stock("kneipe_roter_priel", 0.211, 1.46, 3, 0.167)
    stock("kneipe_kaigold", -0.55, 1.94, 5, 0.151)
    stock("kneipe_roter_priel", 0.35, 1.94, 2, 0.193)
    stock("kneipe_wasserglas", -0.508, 2.42, 6, 0.204)
end

local function bar(site)
    site:row("kneipe_tresen", {x = -2.55, z = -6.66, count = 3, dx = 1.8})
    site:place("kneipe_tresenecke", {x = 2.4, z = -6.66})
    site:place("kneipe_tresen_kurz", {x = 2.4, z = -7.56, yaw = 90})
    site:row("kneipe_barhocker", {x = -2.95, z = -5.76, yaw = 180, count = 4, dx = 1.4})
    site:place("kneipe_barhocker", {x = 3.34, z = -7.56, yaw = -90})
    site:place("kneipe_zapfanlage", {x = -0.75, z = -6.823, lift = barTop})
    site:place("kneipe_windlicht", {x = -3.19, z = -6.781, lift = barTop})
    site:place("kneipe_windlicht", {x = 2.209, z = -6.805, lift = barTop})
    site:row("kneipe_wasserglas", {x = 0.565, z = -6.888, lift = barTop, count = 3, dx = 0.15})
    site:place("kneipe_flaschenoeffner", {x = 1.53, z = -6.84, lift = barTop, yaw = -23})
    site:place("kneipe_kronkorken", {x = 1.399, z = -6.822, lift = barTop, yaw = 35})
    site:place("kneipe_kronkorken", {x = 1.451, z = -6.758, lift = barTop, yaw = -58})
    site:place("kneipe_kaigold", {x = -2.376, z = -6.817, lift = barTop, yaw = 26})
    site:place("kneipe_sanddorn", {x = -2.218, z = -6.777, lift = barTop, yaw = -15})
    site:place("kneipe_roter_priel", {x = -2.062, z = -6.802, lift = barTop, yaw = 6})
    drink(site, -2.824, -6.35, guestTop, "kneipe_pils", 16)
    drink(site, -1.44, -6.368, guestTop, "kneipe_wasserglas", -18)
    drink(site, 1.191, -6.372, guestTop, "kneipe_pils", -7)
    site:place("kneipe_wasserglas_benutzt", {x = 1.368, z = -6.397, lift = guestTop, yaw = -14})
    site:place("kneipe_bon", {x = 1.53, z = -6.37, lift = guestTop, yaw = 12})
    drink(site, 2.687, -7.555, guestTop, "kneipe_sanddorn", 90)
    site:place("kneipe_knabberschale", {x = 0.092, z = -6.369, lift = guestTop})
    site:place("kneipe_getraenkekarte", {x = -0.75, z = -9.434, lift = 1.937})
    dresser(site, -2.55, 1)
    dresser(site, 1.05, -1)
    site:place("kneipe_rettungsring", {x = 3.843, z = -9.469, lift = 1.95})
    planter(site, 5.176, -8.977)
end

local function tables(site)
    site:place("kneipe_stammtisch", {x = 3.5, z = -2.16})
    site:place("kneipe_teppich", {x = 3.5, z = -2.16, lift = 0.012, yaw = 90})
    site:place("kneipe_windlicht", {x = 3.387, z = -2.16, lift = tableTop})
    site:place("kneipe_knabberschale", {x = 3.709, z = -2.16, lift = tableTop})
    site:place("kneipe_fasstisch", {x = -3.48, z = -2.16})
    site:place("kneipe_windlicht", {x = -3.48, z = -2.23, lift = tableTop})
    site:place("kneipe_kaigold", {x = -3.39, z = -1.93, lift = tableTop, yaw = 26})
    for _, s in ipairs({-1, 1}) do
        site:place("kneipe_polsterbank", {x = 3.5, z = -2.16 + s, yaw = s == 1 and 180 or 0})
        site:place("kneipe_barhocker", {x = -3.48 + s * 0.914, z = -2.16, yaw = -90 * s})
        drink(site, -3.48 + s * 0.316, -2.101, tableTop, "kneipe_pils", 90 * s)
        drink(site, 3.5 + s * 0.52, -2.409, tableTop, "kneipe_pils", 180)
        drink(site, 3.5 - s * 0.496, -1.864, tableTop, "kneipe_sanddorn", s * 9)
    end
    site:place("kneipe_kuestenbild", {x = 5.67, z = -4.8, lift = 1.926, yaw = -90})
    site:place("kneipe_stammschild", {x = 5.638, z = -4.8, lift = 1.086, yaw = -90})
end

local function darts(site)
    site:place("kneipe_dartscheibe", {x = -5.66, z = -4.8, lift = 1.73, yaw = 90})
    site:place("kneipe_tafel", {x = -5.66, z = -3.944, lift = 1.725, yaw = 90})
    site:place("kneipe_wurflinie", {x = -3.159, z = -4.8, lift = 0.012, yaw = 90})
    for _, point in ipairs({{0.036, 0.143}, {-0.057, 0.029}, {0.037, -0.079}}) do
        site:place("kneipe_dartpfeil", {x = -5.529, z = -4.8 + point[1], lift = 1.73 + point[2], yaw = 90})
    end
end

local function lighting(site, wing)
    local lamps = {}
    local function lamp(group, id, point, dy, dz, radius, power)
        local item = group:place(id, point)
        lamps[#lamps + 1] = {
            x = item.x + item.s * dz, y = item.y + dy, z = item.z + item.c * dz, radius = radius, power = power,
        }
    end
    for _, s in ipairs({-1, 1}) do
        lamp(site, "kneipe_wandlaterne", {x = s * 1.459, z = 0.141, lift = 2.196}, 0, 0.48, 3.4, 1.31)
    end
    for _, x in ipairs({-3.48, 0, 3.48}) do
        lamp(site, "kneipe_haengelampe", {x = x, z = -2.16, lift = 3.11}, -0.87, 0, 4.3, 0.94)
    end
    for _, x in ipairs({-2.95, -0.75, 1.45}) do
        lamp(site, "kneipe_haengelampe", {x = x, z = -6.72, lift = 3.11}, -0.87, 0, 4.25, 0.84)
    end
    for _, x in ipairs({0.77, 4.668}) do
        lamp(wing, "kneipe_haengelampe", {x = x, z = -0.97, lift = 3.085}, -0.87, 0, 3.5, 0.86)
    end
    for _, x in ipairs({0.855, 5.506}) do
        lamp(wing, "kneipe_haengelampe", {x = x, z = -3.286, lift = 3.085}, -0.87, 0, 3.65, 1.15)
    end
    lamp(wing, "kneipe_wandlaterne", {x = -1.445, z = -2.083, yaw = -90, lift = 2.189}, 0, 0.48, 3.4, 1.31)
    return Lamps.all(lamps, 0xffb55e)
end

return function(objects, origin)
    seating(objects, {"kneipe_barhocker", "kneipe_polsterbank"})
    local site = objects:group(origin)
    building(site)
    tables(site)
    bar(site)
    darts(site)
    local wing = annex(site, -4.48, -9.6, 0)
    return lighting(site, wing)
end
