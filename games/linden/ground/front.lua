local Actions = require("games.linden.economy.actions")
local Luggage = require("games.linden.economy.luggage")
local Reach = require("games.linden.ground.reach")

-- Whether a bag of this kind could be put on or taken in a hand.
local function room(gear, id)
    return not gear or not gear.left or not gear.right or Luggage[id].place and not gear[Luggage[id].place]
end

-- The bag right in front of somebody who is not busy, as far as the client knows, and whether there is room to carry it.
return function(world, player, inbox)
    local spots = inbox and inbox.ground
    if not spots or not next(spots) or not world or not player or not player.state then return end
    if player.boarding or player.state.aim or Actions.handsBusy(player) then return end
    local item = Reach.facing(world, player, spots)
    return item, item and room(player.state.gear, item.spot.id)
end
