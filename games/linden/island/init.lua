local Atlas = require("games.linden.island.atlas")
local Airfield = require("games.linden.klint.airport.airfield")
local Alleys = require("games.linden.island.alleys")
local Corners = require("games.linden.island.corners")
local Cape = require("games.linden.places.cape.world")
local Gardens = require("games.linden.island.gardens")
local Forecourts = require("games.linden.island.forecourts")
local Terrain = require("games.linden.island.terrain")
local StationParts = require("games.linden.island.station_parts")
local Lanes = require("games.linden.island.lanes")
local Streets = require("games.linden.island.streets.plan")
local Buckets = require("engine.world.buckets")
local buildings = require("games.linden.island.buildings")
local Lookout = require("games.linden.island.lookout")
local Ladder = require("games.linden.walkways.ladder")
local walkways = require("games.linden.walkways.solids")
local Nature = require("games.linden.scenery.nature")
local Floor = require("games.linden.scenery.nature.floor")
local City = require("games.linden.scenery.city")
local Coast = require("games.linden.scenery.coast")
local Summer = require("games.linden.places.summer.grounds")
local Dockyards = require("games.linden.places.docks.yards")
local Island = {}
local abs = math.abs

-- Every cell touched by a footprint must see its collider, even when the centre is unloaded.
local sites = Buckets.new(96)
local function index(list)
    for _, site in ipairs(list) do
        local u, v = (site.w or 12) / 2 + 32, (site.d or 12) / 2 + 32
        sites:add(site, site.x - u, site.z - v, site.x + u, site.z + v)
    end
end
index(buildings)
index(Atlas.stops)
index(Atlas.plots)
index(Atlas.venues)

-- Maintain short open approaches to the landmarks without clearing entire forest tiles.
local approaches = Buckets.new(96)
local function approach(id, x, z, width)
    local start = type(id) == "string" and Atlas.targets[id] or id
    local dx, dz = x - start.x, z - start.z
    local path = {x = start.x, z = start.z, dx = dx, dz = dz, length2 = dx*dx + dz*dz, width = width}
    approaches:add(path, math.min(x, start.x) - 12, math.min(z, start.z) - 12,
                   math.max(x, start.x) + 12, math.max(z, start.z) + 12)
end
approach("muehle", 707, -1559, 6)
approach("pass", -894, -4052, 4)
approach("forst", -2872, -2711, 3.5)
approach("gipfel", -2041, -3388, 3.5)

-- Reserve the driveway to the Seestraße even when a new forest seed adds trees behind the motel.
local bay = require("games.linden.vehicles.parking")[8]
approach(bay, bay.x, -2090, 2.4)

local function onApproach(x, z, radius)
    local list = approaches:at(x, z)
    if not list then return false end
    for _, path in ipairs(list) do
        local dx, dz = x - path.x, z - path.z
        local t = math.max(0, math.min(1, (dx * path.dx + dz * path.dz) / path.length2))
        if (dx - t * path.dx)^2 + (dz - t * path.dz)^2 < (path.width + radius)^2 then return true end
    end
end

local function touches(site, x, z, pad)
    return abs(site.x - x) < (site.w or 12) / 2 + pad and abs(site.z - z) < (site.d or 12) / 2 + pad
end

local function clear(x, z, radius)
    if x > 3000 and Summer.at(x, z, radius) then return false end
    if not Cape.clear(x, z, radius) then return false end
    if not Corners.clear(x, z, radius) or Forecourts.paved(x, z, radius + 1.5) then return false end
    if not Gardens.clear(x, z, radius) then return false end
    if (x < -3598 and x > -3702 and z > -763 and z < -674)
       or (x > 345 and x < 500 and z > 3550 and z < 3685)
       or (x > 3250 and x < 3290 and z > -2140 and z < -2045) then return false end
    local gap, lane = Lanes.nearest(x, z)
    if gap < radius + 1.6 or onApproach(x, z, radius) then return false end
    if gap < radius + 3.8 and lane and Streets.contains(lane.road, x, z) then return false end
    local neighbors = sites:at(x, z)
    if neighbors then
        for _, site in ipairs(neighbors) do
            if touches(site, x, z, radius + 2.5) then return false end
        end
    end
    return not Alleys.near(x, z, radius)
end

local names = {
    town = "Altstadt", garden = "Innenhof", grass = "Weideland", forest = "Hochwald",
    rock = "Adlerkamm", field = "Ackerland", sand = "Strand", sea = "See",
}

local function location(x, z, biome)
    local beach = Summer.at(x, z, 24)
    if beach then return beach.name end
    for _, plot in ipairs(Atlas.plots) do
        if touches(plot, x, z, 2) then return plot.id .. " · " .. plot.name end
    end
    local best, place = 165^2
    for _, stop in ipairs(Atlas.stops) do
        local d = (x - stop.x)^2 + (z - stop.z)^2
        if d < best then best, place = d, stop.name end
    end
    if place then return place end
    local distance, lane = Lanes.nearest(x, z)
    if distance < 18 then return lane.road.name end
    return names[biome]
end

local function venues(cell, list)
    if not list then return end
    for _, site in ipairs(list) do
        if abs(cell.x - site.x) < site.rx + 54 and abs(cell.z - site.z) < site.rz + 54 then
            cell.venues = cell.venues or {}
            cell.venues[#cell.venues + 1] = site
        end
    end
end

function Island.vegetation(cell, terrain, objects)
    Nature.populate(cell, terrain, function(px, pz, radius)
        return objects:clear(px, pz, radius + 1.6) and clear(px, pz, radius)
    end, Island.floor(objects))
end

-- The ground below all trees, also below those placed by hand. It stays with the objects, as they make the clearings.
function Island.floor(objects)
    if not objects.floor then
        objects.floor = Floor.new(function(tile)
            Island.vegetation(tile, Terrain, objects)
            for _, tree in ipairs(objects.planted and objects:planted(tile) or {}) do tile.nature[#tile.nature + 1] = tree end
            return tile.nature
        end)
    end
    return objects.floor
end

function Island.populate(cell, objects)
    local x, z = cell.x, cell.z
    local _, biome = Terrain.sample(x, z)
    cell.name, cell.buildings, cell.plots = location(x, z, biome), {}, {}
    local stories = objects.storyCells and objects.storyCells:at(x, z)
    if stories then cell.venues = {unpack(stories)} end
    venues(cell, objects.venues)
    venues(cell, objects.places)
    venues(cell, Dockyards.venues)
    for _, site in ipairs(sites:at(x, z) or {}) do
        if site.kind and touches(site, x, z, 24) then
            if site.kind ~= "lookout" then cell.solids[#cell.solids + 1] = site end
            local dx, dz = site.x - x, site.z - z
            if dx >= -24 and dx < 24 and dz >= -24 and dz < 24 then
                cell.buildings[#cell.buildings + 1] = setmetatable({x = dx, z = dz}, {__index = site})
            end
        elseif site.w and not site.kind and touches(site, x, z, 24) then
            cell.plots[#cell.plots + 1] = site
        end
    end
    Lookout.populate(cell)
    walkways(cell)
    Corners.populate(cell)
    Cape.populate(cell)
    Gardens.populate(cell)
    StationParts.populate(cell)
    Island.vegetation(cell, Terrain, objects)
    City.populate(cell)
    Coast.populate(cell)
    Dockyards.populate(cell)
end

local arrival = require("games.linden.island.arrival")

-- Both map travel and bus transfers resolve destinations on the server.
function Island.arrive(world, player, target, radius, players)
    if Airfield.restrictsTravel(player) then return false end
    if not target or player.state.sitting then return false end
    local x, z = arrival(world, target, player, players, radius)
    if not x then return false end
    player.x, player.z, player.yaw = x, z, -target.yaw
    if player.state.climb then Ladder.clear(player) end
    player.state.floor = 0
    player.move, player.speed = nil, 0
    return true
end

-- Map travel only reaches known destinations on the player's own island.
function Island.destination(player, id)
    local target = Atlas.targets[id]
    if target and Atlas.island(target) == Atlas.island(player) then return target end
end

return Island
