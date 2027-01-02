-- A game master watches a place without being there. Nobody sees or hears somebody hidden, doors stay shut behind them,
-- and nothing in the world reacts. Like a flight it is never a checkpoint: the figure appears again where it began.
local Flight = require("games.linden.admin.flight")
local Levels = require("games.linden.levels")
local Spot = require("games.linden.tenancy.spot")
local Steering = require("games.linden.steering")
local Swap = require("games.linden.cast.swap")
local Ghost = {}

-- Returns the reason if somebody cannot hide. Somebody on duty is expected to answer, so the shift has to end first.
function Ghost.begin(exchange, player)
    if player.state.duty then return "duty" end
    local reason = Swap.held(exchange, player)
    if reason then return reason end
    exchange:interrupt(player)
    player.flight = {x = player.x, z = player.z, yaw = player.yaw, floor = player.state.floor, mode = "hidden",
                     lease = Spot.lease(exchange.sim.world, player)}
    player.move, player.speed, player.state.emote, player.state.wave = nil, 0, nil, 0
    exchange.sim:hide(player, true)
end

function Ghost.finish(exchange, player)
    Flight.land(exchange.sim, player, true)
end

-- Walk at the usual pace and over every stair, through doors and people but not through walls.
function Ghost.step(world, player, move, dt, radius)
    if not move or move.x == 0 and move.z == 0 then
        player.speed, player.turnRate = 0, nil
        return
    end
    local x, z = player.x, player.z
    local dx, dz = Steering.step(player, move, nil, dt)
    Levels.view(world, player.state.floor):move(player, dx, dz, radius)
    player.speed = math.sqrt((player.x - x)^2 + (player.z - z)^2) / dt
    Levels.advance(world, player, z, x)
end

return Ghost
