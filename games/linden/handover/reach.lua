-- Who can hand something to whom. The server and the menu on the screen ask the same questions.
local Actions = require("games.linden.economy.actions")
local nearby = require("games.linden.social.nearby")
local Reach = {distance = 2, slack = 0.5, close = 1.5}

-- Both hands are free for a moment, on foot or on a chair. Bags and goods in them do not matter.
function Reach.free(player)
    local s = player.state
    return player.created ~= false and not (player.flight or player.climbing or s.depth or s.pass or Actions.handsBusy(player))
end

-- Whether somebody can only stand there: in a car, cuffed, on the ground or with a load.
function Reach.stuck(player)
    return Actions.busy(player) or player.state.depth or player.flight or player.economy.rest > 0
end

-- The distance to somebody in sight and within arm's reach, or nothing.
function Reach.to(world, a, b, slack)
    local distance = nearby(world, a, b)
    return distance and distance <= Reach.distance + (slack or 0) and distance or nil
end

-- The distance to somebody close enough to slip them something. Nobody reaches into a car or under water.
function Reach.slip(world, a, b)
    local distance = not (b.state.car or b.state.depth) and nearby(world, a, b)
    return distance and distance <= Reach.close and distance or nil
end

return Reach
