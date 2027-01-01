local Doors = require("games.linden.placements.lotsenreihe.doors")
local Home = require("games.linden.placements.lotsenreihe.home")
local Row = require("games.linden.placements.lotsenreihe.row")
local Twins = require("games.linden.placements.lotsenreihe.twins")
local Gardens = require("games.linden.placements.lotsenreihe.gardens")
local Lamps = require("games.linden.placements.lamps")
local seating = require("games.linden.placements.seating")

-- Shell coordinates are measured from the centre of each front wall.
local function assemble(objects, origin, post, furnish, homes)
    local base = origin.lift or 0
    local street, lights = objects:group(origin), {}
    seating(objects, {"lotsen_dreier", "lotsen_deckstuhl", "lichtflut_sofa", "motel_sessel", "motel_bank",
                      "kneipe_barhocker", "restaurant_stuhl", "polizei_drehstuhl", "polizei_wc"})
    street:place(post, {lift = base})
    for _, home in ipairs(homes) do
        local name, x, lamp = unpack(home)
        local id = "lotsen_" .. name
        local house = street:place(id, {x = x, lift = base})
        local site = objects:group({x = house.x, z = house.z, yaw = origin.yaw})
        local inside = Home.new(site, base+.012, lights)
        Doors.place(site, id, inside.floor)
        furnish[name](inside)
        Gardens.thresholds(inside, Doors.entrances[id], lamp)
        Gardens[name](inside)
    end
    return Lamps.all(lights)
end

local function row(objects, origin)
    return assemble(objects, origin, "lotsen_reihenpost", Row, {
        {"kutter", -8.4, 1.143}, {"boje", 0, 1.143}, {"brise", 9.2, -1.143},
    })
end

local function twins(objects, origin)
    return assemble(objects, origin, "lotsen_villenpost", Twins, {
        {"fjord", -4.5, -1.143}, {"sund", 9.3, 1.143},
    })
end

return {lotsenreihe = row, zwillingshaus = twins}
