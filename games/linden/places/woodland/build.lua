local Grounds = require("games.linden.places.woodland.grounds")
local Lamps = require("games.linden.placements.lamps")
local builders = {
    saege = require("games.linden.places.woodland.mill"),
    rast = require("games.linden.places.woodland.kiosk"),
    wabe = require("games.linden.places.woodland.apiary"),
    farn = require("games.linden.places.woodland.theatre"),
    quelle = require("games.linden.places.woodland.clinic"),
}

-- Retain the character of each clearing after small loose props have faded.
local ranges = {
    wald_rundholz = 235, wald_rangbank = 235,
    wald_stock_gelb = 175, wald_stock_blau = 175, wald_wabengold = 175,
    wald_efeu = 255, wald_ranken = 255,
}

-- Author every ensemble from the traveller's perspective. The group faces back towards the road.
local function place(objects, plot)
    local target, lamps = plot.target, {}
    local group = objects:group({x = target.x, z = target.z, yaw = -math.deg(target.yaw)})
    local function put(id, x, z, yaw, lift, scale)
        local item = group:place(id, {x = x, z = z, yaw = yaw, lift = lift, scale = scale})
        item.fixed = true
        return item
    end
    local function light(item, dy, reach, color, power, forward, open)
        lamps[#lamps+1] = {
            x = item.x + item.s*(forward or 0), y = item.y + dy, z = item.z + item.c*(forward or 0),
            radius = reach, color = color, power = power, open = open,
        }
    end
    builders[target.id](put, light)
    return {x = plot.x, z = plot.z, rx = plot.rx, rz = plot.rz, target = target, lights = Lamps.all(lamps)}
end

return function(objects)
    for id, range in pairs(ranges) do
        local shape = objects.library[id] or objects:define(id, {})
        shape.range = range
    end
    local bench = objects.library.wald_rangbank
    bench.seats = bench.seats or {{x = -.485, z = .062}, {x = .485, z = .062}}
    objects.places = objects.places or {}
    for _, plot in ipairs(Grounds.sites) do
        objects.places[#objects.places+1] = place(objects, plot)
    end
end
