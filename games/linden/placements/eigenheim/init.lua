local Doors = require("games.linden.placements.eigenheim.doors")
local Cottage = require("games.linden.placements.eigenheim.cottage")
local Villa = require("games.linden.placements.eigenheim.villa")
local Garden = require("games.linden.placements.eigenheim.garden")
local lighting = require("games.linden.placements.eigenheim.lighting")
local seating = require("games.linden.placements.seating")

-- Keep all furnishings relative to the finished floor. The garden starts on bare ground.
local function home(id, furnish)
    return function(objects, origin)
        local site, base = objects:group(origin), origin.lift or 0
        local first = #objects.all + 1
        local function place(model, x, z, yaw, lift, scale)
            return site:place(model, {x = x, z = z, yaw = yaw, lift = base+.012+(lift or 0), scale = scale})
        end
        seating(objects, {"eigenheim_samtsofa", "eigenheim_leinensofa", "eigenheim_flechtstuhl",
                          "eigenheim_terrassensessel", "restaurant_stuhl", "polizei_wc", "motel_wc", "motel_sessel",
                          "klint_wohn_leinensofa", "klint_wohn_sessel", "motel_bank"})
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
