local Shore = require("games.linden.diving.shore")
local Breath = require("games.linden.diving.breath")
local Water = require("games.linden.island.water")
local Terrain = require("games.linden.island.terrain")
local Steering = require("games.linden.steering")
local Footing = require("games.linden.footing")
local Dive = {}
local min, max = math.min, math.max

-- Use the two existing move modifiers in water: cruise, fast, down or up. A stop holds depth.
local function stroke(player, move)
    local state = player.state
    if not move or not move.control or move.run then player.releaseDive = nil end
    if state.air == 0 then
        player.releaseDive = true
        return -1
    end
    if move and move.control then
        if move.run then return -1 end
        if not player.releaseDive and (state.depth > 0 or state.air >= Breath.warning) then return 1 end
    end
    if state.depth > 0 and state.depth < 0.42 then return -1 end
    return 0
end

local function buoyancy(world, player, move, dt, radius)
    local state = player.state
    local previous, direction = state.depth, stroke(player, move)
    local rate = state.air > 0 and state.tank and 1.8 or 1.35
    local depth = max(0, previous + direction*rate*dt)
    if depth > 0 then
        local limit = Shore.limit(world, player, radius)
        depth = limit < 0.42 and 0 or min(limit, depth)
    end
    if world.occupants and depth ~= previous then
        local y = Water.surface(player.x, player.z) - depth - Shore.clearance
        if world.occupants:occupied(player, player.x, player.z, y) then depth = previous end
    end
    state.depth = depth
    state.stroke = depth > previous and 1 or depth < previous and -1 or nil
end

function Dive.swim(world, player, move, dt, radius)
    local state, x, z = player.state, player.x, player.z
    if state.air > 0 and move and (move.x ~= 0 or move.z ~= 0) then
        local fast = move.run and not move.control
        local speed = state.tank and (fast and 2.95 or 2.05) or (fast and 2.1 or 1.35)
        if state.air <= 0.12 then speed = speed * 0.6 end
        local dx, dz = Steering.step(player, move, world.props, dt, speed)
        Shore.layer(world, player, world:height(x, z)):move(player, dx, dz, radius)
    else
        player.turnRate = nil
    end
    player.speed = math.sqrt((player.x-x)^2 + (player.z-z)^2)/dt
    if Shore.footing(world, player) then
        state.depth, state.stroke, player.blackout, player.releaseDive = nil, nil, nil, nil
        return
    end
    buoyancy(world, player, move, dt, radius)
    if Breath.step(player, dt) and Shore.rescue(world, player, radius) then
        state.ragdoll, player.down = true, 4
    end
end

-- Check the actual height of jumping feet. A wave never toggles the underlying movement mode.
function Dive.enter(world, player, floor)
    local state = player.state
    if not player.wading and floor > Water.surface(player.x, player.z) then return end
    if (state.floor or 0) ~= 0 or state.carry or world.terrain ~= Terrain then return end
    local level = Water.surface(player.x, player.z)
    if floor > level + 0.9 and player.wading then Shore.clear(player) end
    if level - floor - (state.lift or 0) < Shore.enter then return end
    state.depth, state.air = 0, state.air or 1
    state.activity, state.remaining, state.wave, state.emote = nil, nil, 0, nil
    state.lift, player.vertical, player.speed = nil, nil, min(2.1, player.speed)
    Footing.raise(player)
    return true
end

return Dive
