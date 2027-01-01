local Doors = require("games.linden.placements.moewenhof.doors")
local court = require("games.linden.placements.moewenhof.court")
local front = require("games.linden.placements.moewenhof.front")
local rear = require("games.linden.placements.moewenhof.rear")
local Lamps = require("games.linden.placements.lamps")
local seating = require("games.linden.placements.seating")

-- Fixtures and loose objects use the same local datum on the 12 mm finished floor.
return function(objects, origin)
    local site, lamps = objects:group(origin), {}
    local base = origin.lift or 0
    local floor = base + .012
    local function place(id, x, z, yaw, lift, scale)
        return site:place(id, {x = x, z = z, yaw = yaw, lift = floor+(lift or 0), scale = scale})
    end
    local function light(item, dy, dz, range, colour, power, open)
        lamps[#lamps+1] = {
            x = item.x+item.s*dz, y = item.y+dy, z = item.z+item.c*dz,
            radius = range, color = colour, power = power, open = open,
        }
    end
    seating(objects, {"polizei_wc", "polizei_drehstuhl", "motel_sessel", "restaurant_stuhl", "bugholzstuhl",
                      "lichtflut_sofa", "moewenhof_sofa", "bank", "motel_bank"})
    site:place("moewenhof_haus", {lift = base})
    for _, id in ipairs({"moewenhof_nummern", "moewenhof_gardinen"}) do
        if not objects.library[id] then objects:define(id, {range = 90}) end
        site:place(id, {lift = base})
    end
    Doors.place(site, floor)
    court(place, light)
    front(place, light)
    rear(place, light)
    return Lamps.all(lamps)
end
