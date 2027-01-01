local Actions = require("games.linden.economy.actions")
local Reach = require("games.linden.ground.reach")

-- The bag right in front of somebody with a hand to spare for it, as far as the client knows.
return function(world, player, inbox)
    local spots = inbox and inbox.ground
    if not spots or not next(spots) or not world or not player or not player.state then return end
    if player.boarding or player.state.aim or Actions.handsBusy(player) then return end
    return Reach.facing(world, player, spots)
end
