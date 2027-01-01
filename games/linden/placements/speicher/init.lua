local Doors = require("games.linden.placements.speicher.doors")
local public = require("games.linden.placements.speicher.public")
local production = require("games.linden.placements.speicher.production")
local lighting = require("games.linden.placements.speicher.lights")
local seating = require("games.linden.placements.seating")

return function(objects, origin)
    local site = objects:group(origin)
    local base = origin.lift or 0
    local floor = base + .012
    local function put(id, x, z, yaw, lift, scale)
        return site:place(id, {x = x, z = z, yaw = yaw, lift = floor + (lift or 0), scale = scale})
    end
    seating(objects, {"polizei_drehstuhl", "polizei_stuhl", "polizei_wc", "krankenhaus_hocker", "kneipe_polsterbank"})
    site:place("speicher_haus", {lift = base})
    site:place("speicher_ausbau", {lift = base})
    site:place("speicher_schilder", {lift = base})
    site:place("speicher_schild", {z = .335, lift = base + 2.953})
    for _, x in ipairs({-3.36, 3.36}) do
        site:place("kneipe_pflanzfass", {x = x, z = .899, lift = base})
        site:place("kneipe_strandhafer", {x = x, z = .899, lift = base + .51})
    end
    Doors.place(site, floor)
    public(put)
    production(put)
    return lighting(put)
end
