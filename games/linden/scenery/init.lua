local Park = require("games.linden.klint.park")
local Port = require("games.linden.klint.ferry_port")
local Klint = require("games.linden.klint.city")
local street = require("games.linden.scenery.street")
local quayLantern = require("games.linden.scenery.city.quay_lantern")
local quayX, quayZ = 4.8, 8.6
local Streets = require("games.linden.scenery.streets")
local facade = require("games.linden.scenery.facade")
local yardside = require("games.linden.scenery.yardside")
local Terminal = require("games.linden.scenery.terminal")
local Booths = require("games.linden.payphone.booths")
local Stations = require("games.linden.scenery.stations")
local Berth = require("games.linden.berth")
local store = require("games.linden.scenery.shop")
local park = require("games.linden.scenery.park")
local Nature = require("games.linden.scenery.nature")
local Lawn = require("games.linden.scenery.nature.lawn")
local Ground = require("games.linden.scenery.ground")
local Buildings = require("games.linden.scenery.buildings")
local Lamps = require("games.linden.scenery.buildings.terrace.lamps")
local Plots = require("games.linden.scenery.plots")
local City = require("games.linden.scenery.city")
local Coast = require("games.linden.scenery.coast")
local Fixtures = require("games.linden.placements.lamps")
local Beacon = require("games.linden.scenery.beacon")
local Scanner = require("games.linden.klint.airport.scanner")
local WaterView = require("games.linden.diving.view")
local Dives = require("games.linden.scenery.dives")
local Corners = require("games.linden.scenery.corners")
local Cape = require("games.linden.places.cape.world")
local Gardens = require("games.linden.scenery.gardens")
local Traces = require("games.linden.scenery.traces")
local Walkways = require("games.linden.walkways.draw")
local Dockyards = require("games.linden.places.docks.scenery")
local Doors = require("games.linden.scenery.doors")
local Motion = require("games.linden.doors.motion")
local Homes = require("games.linden.klint.homes.access")
require("games.linden.aid.litter.draw")
local owns = require("games.linden.scenery.owns")
local Scenery = {
    fixedLights = true,
    cacheBytes = 128 * 1024 * 1024,
    door = Doors.new, drawDoor = Doors.draw,
    interior = require("games.linden.klint.interiors"),
    horizon = require("games.linden.scenery.horizon"),
    fixtures = require("games.linden.scenery.fixtures"),
    plumes = require("games.linden.scenery.plumes"),
    marks = require("games.linden.scenery.marks"),
    wake = require("games.linden.scenery.wake"),
    toppled = require("games.linden.scenery.toppled"),
    belongings = require("games.linden.ground.belongings"),
    street = require("games.linden.police.street_models"),
    outlook = require("games.linden.klint.clubs.outlook").from,
    trodden = require("games.linden.scenery.trodden"),
    wakes = require("games.linden.scenery.wakes"),
    heat = require("games.linden.scenery.heat"),
    moorings = require("games.linden.scenery.coast.moorings"),
    machines = require("games.linden.scenery.machines"),
    precipitation = require("games.linden.scenery.particles"),
    mirrors = require("games.linden.scenery.mirrors"),
    portraits = require("games.linden.scenery.nature.portraits").all,
}

function Scenery.beacon(renderer, player, climate)
    if player.state and (player.state.depth or 0) > 0 then return WaterView.lamp(renderer, player, climate) end
    Fixtures.flicker(renderer, climate.seconds)
    Beacon.light(renderer, player, climate)
    Scanner.light(renderer)
end

function Scenery.update(world, time, actors)
    if world.litters and actors then world.litters:follow(actors, time) end
    if world.objects then
        local previous = world.doorTime
        Motion.display(world, time)
        Homes.display(world, time, previous)
    end
    Scanner.update(world)
end

-- The level of the roadway around a place, or nothing on a hill. Kerbs and islands only rise above it, and whatever
-- lies beyond the edge of a quay is left out.
local function roadway(world, x, z)
    local here = world:height(x, z)
    local low, high = here, here
    for _, offset in ipairs({{-12, 0}, {12, 0}, {0, -12}, {0, 12}}) do
        local height = world:height(x + offset[1], z + offset[2])
        if height > here - 2 then low, high = math.min(low, height), math.max(high, height) end
    end
    return high - low <= 0.30 and low or nil
end

-- Only level streets can use a single reflected camera. Hills use a rough sky reflection.
function Scenery.reflection(world, player, climate)
    if not climate or climate.weather[4] <= 0.14 then return end
    if player.state and ((player.state.floor or 0) > 0 or player.state.depth) then return end
    return roadway(world, player.x, player.z)
end

-- Streets and squares of the quay and of Klint have no ground of their own to grow grass on.
function Scenery.lawn(cell)
    return cell.nature and cell.nature.terrain and Lawn.new(cell, Ground.color)
end

function Scenery.labelDetail(cell)
    return cell.quay and 0 or 1
end

function Scenery.tile(cell, detail)
    local g = Geometry.new()
    Port.draw(g, cell, detail)
    if cell.terminal then Terminal.draw(g, cell, detail) end
    if cell.station then Stations.draw(g, cell, cell.station, detail) end
    Booths.draw(g, cell, detail)
    Berth.draw(g, cell, detail)
    if cell.klint then
        Klint.draw(g, cell, detail)
    elseif cell.quay then
        street(g, cell, detail)
        if detail == 0 then
            for side = -1, 1, 2 do quayLantern(g, side*quayX, quayZ) end
        end
    else
        Nature.draw(g, cell, detail)
        City.draw(g, cell, detail)
        Coast.draw(g, cell, detail)
        Corners.draw(g, cell, detail)
        if cell.cape then cell.cape:draw(g, detail, cell.x, cell.z) end
        Gardens.draw(g, cell, detail)
        Walkways.tile(g, cell, detail)
        Dockyards.tile(g, cell, detail)
        for _, b in ipairs(cell.buildings) do
            local first = g:vertexCount()
            Buildings.draw(g, b, detail)
            g:wallUV(first, b.x, b.y, b.z, b.w, b.d)
        end
        for _, plot in ipairs(cell.plots) do Plots.draw(g, cell, plot, detail) end
    end
    Nature.stand(g, cell.planted or {}, cell, detail)
    Streets.draw(g, cell, detail)
    if cell.park then park(g, cell, detail) end
    Doors.frames(g, cell)
    for _, shop in ipairs(cell.shops) do
        facade(g, shop, cell, detail)
        yardside(g, shop, cell.seed + shop.index, detail)
        if not shop.fitted then store(g, shop, detail) end
        Lamps.drawQuay(g, shop, detail)
    end
    Traces.draw(g, cell, detail)
    g:upload()
    return g
end

-- Leave the daylight budget to furnished interiors. Outdoor glass follows the same level as its light.
local function outsideLights(renderer, cell, power)
    if cell.style == "park" then Park.lights(renderer, cell, power) end
    if cell.quay then
        for side = -1, 1, 2 do
            renderer:light(cell.x+side*quayX, 4.12, cell.z+quayZ, 8, 0xffe3a2, 1.24*power, true)
        end
    end
    Lamps.light(renderer, cell, power)
    if cell.station then Stations.lights(renderer, cell.station, power) end
    Berth.lights(renderer, cell, power)
    if cell.rack then Dives.lights(renderer, cell, power) end
    City.glow(renderer, cell, power)
    Corners.lights(renderer, cell, power)
    if cell.cape then Cape.lights(renderer, cell.cape, power) end
    Walkways.lights(renderer, cell, power)
end

-- Fixed fixtures depend only on the visible cells and the street lighting level.
function Scenery.lights(renderer, tiles, climate)
    Fixtures.collectFires(renderer)
    local power = climate and climate.lamps or 0
    City.lights(renderer, power)
    for _, tile in pairs(tiles) do
        local cell = tile.cell
        if cell.klint then
            Klint.lights(renderer, cell, power)
            Klint.slabs(renderer, cell)
        end
        if cell.quay then Lamps.quay(renderer, cell, power) end
        if power > 0 then outsideLights(renderer, cell, power) end
        Dockyards.lights(renderer, cell, power)
        for _, site in ipairs(cell.venues or {}) do
            if site.lights and owns(cell, site) then site.lights(renderer) end
        end
    end
end

function Scenery.labels(fonts, cell, open, world)
    Port.label(fonts, cell)
    if cell.klint then return Klint.label(fonts, cell, open) end
    if cell.terminal then Terminal.label(fonts, cell.terminal) end
    if cell.station then Stations.label(fonts, cell.station) end
    if not cell.quay then
        City.label(fonts, cell)
        Coast.label(fonts, cell)
        Corners.label(fonts, cell)
        if cell.cape then Cape.labels(fonts, cell.cape) end
        Walkways.label(fonts, cell)
        Dockyards.label(fonts, cell)
        for _, b in ipairs(cell.buildings) do Buildings.label(fonts, b, cell.x + b.x, cell.z + b.z) end
        for _, plot in ipairs(cell.plots) do Plots.label(fonts, cell, plot) end
        return
    end
    if cell.park then return end
    local cream = 0xffebc7
    local x, z = cell.x, cell.z
    for _, shop in ipairs(cell.shops) do
        local door = shop.door
        if not shop.fitted then
            fonts.serif:sign(shop.sign, door.x, 3.628, z + 0.35, 0.635, 0, cream, 0.12)
        end
        Doors.label(fonts, shop, world or {open = open}, cream)
    end
    if cell.shops[2].fitted then return end
    fonts.serif:sign("Kaffee", x + 2.15, 0.91, z + 1.35, 0.17, 0, cream, 0.02)
    fonts.body:sign("Espresso", x + 2.15, 0.638, z + 1.35, 0.108, 0, cream, 0.02)
    fonts.body:sign("Flat White", x + 2.15, 0.475, z + 1.35, 0.108, 0, cream, 0.02)
    fonts.body:sign("Kuchen", x + 2.15, 0.32, z + 1.35, 0.108, 0, cream, 0.02)
end

return Scenery
