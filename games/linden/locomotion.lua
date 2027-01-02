local Acts = require("games.linden.activities")
local Dancing = require("games.linden.dancing")
local Climbing = require("games.linden.climbing")
local Doors = require("games.linden.doors")
local Footing = require("games.linden.footing")
local Levels = require("games.linden.levels")
local Ladder = require("games.linden.walkways.ladder")
local Gravity = require("games.linden.gravity")
local Slide = require("games.linden.slide")
local Steering = require("games.linden.steering")
local Dive = require("games.linden.diving")
local Shore = require("games.linden.diving.shore")
local Breath = require("games.linden.diving.breath")
local Water = require("games.linden.island.water")
local deep = 2.5

-- Feet in the air pass over low obstacles. A long fall leaves no way to steer.
local function airborne(player, floor)
    local lift = player.state.lift
    Footing.raise(player, lift and Footing.open(player) and floor + lift or nil, player.perched)
    return player.vertical and lift and lift > deep
end

-- One authoritative speed for movement, contacts, footsteps and remote animation alike.
return function(world, player, move, dt, radius)
    local state = player.state
    Acts.tick(player, dt, move, world.time, world.players)
    if world.exchange then Dancing.report(player, world.exchange.send) end
    if state.depth then return Dive.swim(world, player, move, dt, radius) end
    if state.air then Breath.recover(state, dt) end
    if player.climbing then return Climbing.step(world, player, dt) end
    local fixed = state.climb or state.car or state.ragdoll or state.sitting or state.bed or state.activity == 3 or state.activity == 4
    local pace
    if player.dance and not fixed then move, pace = Dancing.steer(player, move, dt) end
    local walking = not fixed and move and (move.x ~= 0 or move.z ~= 0)
    if not walking then player.speed, player.turnRate = 0, nil end
    if state.climb then return Ladder.step(world, player, move, dt, radius) end
    if state.car then return world.vehicles:step(player, move, dt) end
    local slid = not (state.sitting or state.bed) and Slide.step(world, player, dt, radius)
    if state.ragdoll then return Gravity.recover(world, player, dt) end
    if fixed or not (walking or slid or state.lift) then return end
    local layer = Levels.view(world, state.floor)
    local floor = layer:height(player.x, player.z)
    if layer == world and Dive.enter(world, player, floor) then return Dive.swim(world, player, move, dt, radius) end
    if airborne(player, floor) then walking, player.speed = false, 0 end
    if walking then
        local x, z = player.x, player.z
        if state.activity == 5 then state.activity, state.remaining = nil, nil end
        if layer == world then layer = Shore.layer(world, player, floor) end
        pace = player.wading and floor < Water.surface(x, z) and 1.55 or pace
        local dx, dz, speed = Steering.step(player, move, world.props, dt, pace)
        if dx and not Doors.waiting(world, player, dx, dz, radius) then
            player.pushSpeed = speed
            layer:move(player, dx, dz, radius)
            player.pushSpeed = nil
        end
        if player.x == x and player.z == z and layer:blocked(x, z, radius, player) then Footing.release(layer, player, radius) end
        player.speed = math.sqrt((player.x - x)^2 + (player.z - z)^2) / dt
        if player.speed > 0 then Levels.advance(world, player, z, x) end
        Dancing.arrive(player)
    end
    if player.wading and Dive.enter(world, player, world:height(player.x, player.z)) then return end
    if state.lift then Footing.descend(world, player, floor + state.lift) end
    Gravity.step(world, player, floor, dt, radius)
    Footing.raise(player)
end
