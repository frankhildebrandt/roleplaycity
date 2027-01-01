local Service = require("games.linden.service")
local Counter = {}

-- What E opens in the laboratory. Its figure has no account but may use every counter.
function Counter.at(ui)
    return Service.at(ui.world, ui.me, {managed = true, players = ui.sim.players})
end

return Counter
