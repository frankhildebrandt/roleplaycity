local Lamps = require("games.linden.placements.lamps")
local Doors = require("games.linden.placements.gaengeviertel.doors")
local yards = require("games.linden.placements.gaengeviertel.yards")
local Rooms = require("games.linden.placements.gaengeviertel.rooms")

local function seats(objects)
    local function register(id, seats)
        local shape = objects.library[id] or objects:define(id, {})
        shape.seats = shape.seats or seats
    end
    register("bank", {{x = -.56, z = .0725}, {x = .56, z = .0725}})
    register("motel_sessel", {{z = .045}})
    register("lichtflut_sofa", {{x = -.42, z = .097}, {x = .42, z = .097}})
    register("restaurant_stuhl", {{z = .035}})
    register("polizei_wc", {{z = .116}})
    require("games.linden.placements.kneipe_sitze")(objects)
end

local function furnish(site, floor)
    return function(id, x, z, yaw, lift, scale)
        return site:place(id, {x = x, z = z, yaw = yaw, lift = floor+(lift or 0), scale = scale})
    end
end

-- Derive the frame for every interior from its shell, including the side-facing workshop.
return function(objects, origin)
    local site, lamps = objects:group(origin), {}
    local base = origin.lift or 0
    local floor = base+.024
    local function light(item, dy, forward, radius, colour, power, open)
        lamps[#lamps+1] = {
            x = item.x+item.s*forward, y = item.y+dy, z = item.z+item.c*forward,
            radius = radius, color = colour, power = power, open = open,
        }
    end
    local function house(name, x, z, yaw)
        local shell = site:place("ganghof_" .. name, {x = x, z = z, yaw = yaw, lift = base})
        local room = objects:group({x = shell.x, z = shell.z, yaw = math.deg(shell.yaw)})
        Doors[name](room, floor)
        Rooms[name](furnish(room, floor), light)
    end
    seats(objects)
    for _, id in ipairs({"pflaster", "schilder", "waesche", "lichterkette"}) do
        local model = "ganghof_" .. id
        if not objects.library[model] then objects:define(model, {range = 90}) end
    end
    yards(furnish(site, base), light)
    house("seilerei", -14.05, -20.8)
    house("blechwerk", 13.2, -25.3, -90)
    house("wohnhaus", 5.6, -30.4)
    return Lamps.all(lamps)
end
