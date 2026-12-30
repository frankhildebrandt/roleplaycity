-- Glutmöwe. The centre of the double door is the origin. Local -Z leads into the kitchen.
local Lamps = require("games.linden.placements.lamps")
local Sliding = require("games.linden.placements.schiebetueren")
local restaurant = require("games.linden.placements.restaurant")
local Dining = require("games.linden.placements.pizzeria.dining")
local kitchen = require("games.linden.placements.pizzeria.kitchen")
local rooms = require("games.linden.placements.pizzeria.rooms")
local cellar = require("games.linden.placements.pizzeria.cellar")

local function entrance(site, light)
    site:place("pizzeria_haus", {})
    local sign = site:place("pizzeria_schild", {z = .711, lift = 4.016})
    light(sign, .51, 3.49, .67, 0xffcb82, .96)
    site:place("pizzeria_moewe", {z = .601, lift = 5.572})
    site:place("pizzeria_tafel", {x = 2.353, z = 1.822, yaw = -17})
    for _, side in ipairs({-1, 1}) do
        local canopy = site:place("pizzeria_markise", {x = side*5.291, z = .241, lift = 3.567})
        light(canopy, -1.21, 4.6, .69, 0xffbf67, 1.51)
        local lamp = site:place("restaurant_laterne", {x = side*1.651, z = .197, lift = 1.859})
        light(lamp, .29, 4.26, .68, 0xffc661, .571)
        for _, x in ipairs({5.051, 8.512}) do
            site:place("pflanzkuebel", {x = x*side, z = .941})
            site:place("zitrusbaum", {x = x*side, z = .941, lift = .54, yaw = x*33})
        end
    end
end

local function partitions(site)
    site:place("pizzeria_ausbau", {})
    local function door(name, x, depth, travel)
        Sliding.place(site, "pizzeria_tuer", {x = x, z = -depth, lift = .012}, travel)
        site:place("pizzeria_schild_" .. name, {x = x, z = .168-depth, lift = 2.864})
    end
    door("wc", -7.95, 7.30, 1.241)
    door("kueche", -2.98, 7.30, 1.27)
    door("kuehlraum", -2.83, 11.80, 1.27)
    door("umkleide", 3.40, 11.80, -1.27)
    door("buero", 5.75, 11.80, 1.27)
    site:place("pizzeria_schild_keller", {x = -5, z = -7.132, lift = 2.93})
end

return function(objects, origin)
    restaurant(objects)
    local bench = objects.library.polizei_umkleidebank or objects:define("polizei_umkleidebank", {})
    bench.seats = bench.seats or {{x = -.478, z = .08}, {x = .478, z = .08}}
    local site = objects:group(origin)
    local lights = {}
    local function light(item, height, radius, power, color, forward)
        local d = forward or 0
        lights[#lights + 1] = {
            x = item.x + d*item.s, y = item.y + height*item.scale, z = item.z + d*item.c,
            radius = radius, power = power, color = color, fire = item.shape.id == "pizzeria_ofen",
        }
    end
    entrance(site, light)
    partitions(site)
    Dining.room(site, light)
    kitchen(site, light)
    rooms(site, light)
    cellar(objects, origin, light)
    return Lamps.all(lights, 0xffc580)
end
