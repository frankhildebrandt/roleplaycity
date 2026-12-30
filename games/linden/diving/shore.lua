local Atlas = require("games.linden.island.atlas")
local Water = require("games.linden.island.water")
local Terrain = require("games.linden.island.terrain")
local arrival = require("games.linden.island.arrival")
local Collision = require("engine.world.collision")
local Shore = {enter = 1.24, leave = 1.05, clearance = 0.94}

local function boundary(x, z, radius)
    local bounds = z > 10000 and Atlas.klint.bounds or Atlas.bounds
    return x-radius < bounds.left or x+radius > bounds.right or z-radius < bounds.top or z+radius > bounds.bottom
end

function Shore.base(player, x, z)
    return Water.level(x, z) - player.state.depth - Shore.clearance
end

-- Reuse the normal movement sweep, grid and moving obstacles. Only a swimmer's collision height
-- changes. Vehicles, loads, construction, profile restoration and travel still require dry land.
local function height(view, x, z)
    if view.swimmer.state.depth then return Shore.base(view.swimmer, x, z) end
    return Terrain.height(x, z)
end

local water = {blocked = boundary}
function Shore.layer(world, player, floor)
    if floor > Water.lake + 0.9 or world.terrain ~= Terrain or player.state.carry then return world end
    local level = Water.level(player.x, player.z)
    if floor > level + 0.9 then return world end
    if not player.wading then
        player.wading = setmetatable({terrain = water, swimmer = player, height = height}, {__index = world})
    end
    if floor >= level + 0.5 or (not player.shore and floor > level and not Terrain.blocked(player.x, player.z)) then
        local spot = player.shore or {}
        spot.x, spot.z, spot.yaw = player.x, player.z, player.yaw
        player.shore = spot
    end
    player.wading.clearance = player.state.depth and 1.2 or world.clearance
    return player.wading
end

-- The high point of a wreck or rock limits the descent, including on a tile boundary.
function Shore.limit(world, player, radius)
    local x, z = player.x, player.z
    local bed = world:height(x, z)
    world:solids(x-radius, z-radius, x+radius, z+radius, function(box)
        if box.volume and box.y + box.h > bed and Collision.overlaps(box, x, z, radius) then
            bed = box.y + box.h
        end
    end)
    return math.max(0, Water.level(x, z) - bed - Shore.clearance)
end

function Shore.clear(player)
    local state = player.state
    state.depth, state.stroke, player.blackout, player.releaseDive = nil, nil, nil, nil
    player.wading, player.shore = nil, nil
end

-- Search from the last dry footprint. A crowded or obstructed beach falls back to the island's refuge.
function Shore.rescue(world, player, radius)
    local refuge = Atlas.island(player).refuge
    local target = player.shore or refuge
    local x, z = arrival(world, target, player, world.players, radius)
    if not x then
        target = refuge
        x, z = arrival(world, target, player, world.players, radius)
    end
    if not x then return false end
    Shore.clear(player)
    player.x, player.z = x, z
    player.yaw = target == refuge and -target.yaw or target.yaw
    player.move, player.speed, player.turnRate = nil, 0, nil
    return true
end

return Shore
