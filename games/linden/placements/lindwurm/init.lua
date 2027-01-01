-- Lindwurm pharmacy. The origin is the corner door, all rooms use the square frame of the house behind it.
local Lamps = require("games.linden.placements.lamps")
local Sliding = require("games.linden.placements.schiebetueren")
local sales = require("games.linden.placements.lindwurm.sales")
local rooms = require("games.linden.placements.lindwurm.rooms")
local plan = require("games.linden.island.atlas").targets.lindwurm
local floor = 0.012

local function seats(objects)
    for id, z in pairs({polizei_drehstuhl = .0725, mode_haus_bank = .04, krankenhaus_hocker = 0}) do
        local shape = objects.library[id] or objects:define(id, {})
        shape.seats = shape.seats or {{z = z}}
    end
end

local function entrance(corner, light)
    corner:place("lindwurm_schriftzug", {z = .06, lift = 2.83})
    for _, side in ipairs({-1, 1}) do
        local lantern = corner:place("restaurant_laterne", {x = side*1.7, z = .05, lift = 1.78})
        light(lantern, .29, 4.1, .58, .5)
        corner:place("pflanzkuebel", {x = side*1.86, z = .62})
        corner:place("zitrusbaum", {x = side*1.86, z = .62, lift = .54, yaw = side*40})
    end
end

return function(objects, origin)
    seats(objects)
    local lights = {}
    local function light(item, dy, radius, power, open)
        lights[#lights + 1] = {
            x = item.x, y = item.y + dy, z = item.z, radius = radius, power = power, open = open and true,
        }
    end
    local house = objects:group(plan.house)
    local function place(id, x, z, yaw, lift, scale)
        return house:place(id, {x = x, z = z, yaw = yaw, lift = floor + (lift or 0), scale = scale})
    end
    house:place("lindwurm_haus", {})
    entrance(objects:group(origin), light)
    house:place("lindwurm_ausleger", {x = -2.85, z = .06, lift = 2.42})
    Sliding.place(house, "lindwurm_tuer", {x = 1.5, z = -6.85, lift = floor}, -1.38)
    Sliding.place(house, "lindwurm_tuer", {x = 2.6, z = -5.5, yaw = -90, lift = floor}, 1.38)
    Sliding.place(house, "lindwurm_tuer", {x = -3.05, z = -7.85, yaw = -90, lift = floor}, -1.38)
    -- A small lamp marks the night hatch towards Marktgasse.
    light(house:place("restaurant_laterne", {x = -10.05, z = -7.72, yaw = -90, lift = 1.78}), .29, 3.4, .5, .5)
    sales(place, light)
    rooms(place, light)
    return Lamps.all(lights, 0xffe0ac)
end
