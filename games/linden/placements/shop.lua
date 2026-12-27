local stock = require("games.linden.placements.shop_stock")
local rooms = require("games.linden.placements.shop_rooms")

local function front(site)
    site:place("shop_schriftzug", {z = 0.30, lift = 2.891})
    site:place("shop_emblem", {z = 0.19, lift = 4.01})
    site:place("shop_ausleger", {x = -5.61, z = 0.27, lift = 2.34})
    site:place("shop_aufsteller", {x = -1.92, z = 1.49, yaw = 12, lift = 0.004})
    site:place("shop_oeffnungszeiten", {x = -1.916, z = 0.027, lift = 1.6})
    site:place("shop_fussmatte", {z = -0.74, lift = 0.011})
    site:row("shop_markise", {x = -3.43, z = 0.261, lift = 2.134, count = 2, dx = 6.86})
    site:row("shop_wandlampe", {x = -1.24, z = 0.265, lift = 1.81, count = 2, dx = 2.48})
    site:row("shop_blumenkasten", {x = -5.15, z = 0.8, lift = 0.004, count = 2, dx = 10.3})
    site:row("shop_strandblumen", {x = -5.15, z = 0.8, lift = 0.474, count = 2, dx = 10.3})
    site:place("shop_wegweiser", {z = -9.87, lift = 2.581})
end

local function checkout(site)
    local x, z = 3.28, -2.12
    site:place("shop_kassenmodul", {x = x, z = z, lift = 0.01})
    site:place("shop_kasse", {x = x + 0.57, z = z - 0.105, lift = 0.94})
    site:place("shop_kartenleser", {x = x + 0.66, z = z + 0.234, lift = 0.94, yaw = -12})
    site:place("shop_muesli", {x = x - 0.78, z = z, lift = 0.94, yaw = -14})
    site:place("shop_tee", {x = x - 0.47, z = z + 0.107, lift = 0.94, yaw = 7})
    site:place("shop_milch", {x = x - 0.16, z = z - 0.079, lift = 0.94})
    site:place("shop_papiertuete", {x = x + 0.945, z = z - 0.082, lift = 0.94})
    site:place("shop_hocker", {x = x + 0.57, z = z - 1.16, lift = 0.01})
    site:place("shop_korbstation", {x = -1.63, z = -0.742, lift = 0.01})
    site:place("shop_warenkorb", {x = -1.63, z = -0.742, lift = 0.57})
end

local function crate(site, fruit, x, z, step)
    site:place("shop_obstkiste", {x = x, z = z, lift = 0.81})
    for tier = 0, 1 do
        for row = 0, 2 - tier do
            site:row(fruit, {
                x = x - (2 - tier / 2) * 0.119, z = z + (row - 1 + tier / 2) * 0.119,
                lift = 0.836 + tier * step, yaw = 71 * row + tier * 41, count = 5 - tier, dx = 0.119,
            })
        end
    end
    for _, side in ipairs({-1, 1}) do
        site:place("shop_kilopreis", {x = x, z = z + 0.23 * side, lift = 0.9, yaw = side < 0 and 180 or 0})
    end
end

local function produce(site)
    local x, z = -3.515, -1.125
    site:place("shop_obststand", {x = x, z = z, lift = 0.01})
    crate(site, "shop_apfel", x - 0.718, z, 0.069)
    crate(site, "shop_birne", x, z, 0.081)
    crate(site, "shop_orange", x + 0.718, z, 0.072)
    site:row("shop_obstkiste", {x = x - 0.36, z = z, lift = 0.204, count = 2, dx = 0.72})
end

local function lighting(site)
    local lights = {}
    for _, z in ipairs({-2.46, -7.54}) do
        for _, x in ipairs({-3.63, 0, 3.63}) do
            local lamp = site:place("shop_pendelleuchte", {x = x, z = z, lift = 2.456})
            lights[#lights + 1] = {x = lamp.x, y = lamp.y, z = lamp.z}
        end
    end
    return lights
end

-- Local origin at the front threshold. All positions are in metres, all input yaws in degrees.
return function(objects, origin)
    local site = objects:group(origin)
    local stool = objects.library.shop_hocker or objects:define("shop_hocker", {})
    stool.seats = stool.seats or {{z = 0}}
    site:place("shop_laden", {})
    front(site)
    site:place("shop_bild_hafen", {x = 5.587, z = -3.32, lift = 1.617, yaw = -90})
    site:place("shop_bild_deich", {x = -5.587, z = -3.32, lift = 1.617, yaw = 90})
    stock.aisles(site)
    checkout(site)
    produce(site)
    local lights = lighting(site)
    rooms(site, lights)
    return lights
end
