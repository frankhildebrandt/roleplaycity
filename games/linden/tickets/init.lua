-- Calls for help from the game. Both ends share how a picture travels and how long a description may be.
local Tickets = {prefix = "ticket ", limit = 300, radius = 25}

function Tickets.new() return require("games.linden.tickets.server").new() end
function Tickets.sender() return require("games.linden.tickets.sender").new() end

return Tickets
