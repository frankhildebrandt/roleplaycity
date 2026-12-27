local Doors = require("games.linden.placements.lichtflut.doors")
local Rooms = require("games.linden.placements.lichtflut.rooms")
local Production = require("games.linden.placements.lichtflut.production")
local Lamps = require("games.linden.placements.lamps")

local function seats(objects)
    local function register(id, points)
        local model = objects.library[id] or objects:define(id, {})
        model.seats = model.seats or points
    end
    register("lichtflut_sofa", {{x = -.42, z = .097}, {x = .42, z = .097}})
    register("polizei_drehstuhl", {{z = .0725}})
    register("polizei_stuhl", {{z = .0725}})
    register("polizei_wc", {{z = .116}})
    register("krankenhaus_hocker", {{}})
end

local function ceiling(site, base, light)
    local function strip(x, z, yaw, video)
        local item = site:place("lichtflut_lichtband", {x = x, z = z, yaw = yaw, lift = base+(video and 5.052 or 3.352)})
        light(item, -.15, 0, video and 7.3 or 4.9, video and 0xfff8ea or 0xffe6bc, video and .54 or .49)
    end
    local function cloud(x, z, yaw)
        local item = site:place("lichtflut_segel", {x = x, z = z, yaw = yaw, lift = base + 3.06})
        light(item, -.09, 0, 5.85, 0xffe4bc, .67)
    end
    for _, x in ipairs({-10.65, -6.33, -2.22, 2.26, 6.03, 10.1}) do strip(x, -2.54) end
    for _, x in ipairs({-9.16, -3.49, 2.21, 8.44}) do strip(x, -6.36) end
    for _, z in ipairs({-10.15, -15.34, -20.14}) do strip(0, z, 90) end
    strip(3, -9.1)
    strip(3, -12.35)
    strip(6.48, -10.95, 90)
    for _, x in ipairs({2.91, 7.05, 11.206}) do strip(x, -18.4, 90, true) end
    cloud(-8.75, -11.77)
    cloud(-8.75, -9.61)
    cloud(-3.06, -12.06, 90)
    cloud(10.6, -11.84, 90)
    for _, x in ipairs({-9.71, -4.92}) do
        cloud(x, -16.3)
        cloud(x, -20.18)
    end
end

-- Resolve fixtures in the same frame as the furniture, including offset softbox faces.
return function(objects, origin)
    local lights, site = {}, objects:group(origin)
    local base = origin.lift or 0
    local function place(id, x, z, yaw, lift)
        return site:place(id, {x = x, z = z, yaw = yaw, lift = base + .012 + (lift or 0)})
    end
    local function light(item, dy, dz, range, colour, power, open)
        lights[#lights+1] = {
            x = item.x+item.s*dz, y = item.y+dy, z = item.z+item.c*dz,
            radius = range, color = colour, power = power, open = open,
        }
    end
    seats(objects)
    site:place("lichtflut_haus", {lift = base})
    site:place("lichtflut_schilder", {lift = base})
    site:place("lichtflut_schriftzug", {z = 1.61, lift = base + 3.054})
    for _, side in ipairs({-1, 1}) do
        site:place("autohaus_kuebel", {x = side*3.47, z = .78, lift = base})
        site:place("autohaus_strandhafer", {x = side*3.47, z = .78, lift = base + .7065})
        local item = site:place("lichtflut_lichtband", {x = side*1.04, z = .87, lift = base + 2.944})
        light(item, -.12, .16, 5, 0xffdb9a, .63, true)
    end
    Doors.place(site, base+.012)
    Rooms.reception(place)
    Rooms.office(place, -10.62)
    Rooms.office(place, -6.36)
    Rooms.lounge(place)
    Rooms.kitchen(place)
    Rooms.wc(place, -8.55, -10.55)
    Rooms.wc(place, -11.65, -13.85)
    Production.control(place)
    Production.live(place)
    Production.mix(place)
    Production.store(place)
    Production.video(place, light)
    ceiling(site, base, light)
    return Lamps.all(lights)
end
