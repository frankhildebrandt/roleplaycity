-- Küstenschnitt. The origin is the centre of the 2.40 m opening, facing local +Z.
local Lamps = require("games.linden.placements.lamps")
local rooms = require("games.linden.placements.friseur.raeume")
local reception = require("games.linden.placements.friseur.empfang")

local function seats(objects)
    local function register(id, points)
        local model = objects.library[id] or objects:define(id, {})
        model.seats = model.seats or points
    end
    register("friseur_stuhl", {{z = 0.06}})
    register("friseur_waschplatz", {{z = 0.06}})
    register("friseur_wartebank", {{x = -0.79, z = 0.064}, {z = 0.064}, {x = 0.79, z = 0.064}})
    register("restaurant_stuhl", {{z = 0.035}})
    register("polizei_wc", {{z = 0.116}})
end

-- Keep the entrance rail and the full travel of both automatic leaves clear.
local function exterior(site, base)
    site:place("friseur_haus", {lift = base})
    site:place("friseur_schriftzug", {z = -0.101, lift = base + 3.246})
    site:place("friseur_wappen", {z = -0.132, lift = base + 4.358})
    site:row("friseur_markise", {x = -4.38, z = -0.443, lift = base + 2.6, dx = 8.76, count = 2})
    site:place("friseur_saeule", {x = -1.83, z = -0.279, lift = base + 0.987})
    site:place("friseur_angebot", {x = 1.83, z = -0.279, lift = base + 1.303, scale = 1.207})
end

-- The two rows face outwards. A stylist can reach each chair from behind or from either side.
local function stations(site, side, floor)
    local yaw, worktop = -90 * side, floor + 0.932
    for i, z in ipairs({-4.5, -6.45, -8.4}) do
        site:place("friseur_stuhl", {x = 4.8 * side, z = z, lift = floor, yaw = -yaw})
        site:place("friseur_konsole", {x = 6.638 * side, z = z, lift = floor, yaw = yaw})
        site:place("friseur_spiegel", {x = 6.663 * side, z = z, lift = floor + 1.01, yaw = yaw})
        site:place("friseur_werkzeug", {x = 6.31 * side, z = z, lift = worktop, yaw = yaw + i * 3})
        site:place("friseur_foehn", {x = 6.319 * side, z = z - 0.507 * side, lift = worktop, yaw = yaw})
        site:place("friseur_pflege", {x = 6.379 * side, z = z + 0.521 * side, lift = worktop, yaw = yaw})
    end
end

-- Leave a metre of working space between the trolleys and the chair backs.
local function trolley(site, side, z, floor)
    local yaw, x = -90 * side, 3.156 * side
    site:place("friseur_rollwagen", {x = x, z = z, lift = floor, yaw = yaw})
    site:place("friseur_tuecher", {x = x, z = z, lift = floor + 0.212, yaw = yaw})
    site:place("friseur_farbschale", {x = x, z = z, lift = floor + 0.868, yaw = yaw + 19})
end

local function backwash(site, side, floor)
    site:place("friseur_waschplatz", {x = side * 1.16, z = -10.56, lift = floor})
    local yaw, height = -90 * side, floor + 1.402
    site:place("friseur_wandbord", {x = 2.45 * side, z = -11.12, yaw = yaw, lift = height})
    for i, id in ipairs({"friseur_tuecher", "friseur_pflege", "friseur_tuecher"}) do
        site:place(id, {x = 2.274 * side, z = -10.706 - (i - 1) * 0.414, yaw = yaw, lift = height + 0.249})
    end
end

-- Use transformed fixture positions so light follows the terrain, lift and venue yaw.
local function lighting(site, base)
    local lamps = {}
    local function pendant(x, z)
        local item = site:place("friseur_leuchte", {x = x, z = z, lift = base + 2.58})
        lamps[#lamps + 1] = {x = item.x, y = item.y - 0.035, z = item.z, radius = 5.12, power = 0.51}
    end
    for _, x in ipairs({-1, 1}) do
        pendant(x * 3.77, -2.29)
        pendant(x * 4.62, -6.45)
        pendant(x * 4.65, -11.11)
    end
    pendant(0, -5.41)
    pendant(0, -10.73)
    return Lamps.all(lamps, 0xffdfae)
end

return function(objects, origin)
    seats(objects)
    local site = objects:group(origin)
    local base = origin.lift or 0
    local floor = base + 0.012
    exterior(site, base)
    reception(site, floor)
    site:place("friseur_intarsie", {z = -5.41, lift = floor})
    for _, side in ipairs({-1, 1}) do
        stations(site, side, floor)
        trolley(site, side, -5.475, floor)
        trolley(site, side, -7.425, floor)
        backwash(site, side, floor)
    end
    site:place("friseur_wandbild", {z = -12.704, lift = floor + 1.321})
    rooms(site, floor)
    return lighting(site, base)
end
