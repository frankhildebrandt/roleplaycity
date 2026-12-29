-- The courtyard is the standard building. A short list retains the original six-metre row.
local courtyard = require("games.linden.placements.motel.courtyard")
local Rooms = require("games.linden.placements.motel.rooms")
local lighting = require("games.linden.placements.motel.lights")

local function prepare(objects)
    local function register(id, seats)
        local model = objects.library[id] or objects:define(id, {})
        model.seats = model.seats or seats
    end
    for _, id in ipairs({"motel_strandrose", "motel_wandleuchte"}) do
        if not objects.library[id] then objects:define(id, {range = 90}) end
    end
    register("motel_sessel", {{z = .045}})
    register("motel_bank", {{x = -.44, z = .055}, {x = .44, z = .055}})
end

local function endWall(site, x, side)
    site:place("motel_wappen", {x = x + side*.059, z = -3.55, yaw = side*90, lift = 1.965})
    site:place("motel_namenszug", {x = x + side*.053, z = -3.55, yaw = side*90, lift = .824, scale = 1.17})
end

local function row(objects, origin, variants)
    local site = objects:group(origin)
    site:place("motel_rezeption", {})
    site:place("motel_leuchtschild", {x = -5.85, z = 5.85, yaw = 10})
    site:place("motel_wappen", {z = .234, lift = 3.893})
    site:place("motel_rezeptionsschild", {z = 2.61, lift = 2.625})
    Rooms.lobby(site, #variants)
    endWall(site, -3, -1)
    endWall(site, #variants * 6 + 3, 1)
    site:row("motel_aussengang", {count = #variants + 1, dx = 6})
    site:row("motel_stuetze", {x = -3, z = 2.197, count = #variants + 2, dx = 6})
    for i, variant in ipairs(variants) do
        local bay = site:place("motel_zimmer", {x = i*6})
        local room = objects:group({x = bay.x, z = bay.z, yaw = origin.yaw})
        Rooms.furnish(room, i, variant)
    end
end

return function(objects, origin, variants)
    if variants then
        local n = #variants
        assert(n == 20 or (n >= 1 and n <= 6), "Expected 20 rooms or one to six for a short row")
        for i = 1, n do
            local v = variants[i]
            assert(v == "duene" or v == "reede" or v == "koje", "Unknown motel room variant")
        end
    end
    local first = #objects.all + 1
    prepare(objects)
    local build = variants and #variants <= 6 and row or courtyard
    build(objects, origin, variants)
    return lighting(objects, first)
end
