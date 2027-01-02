-- The board of Bulkhead Freight on the public forecourt of the airport, a few steps from its yard. The front looks to the
-- main exit, so everybody who arrives walks towards it.
local Actions = require("games.linden.economy.actions")
local Board = {name = "Bulkhead Freight", x = 89.6, z = 13049.4, yaw = 0, reach = 2.2}

-- Whether somebody stands at the board with time to read it.
function Board.at(player)
    local state = player and player.state
    if not state or player.flight or Actions.busy(player) or state.sitting or state.depth or (state.floor or 0) ~= 0 then
        return false
    end
    return (player.x - Board.x)^2 + (player.z - Board.z)^2 <= Board.reach^2
end

return Board
