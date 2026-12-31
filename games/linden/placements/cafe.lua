local Seats = require("games.linden.seats")
local barTop, tableTop = 1.08, 0.779

local function flowers(site, x, z, y)
    site:place("blumenvase", {x = x, z = z, lift = y})
    site:place("tulpen", {x = x, z = z, lift = y + 0.084})
end

local function planter(site, x, z)
    site:place("pflanzkuebel", {x = x, z = z})
    site:place("zitrusbaum", {x = x, z = z, lift = 0.55})
end

local function bistro(site, x, z, leftCup)
    site:place("bistrotisch", {x = x, z = z})
    for _, side in ipairs({-1, 1}) do
        local cup = side == -1 and leftCup or "cappuccino"
        site:place("bugholzstuhl", {x = x + side * Seats.chairOffset, z = z, yaw = -90 * side})
        site:place(cup, {x = x + side * 0.34, z = z - side * 0.08, lift = tableTop, yaw = 90 * side})
    end
    flowers(site, x, z - 0.17, tableTop)
end

local function breakfast(site, x, z)
    bistro(site, x, z)
    site:place("dessertteller", {x = x, z = z + 0.21, lift = tableTop})
    site:place("croissant", {x = x, z = z + 0.21, lift = tableTop + 0.012, yaw = 26})
end

local function afterBreakfast(site, x, z)
    bistro(site, x, z, "linde_tasse_leer")
    site:place("linde_serviette", {x = x, z = z + 0.21, lift = tableTop, yaw = -16})
    site:place("linde_kruemel", {x = x + 0.19, z = z + 0.235, lift = tableTop, yaw = -31})
end

local function water(site, x, z)
    bistro(site, x, z)
    site:place("linde_untersetzer", {x = x, z = z + 0.21, lift = tableTop, yaw = -11})
    site:place("linde_wasserglas", {x = x + 0.014, z = z + 0.198, lift = tableTop + 0.004, yaw = 24})
end

local function storefront(site)
    site:place("schild_linde", {z = 0.39, lift = 3.18})
    site:place("aufsteller", {x = 2.15, z = 1.25, yaw = -14})
    site:place("ausleger", {x = -1.14, z = 0.30, lift = 2.11})
    for _, side in ipairs({-1, 1}) do
        site:place("markise", {x = side * 3.66, z = 0.29, lift = 2.46})
        planter(site, side * 5.72, 0.95)
        breakfast(site, side * 4.2, 2.65)
    end
end

local function cupboard(site, x, side)
    site:place("bogenschrank", {x = x, z = -10.38})
    local function stock(id, start, y, count, step)
        site:row(id, {x = x + side * start, z = -10.4, lift = y, count = count, dx = side * step})
    end
    stock("kaffeepaket", -0.75, 2.5885, 4, 0.23)
    stock("kaffeedose", 0.45, 2.5885, 2, 0.27)
    stock("kaffeedose", -0.73, 2.0895, 3, 0.36)
    stock("kaffeepaket", 0.26, 2.0895, 3, 0.24)
    stock("kaffeepaket", -0.72, 1.5905, 2, 0.27)
    stock("kaffeedose", 0.03, 1.5905, 3, 0.34)
    stock("kaffeedose", 0.43, 1.0975, 2, 0.28)
end

local function tray(site, x, z)
    site:place("linde_tablett", {x = x, z = z, lift = barTop, yaw = -7})
    site:place("cappuccino", {x = x + 0.075, z = z + 0.01, lift = barTop + 0.009, yaw = 13})
end

local function bar(site)
    local width = 6.4 / 3
    site:row("tresenmodul", {x = 1.5 - width, z = -7.65, count = 3, dx = width})
    site:place("tortenvitrine", {x = -0.65, z = -7.59, lift = barTop})
    site:row("beerentarte", {x = -1.06, z = -7.54, lift = barTop + 0.15, count = 3, dx = 0.41})
    site:row("croissant", {x = -1.14, z = -7.49, lift = barTop + 0.441, count = 5, dx = 0.245})
    site:place("kasse", {x = 0.88, z = -7.52, lift = barTop, yaw = -14})
    tray(site, 1.66, -7.43)
    site:place("kaffeemuehle", {x = 2.37, z = -7.6, lift = barTop})
    site:place("siebtraeger", {x = 3.2, z = -7.65, lift = barTop})
    site:place("cappuccino", {x = 3.93, z = -7.46, lift = barTop})
    flowers(site, 4.34, -7.74, barTop)
    site:place("speisekarte", {x = 1.5, z = -10.75, lift = 1.73})
    cupboard(site, -1.42, 1)
    cupboard(site, 4.42, -1)
end

local function salon(site)
    breakfast(site, -3.75, -2.6)
    afterBreakfast(site, -3.75, -6.5)
    water(site, 4.35, -3)
    planter(site, -5.42, -10.02)
    planter(site, 5.5, -5.61)
    site:place("wanduhr", {x = -4.23, z = -10.77, lift = 2.19})
    for _, side in ipairs({-1, 1}) do
        site:place("bild_lindenkai", {x = side * 6.11, z = -2.56, lift = 1.52, yaw = -90 * side})
        site:place("bild_silbersee", {x = side * 6.11, z = -5.89, lift = 1.52, yaw = -90 * side})
    end
    for _, z in ipairs({-2.85, -6.85}) do
        site:row("pendelleuchte", {x = -3.75, z = z, lift = 2.48, count = 3, dx = 3.75})
    end
end

return function(world, origin)
    local site = world:group(origin or {x = 0, z = 0})
    site:place("cafe_linde", {})
    storefront(site)
    salon(site)
    bar(site)
end
