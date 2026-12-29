local Lamps = require("games.linden.placements.lamps")
local Sliding = require("games.linden.placements.schiebetueren")
local sales = require("games.linden.placements.zweitfaden.sales")
local rooms = require("games.linden.placements.zweitfaden.rooms")

local function seats(objects)
    for id, z in pairs({polizei_wc = .116, polizei_drehstuhl = .0725, mode_haus_bank = .04}) do
        local shape = objects.library[id] or objects:define(id, {})
        shape.seats = shape.seats or {{z = z}}
    end
end

local function doors(site, floor)
    for _, x in ipairs({-7.1, -3.1, 1.07}) do
        Sliding.place(site, "zweitfaden_tuer", {x = x, z = -10.65, lift = floor}, 1.38)
    end
    -- The cabinet runs along the store side of the wall, leaving its back accessible from inside.
    Sliding.place(site, "zweitfaden_sortierregal", {x = 4.8, z = -13.45, yaw = -90, lift = floor}, -1.78)
end

local function lighting(place)
    local lights = {}
    local function light(item, dy, radius, power, open)
        lights[#lights + 1] = {
            x = item.x, y = item.y + dy, z = item.z, radius = radius, power = power, open = open,
        }
    end
    for _, x in ipairs({-5.25, 5.25}) do
        light(place("mode_haus_strahler", x, -1.05, 0, 3.438), -.17, 4.4, .58)
    end
    for _, z in ipairs({-3.52, -7.52}) do
        for _, x in ipairs({-6.55, -2.35, 2.35, 6.55}) do
            light(place("eigenheim_korbleuchte", x, z, 0, 3.588), -.90, 5.5, .47)
        end
    end
    for _, x in ipairs({-7.1, -3.1, 1.85, 7.07}) do
        light(place("mode_haus_raumlicht", x, -13.58, 0, 3.485), -.12, 5.12, .51)
    end
    light(place("mode_haus_strahler", 0, .09, 0, 2.744, .86), -.08, 4.35, .43, true)
    return Lamps.all(lights, 0xffdfaa)
end

return function(objects, origin)
    seats(objects)
    local site = objects:group(origin)
    local base = origin.lift or 0
    local floor = base + .012
    local function place(id, x, z, yaw, lift, scale)
        return site:place(id, {x = x, z = z, yaw = yaw, lift = floor + (lift or 0), scale = scale})
    end
    site:place("zweitfaden_haus", {lift = base})
    site:place("zweitfaden_schilder", {lift = base})
    site:place("zweitfaden_schriftzug", {z = .23, lift = base + 2.925})
    site:place("zweitfaden_schriftzug", {x = -9.26, z = -11.42, yaw = -90, lift = base + 1.68})
    for _, z in ipairs({-4.25, -11.42}) do
        site:place("krankenhaus_blumenkasten", {x = -9.61, z = z, yaw = -90, lift = base})
    end
    site:place("zweitfaden_ausleger", {x = -8.67, z = .127, lift = base + 2.27})
    site:place("zweitfaden_aufsteller", {x = 2.17, z = .695, yaw = -19, lift = base + .006})
    doors(site, floor)
    sales(place)
    rooms(place)
    return lighting(place)
end
