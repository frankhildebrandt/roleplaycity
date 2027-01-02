-- Who works for the clinic right now. A figure without a connection helps nobody.
local Ranks = require("games.linden.duty.ranks")
local Medics = {}

function Medics.is(player)
    return player.created ~= false and not player.absent and Ranks.department(player.state.duty) == 2
end

-- Whether somebody other than this patient could come and help.
function Medics.ready(sim, patient)
    for _, player in pairs(sim.players) do
        if player ~= patient and player.created and player.economy.rest == 0 and Medics.is(player) then return true end
    end
    return false
end

return Medics
