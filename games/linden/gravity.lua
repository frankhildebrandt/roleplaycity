local Levels = require("games.linden.levels")
local Gravity = {}
local acceleration, launch, hard = 9.81, 3.8, 6.5

local function fall(player, impact)
    local state = player.state
    player.speed, player.move, player.down = 0, nil, impact and 3.0 or nil
    state.activity, state.remaining, state.wave, state.emote = nil, nil, 0, nil
    state.ragdoll, state.impact = true, impact
    return true
end

-- Let other players clear the space before standing up.
local function stand(world, player)
    local layer = Levels.view(world, player.state.floor)
    local y = layer:height(player.x, player.z)
    if world.occupants and world.occupants:occupied(player, player.x, player.z, y) then return false end
    player.state.ragdoll, player.state.impact, player.down = nil, nil, nil
    return true
end

function Gravity.action(world, player, action)
    local state = player.state
    if state.ragdoll then return action == "fall" and not player.down and stand(world, player) end
    if state.sitting or state.bed or state.device or state.carry or state.lift or state.activity then return false end
    if action == "fall" then return fall(player) end
    if action == "jump" then
        player.vertical, state.lift = launch, 0
        return true
    end
    return false
end

function Gravity.recover(world, player, dt)
    if not player.down then return end
    player.down = player.down - dt
    if player.down <= 0 then stand(world, player) end
end

-- Track height over the walking surface, excluding the height of stairs from the initial velocity.
function Gravity.step(world, player, lastY, dt)
    local state = player.state
    local layer = Levels.view(world, state.floor)
    local floor = layer:height(player.x, player.z)
    local delta = lastY - floor
    if not state.lift and delta < 0.29 then return end
    local speed = (player.vertical or 0) - acceleration * dt
    local height = (state.lift or 0) + delta + (speed + 0.5 * acceleration * dt) * dt
    if height <= 0 then
        state.lift, player.vertical = nil, nil
        if speed <= -hard and not (player.admin and player.admin.immortal) then
            if state.carry then world.props:leave(player) end
            fall(player, -speed)
        end
        return
    end
    if speed > 0 then
        local y = floor + height + 1.83
        if layer:trace({x = player.x, y = y - speed*dt - 0.03, z = player.z},
            {x = player.x, y = y, z = player.z}, 0.08) < 1 then
            speed = 0
            height = state.lift or 0
        end
    end
    state.lift, player.vertical = height, speed
end

return Gravity
