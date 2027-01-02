local Terrain = require("games.linden.island.terrain")
local Lanes = require("games.linden.island.lanes")
local Surface = require("games.linden.island.streets.surface")
local Forecourts = require("games.linden.island.forecourts")
local Underfoot = require("games.linden.island.underfoot")
local Walkways = require("games.linden.walkways.plan")
local Walk = require("games.linden.klint.sidewalk")
local Backstreets = require("games.linden.klint.lanes.height")
local Airfield = require("games.linden.klint.airport.airfield")
local Park = require("games.linden.klint.park")
local Station = require("games.linden.klint.kcpd.site")
local Parking = require("games.linden.klint.parking")
local Beach = require("games.linden.klint.beach")
local Tides = require("games.linden.klint.tides")
local Saltlight = require("games.linden.klint.saltlight")
local Estate = require("games.linden.klint.breakers.estate.garden")
local Quays = require("games.linden.klint.quays")
local Stairs = require("games.linden.klint.waterfront.stairs")
local Finish = require("games.linden.klint.homes.finish")
local Plan = require("games.linden.klint.homes.plan")
local Stock = require("games.linden.klint.homes.stock")
local Hotels = require("games.linden.klint.hotels.sites")
local clubs = require("games.linden.klint.clubs.sites")
local M = require("games.linden.scenery.materials")
local floors = require("games.linden.sound.floors")
local abs, floor = math.abs, math.floor
local planks = M.planks / 0x1000000

-- Rooms name their own finish. Stairs, halls and tiled rooms are of stone.
local function home(x, z, level)
    local house, u, v = Stock.at(x, z)
    local plan = house and house.plans[level]
    local space = plan and Plan.at(plan, u, v)
    if not space then return end
    if space.kind == "landing" then return "metal" end
    if space.kind == "garden" then
        local cx, cz, w, d = Plan.terrace(space)
        return abs(u-cx) <= w/2 and abs(v-cz) <= d/2 and "paving" or "grass"
    end
    return floor(Finish.of(house, space) / 0x1000000) == planks and "wood" or "tile"
end

local function boarded(x, z, level)
    if level > 0 and Hotels.at(x, z) then return true end
    for _, club in ipairs(clubs) do
        local at = club.origin
        if club.id ~= "aftercut" and abs(x - at.x) < 7 and z < at.z and z > at.z - 18 then return true end
    end
end

-- A rendered road or path can cover grass, even where it barely rises above the terrain.
local function streets(x, z)
    if Stairs.height(x, z) then return "paving" end
    local _, parking = Parking.ground(x, z)
    if parking then return parking end
    local _, garden = Station.memorial(x, z)
    if garden then return garden end
    local lift, material = Walk.surface(x, z)
    local height, lane = Backstreets:surface(x, z)
    if lane and height > lift then lift, material = height, lane end
    if lift > 0 then return material == M.gravel and "gravel"
        or (material == M.road or material == M.asphalt) and "asphalt" or "paving" end
    return Park.surface(x, z) or Airfield.surface(x, z) or Beach.surface(x, z) or Estate.surface(x, z)
        or Tides.surface(x, z) or Saltlight.surface(x, z)
end

-- Roads and bridges cross some quays above the concrete, so only its own height counts.
local function quay(x, z, y)
    local top = Quays.cap(x, z)
    return top ~= nil and abs(y - top) < 0.03
end

local function klint(x, z, y, level, open)
    local room = home(x, z, level) or boarded(x, z, level) and "wood"
    if room then return room end
    if level > 0 then
        if Parking.height(level, x, z) or Saltlight.height(level, x, z) then return "paving" end
        return open and "asphalt" or "tile"
    end
    if open and quay(x, z, y) then return "paving" end
    local street = streets(x, z)
    if street then return street end
    if not open then return "tile" end
    local _, biome = Terrain.sample(x, z)
    if biome == "grass" or biome == "forest" then return "grass" end
    if biome == "sand" then return "sand" end
    return biome == "rock" and "gravel" or biome == "sea" and "asphalt" or "paving"
end

local function island(objects, x, z, y, level, open)
    local site, u, v = Walkways.locate(x, z)
    if site and Walkways.supports(site, u, v) then return site.timber and "wood" or "metal" end
    local kind = floors(objects, x, z, y)
    if kind == "deck" then return "wood" end
    if kind and not open then return kind end
    if level > 0 then return "wood" end
    if Surface.lift(x, z) > Surface.channel then return "paving" end
    local _, biome = Terrain.sample(x, z)
    local gap, lane = Lanes.nearest(x, z)
    if gap <= 0 then return lane.road.kind == "trail" and "gravel" or "asphalt" end
    if biome == "town" then return (Forecourts.verge(x, z) or 1) <= 0 and "asphalt" or "paving" end
    if gap < 1 or biome == "rock" then return "gravel" end
    return biome == "sand" and "sand" or "grass"
end

-- Tell what somebody at this height steps on, and whether water stands on it.
return function(world, x, z, y, level, open, climate)
    if y < Terrain.level(x, z) + 0.22 then return "wet" end
    if open and climate.snow > 0.25 and Underfoot.snowy(x, z, y) then return "snow" end
    local kind
    if z > 10000 then kind = klint(x, z, y, level, open)
    else kind = island(world.objects, x, z, y, level, open) end
    return kind, open and climate.moisture > 0.66 and kind ~= "grass" and kind ~= "sand"
end
