local Lamps = require("games.linden.placements.lamps")
local targets = require("games.linden.places.fishery")
local approach = 8
local builders = {
    losflut = require("games.linden.places.fishery.auction"),
    westwacht = require("games.linden.places.fishery.rescue"),
    kielrauch = require("games.linden.places.fishery.smokehouse"),
    nullwelle = require("games.linden.places.fishery.radio"),
    kielbruch = require("games.linden.places.fishery.wrecks"),
}

-- Each arrival looks straight down an eight metre approach to the entrance.
local function build(objects, target)
    local group = objects:group({
        x = target.x + approach * math.sin(target.yaw), z = target.z - approach * math.cos(target.yaw),
        yaw = -math.deg(target.yaw),
    })
    local lamps = {}
    local function put(id, x, z, yaw, lift, scale)
        local item = group:place(id, {x = x, z = z, yaw = yaw, lift = lift, scale = scale})
        item.fixed = true
        return item
    end
    local function light(item, height, forward, radius, color, power, open, side)
        side = side or 0
        lamps[#lamps + 1] = {
            x = item.x + item.s * forward + item.c * side, z = item.z + item.c * forward - item.s * side,
            y = item.y + height,
            radius = radius, color = color, power = power, open = open,
        }
    end
    local width, depth = builders[target.id](put, light)
    local front = approach + 2
    local centre = (depth - front) / 2
    depth = depth + front
    local c, s = math.abs(group.c), math.abs(group.s)
    return {
        target = target, lights = Lamps.all(lamps),
        x = group.x - group.s * centre, z = group.z - group.c * centre,
        rx = (width * c + depth * s) / 2 + 1, rz = (width * s + depth * c) / 2 + 1,
    }
end

return function(objects)
    for _, id in ipairs({"fishery_losflut", "fishery_westgrund", "fishery_kielrauch"}) do
        local sign = objects.library[id] or objects:define(id, {})
        sign.range = 264
    end
    local bench = objects.library.fishery_rang or objects:define("fishery_rang", {})
    bench.seats = bench.seats or {{x = -1.635}, {x = -.545}, {x = .545}, {x = 1.635}}
    objects.places = objects.places or {}
    for _, target in ipairs(targets) do
        objects.places[#objects.places + 1] = build(objects, target)
    end
    require("games.linden.places.fishery.shore").markers(objects)
end
