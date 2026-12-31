local Terrain = require("games.linden.island.terrain")
local Lanes = require("games.linden.island.lanes")
local Underfoot = require("games.linden.island.underfoot")
local Walkways = require("games.linden.walkways.plan")
local Walk = require("games.linden.klint.sidewalk")
local Finish = require("games.linden.klint.homes.finish")
local Plan = require("games.linden.klint.homes.plan")
local Stock = require("games.linden.klint.homes.stock")
local Hotels = require("games.linden.klint.hotels.sites")
local clubs = require("games.linden.klint.clubs.sites")
local M = require("games.linden.scenery.materials")
local floors = require("games.linden.sound.floors")
local abs, floor = math.abs, math.floor
local planks = M.planks / 0x1000000
local outside = {landing = "metal", garden = "grass"}

-- Rooms name their own finish. Stairs, halls and tiled rooms are of stone.
local function home(x, z, level)
    local house, u, v = Stock.at(x, z)
    local plan = house and house.plans[level]
    local space = plan and Plan.at(plan, u, v)
    if not space then return end
    if outside[space.kind] then return outside[space.kind] end
    return floor(Finish.of(house, space) / 0x1000000) == planks and "wood" or "tile"
end

local function boarded(x, z, level)
    if level > 0 and Hotels.at(x, z) then return true end
    for _, club in ipairs(clubs) do
        local at = club.origin
        if club.id ~= "aftercut" and abs(x - at.x) < 7 and z < at.z and z > at.z - 18 then return true end
    end
end

-- Streets in Klint are asphalt between raised pavements. Decks and bridges carry the same asphalt.
local function klint(x, z, y, level, open)
    local room = home(x, z, level) or boarded(x, z, level) and "wood"
    if room then return room end
    local _, biome = Terrain.sample(x, z)
    local lift = level == 0 and Walk.lift(x, z) or 0
    if lift > Walk.road then return "paving" end
    if lift > 0 or level > 0 and open then return "asphalt" end
    if not open then return "tile" end
    if biome == "grass" or biome == "forest" then return y - Terrain.height(x, z) > 0.06 and "asphalt" or "grass" end
    return biome == "rock" and "gravel" or biome == "sea" and "asphalt" or "paving"
end

local function island(objects, x, z, y, open)
    local site, u, v = Walkways.locate(x, z)
    if site and Walkways.supports(site, u, v) then return site.timber and "wood" or "metal" end
    local kind = floors(objects, x, z, y)
    if kind == "deck" then return "wood" end
    if kind and not open then return kind end
    if y - Terrain.height(x, z) > 0.06 then return "wood" end
    local _, biome = Terrain.sample(x, z)
    local gap, lane = Lanes.nearest(x, z)
    if gap <= 0 then return lane.road.kind == "trail" and "gravel" or "asphalt" end
    if biome == "town" then return "paving" end
    if gap < 1 or biome == "rock" then return "gravel" end
    return biome == "sand" and "sand" or "grass"
end

-- Tell what somebody at this height steps on, and whether water stands on it.
return function(world, x, z, y, level, open, climate)
    if y < Terrain.level(x, z) + 0.22 then return "wet" end
    if open and climate.snow > 0.25 and Underfoot.snowy(x, z, y) then return "snow" end
    local kind
    if z > 10000 then kind = klint(x, z, y, level, open)
    else kind = island(world.objects, x, z, y, open) end
    return kind, open and climate.moisture > 0.66 and kind ~= "grass" and kind ~= "sand"
end
