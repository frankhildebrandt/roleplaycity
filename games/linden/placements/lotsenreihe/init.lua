local Doors = require("games.linden.placements.lotsenreihe.doors")
local Home = require("games.linden.placements.lotsenreihe.home")
local Row = require("games.linden.placements.lotsenreihe.row")
local Twins = require("games.linden.placements.lotsenreihe.twins")
local Gardens = require("games.linden.placements.lotsenreihe.gardens")
local Lamps = require("games.linden.placements.lamps")

local function seats(objects)
    local function register(id, points)
        local shape = objects.library[id] or objects:define(id, {})
        shape.seats = shape.seats or points
    end
    register("lotsen_dreier", {{x = -.81, z = .133}, {z = .133}, {x = .81, z = .133}})
    register("lotsen_deckstuhl", {{z = .043}})
    register("lichtflut_sofa", {{x = -.42, z = .097}, {x = .42, z = .097}})
    register("motel_sessel", {{z = .045}})
    register("motel_bank", {{x = -.44, z = .055}, {x = .44, z = .055}})
    register("kneipe_barhocker", {{z = .052}})
    register("restaurant_stuhl", {{z = .035}})
    register("polizei_drehstuhl", {{z = .0725}})
    register("polizei_wc", {{z = .116}})
end

-- Shell coordinates are measured from the centre of each front wall.
local function assemble(objects, origin, post, furnish, homes)
    local base = origin.lift or 0
    local street, lights = objects:group(origin), {}
    seats(objects)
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
