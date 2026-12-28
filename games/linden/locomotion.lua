local Acts = require("games.linden.activities")
local Doors = require("games.linden.doors")
local Levels = require("games.linden.levels")
local Ladder = require("games.linden.walkways.ladder")
local Gravity = require("games.linden.gravity")
local Steering = require("games.linden.steering")

-- One authoritative speed for movement, contacts, footsteps and remote animation alike.
return function(world, player, move, dt, radius)
    local state = player.state
    Acts.tick(player, dt)
    local fixed = state.climb or state.car or state.ragdoll or state.sitting or state.bed or state.activity == 3 or state.activity == 4
    local walking = not fixed and move and (move.x ~= 0 or move.z ~= 0)
    if not walking then player.speed, player.turnRate = 0, nil end
    if state.climb then return Ladder.step(world, player, move, dt, radius) end
    if state.car then return world.vehicles:step(player, move, dt) end
    if state.ragdoll then return Gravity.recover(world, player, dt) end
    if fixed or not walking and not state.lift then return end
    local x, z = player.x, player.z
    local layer = Levels.view(world, state.floor)
    local floor = layer:height(x, z)
    if walking then
        if state.activity == 5 then state.activity, state.remaining = nil, nil end
        local dx, dz, speed = Steering.step(player, move, world.props, dt)
        if dx and not Doors.waiting(world, player, dx, dz, radius) then
            player.pushSpeed = speed
            layer:move(player, dx, dz, radius)
            player.pushSpeed = nil
        end
        player.speed = math.sqrt((player.x - x)^2 + (player.z - z)^2) / dt
        if player.speed > 0 then Levels.advance(world, player) end
    end
    Gravity.step(world, player, floor, dt)
end
