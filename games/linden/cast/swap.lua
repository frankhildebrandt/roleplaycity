-- Going on with another figure on the same connection. The one before leaves the world like at a logout.
local Actions = require("games.linden.economy.actions")
local Characters = require("games.linden.character.service")
local Reach = require("games.linden.aid.reach")
local Swap = {}

-- Why somebody cannot leave the place right now, or nothing.
function Swap.held(exchange, player)
    if player.economy.rest > 0 or player.wounds or player.injury then return "hurt" end
    if not Reach.free(player) or Actions.handsBusy(player) or player.wading or player.meal
        or exchange.police:working(player) then return "busy" end
end

-- Why somebody cannot leave the figure behind. What a logout would take away has to be settled before, and a guest role
-- or a hidden figure first has to end. Nothing holds a figure that is not registered yet.
function Swap.refusal(exchange, player)
    if player.guest or player.hidden then return "away" end
    if not player.created then return end
    if player.rental or player.jobCar or player.admin and player.admin.car then return "vehicle" end
    return Swap.held(exchange, player)
end

-- Hand the connection over to another figure and return it.
function Swap.hand(sim, player, fresh, status)
    Characters.join(fresh)
    sim.game.arrive(sim.world, fresh, sim.present, player)
    sim:replace(player, fresh, status)
    return fresh
end

return Swap
