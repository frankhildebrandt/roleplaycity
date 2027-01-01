local Doors = require("games.linden.placements.eigenheim.doors")
local Cottage = require("games.linden.placements.eigenheim.cottage")
local Villa = require("games.linden.placements.eigenheim.villa")
local Garden = require("games.linden.placements.eigenheim.garden")
local lighting = require("games.linden.placements.eigenheim.lighting")

local function seating(objects)
    local function register(id, seats)
        local shape = objects.library[id] or objects:define(id, {})
        shape.seats = shape.seats or seats
    end
    register("eigenheim_samtsofa", {{x = -.425, z = .097}, {x = .425, z = .097}})
    register("eigenheim_leinensofa", {{x = -.812, z = .097}, {z = .097}, {x = .812, z = .097}})
    register("eigenheim_flechtstuhl", {{z = .046}})
    register("eigenheim_terrassensessel", {{z = .076}})
    register("restaurant_stuhl", {{z = .035}})
    register("polizei_wc", {{z = .116}})
    register("motel_wc", {{z = .11}})
    register("motel_sessel", {{z = .045}})
    register("klint_wohn_leinensofa", objects.library.eigenheim_leinensofa.seats)
    register("klint_wohn_sessel", objects.library.motel_sessel.seats)
    register("motel_bank", {{x = -.44, z = .055}, {x = .44, z = .055}})
end

-- Keep all furnishings relative to the finished floor. The garden starts on bare ground.
local function home(id, furnish)
    return function(objects, origin)
        local site, base = objects:group(origin), origin.lift or 0
        local first = #objects.all + 1
        local function place(model, x, z, yaw, lift, scale)
            return site:place(model, {x = x, z = z, yaw = yaw, lift = base+.012+(lift or 0), scale = scale})
        end
        seating(objects)
        site:place("eigenheim_" .. id, {lift = base})
        Doors.place(site, id, base)
        furnish(place)
        Garden[id](site, base)
        return lighting(objects.all, first)
    end
end

return {
    deichhaus = home("deichhaus", Cottage),
    kuestenvilla = home("kuestenvilla", Villa),
}
