local Acts = require("games.linden.activities")
local Doors = require("games.linden.doors")
local Levels = require("games.linden.levels")
local Ladder = require("games.linden.walkways.ladder")
local Gravity = require("games.linden.gravity")
local Needs = require("games.linden.economy.needs")

local function speed(move, state)
    if state.carry then return 1.55 end
    if move.run then return move.control and 7.6 or 5.8 end
    return move.control and 3.25 or 1.55
end

-- One authoritative speed for movement, contacts, footsteps and remote animation alike.
return function(world, player, move, dt, radius)
    local state = player.state
    Acts.tick(player, dt)
    player.speed = 0
    if state.climb then return Ladder.step(world, player, move, dt, radius) end
    if state.car then return world.vehicles:step(player, move, dt) end
    if state.ragdoll then return Gravity.recover(world, player, dt) end
    if state.sitting or state.bed or state.activity == 3 or state.activity == 4 then return end
    local walking = move and (move.x ~= 0 or move.z ~= 0)
    if not walking and not state.lift then return end
    local x, z = player.x, player.z
    local layer = Levels.view(world, state.floor)
    local floor = layer:height(x, z)
    if walking then
        local desired = speed(move, state)
        if player.economy then desired = math.min(desired, Needs.speed(player.economy)) end
        local dx, dz = move.x * desired * dt, move.z * desired * dt
        if state.activity == 5 then state.activity, state.remaining = nil, nil end
        local yaw = math.atan2(-move.x, -move.z)
        if not state.carry or world.props:canTurn(player, yaw) then
            player.yaw = yaw
            if not Doors.waiting(world, player, dx, dz, radius) then
                player.pushSpeed = desired
                layer:move(player, dx, dz, radius)
                player.pushSpeed = nil
            end
        end
        player.speed = math.sqrt((player.x - x)^2 + (player.z - z)^2) / dt
        if player.speed > 0 then Levels.advance(world, player) end
    end
    Gravity.step(world, player, floor, dt)
end
