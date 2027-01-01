local hurt = require("games.linden.influence.catalog").hurt.index

-- A dance is a gesture that loops. The gestures end at twelve, the dances may fill the range up to the last ID.
local Dance = {first = 13, last = 96}

function Dance.is(emote)
    return emote ~= nil and emote >= Dance.first
end

-- The dance a player performs at the moment.
function Dance.current(state)
    return Dance.is(state.emote) and (state.wave or 0) > 0 and state.emote or nil
end

-- A step needs both hands and both feet. Check the same conditions at selection and throughout the dance.
function Dance.available(player, move)
    local s = player.state
    move = move or player.move
    return (player.speed or 0) < 0.05 and not (move and (move.x ~= 0 or move.z ~= 0))
        and not (s.sitting or s.car or s.bed or s.carry or s.device or s.activity or s.ragdoll or s.lift or s.climb or s.depth or s.cuffs)
        and not (s.weapon or s.aim or player.attack or player.call or player.flight or player.wading)
        and (s.remaining or 0) <= 0 and s.influence ~= hurt and (player.wounds or 0) == 0
        and not (player.economy and (player.economy.rest or 0) > 0)
end

return Dance
