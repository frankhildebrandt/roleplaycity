local Sites = require("games.linden.klint.clubs.sites")
local Ruby = require("games.linden.klint.clubs.ruby.plan")
local Dance = require("games.linden.gestures.dance")

-- The poles anybody can dance at, in world coordinates. The dancer stays on the spot next to the pole where the dance
-- began, and only the figure moves around it. "dances" holds the IDs of the dances that need a pole.
local Poles = {reach = 1.15, dances = {}}
local origin = Sites["7 East Cut Avenue"].origin

for i, pole in ipairs(Ruby.poles) do
    Poles[i] = {x = origin.x + pole[1], z = origin.z + pole[2]}
end

function Poles.near(player)
    if (player.state.floor or 0) ~= 0 then return end
    for _, pole in ipairs(Poles) do
        if (player.x - pole.x)^2 + (player.z - pole.z)^2 < Poles.reach^2 then return pole end
    end
end

-- Tell whether somebody else is dancing at the pole next to the player.
function Poles.taken(player, players)
    local pole = Poles.near(player)
    for _, other in pairs(players or {}) do
        if other ~= player and Poles.dances[Dance.current(other.state) or 0] and Poles.near(other) == pole then return true end
    end
    return false
end

return Poles
