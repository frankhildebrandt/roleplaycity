local Atlas = require("games.linden.island.atlas")
local Terrain = require("games.linden.island.terrain")
local Lanes = require("games.linden.island.lanes")
local Buckets = require("engine.world.buckets")
local buildings = require("games.linden.island.buildings")
local Nature = require("games.linden.scenery.nature")
local City = require("games.linden.scenery.city")
local Coast = require("games.linden.scenery.coast")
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

-- Maintain short open approaches to the landmarks without clearing entire forest tiles.
local approaches = Buckets.new(96)
local function approach(id, x, z, width)
    local start = Atlas.targets[id]
    local dx, dz = x - start.x, z - start.z
    local path = {x = start.x, z = start.z, dx = dx, dz = dz, length2 = dx*dx + dz*dz, width = width}
    approaches:add(path, math.min(x, start.x) - 12, math.min(z, start.z) - 12,
                   math.max(x, start.x) + 12, math.max(z, start.z) + 12)
end
approach("muehle", 707, -1559, 6)
approach("pass", -894, -4052, 4)
approach("forst", -2872, -2711, 3.5)
approach("gipfel", -2041, -3388, 3.5)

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
    if (x < -3598 and x > -3702 and z > -763 and z < -674)
       or (x > 345 and x < 500 and z > 3550 and z < 3685)
       or (x > 3250 and x < 3290 and z > -2140 and z < -2045) then return false end
    if Lanes.nearest(x, z) < radius + 1.6 or onApproach(x, z, radius) then return false end
    local neighbors = sites:at(x, z)
    if neighbors then
        for _, site in ipairs(neighbors) do
            if touches(site, x, z, radius + 2.5) then return false end
        end
    end
    return true
end

local names = {
    town = "Altstadt", grass = "Weideland", forest = "Hochwald",
    rock = "Adlerkamm", field = "Ackerland", sand = "Strand", sea = "See",
}

local function location(x, z, biome)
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

function Island.populate(cell, objects)
    local x, z = cell.x, cell.z
    local _, biome = Terrain.sample(x, z)
    cell.name, cell.buildings, cell.plots = location(x, z, biome), {}, {}
    for _, site in ipairs(sites:at(x, z) or {}) do
        if site.kind and touches(site, x, z, 24) then
            cell.solids[#cell.solids + 1] = site
            local dx, dz = site.x - x, site.z - z
            if dx >= -24 and dx < 24 and dz >= -24 and dz < 24 then
                cell.buildings[#cell.buildings + 1] = setmetatable({x = dx, z = dz}, {__index = site})
            end
        elseif site.w and not site.kind and touches(site, x, z, 24) then
            cell.plots[#cell.plots + 1] = site
        end
    end
    Nature.populate(cell, Terrain, function(px, pz, radius)
        return objects:clear(px, pz, radius + 1.6) and clear(px, pz, radius)
    end)
    City.populate(cell)
    Coast.populate(cell)
end

-- Travel is a prototype convenience. The client can name a listed destination only.
function Island.travel(world, player, id, radius)
    local target = Atlas.targets[id]
    if not target or player.state.sitting then return false end
    local i = player.id - 1
    local x = target.x + (i % 4 - 1.5) * 0.95
    local z = target.z + (math.floor(i / 4) - 1.5) * 0.95
    if world:blocked(x, z, radius) then return false end
    player.x, player.z, player.yaw = x, z, -target.yaw
    player.move, player.speed = nil, 0
    return true
end

return Island
