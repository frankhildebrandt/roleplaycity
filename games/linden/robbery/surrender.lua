-- Whoever raises both hands surrenders. The gesture stays until the person lowers the hands, runs or takes something, so
-- they alone decide about it. Its clock waits at the height of the movement, which needs nothing new on the wire.
local Emotes = require("games.linden.character.animation.emotes")
local Surrender = {emote = 10, pace = 3.25}
Surrender.held = Emotes[Surrender.emote].held

function Surrender.raised(state)
    return state.emote == Surrender.emote and (state.wave or 0) >= Surrender.held - 0.01
end

-- Nobody surrenders with a phone or a weapon in the hand.
function Surrender.is(state)
    return Surrender.raised(state) and not state.device and not state.weapon
end

-- The lowest value the clock of the gesture reaches right now. A weapon in the hand lowers the arms for good.
function Surrender.hold(player)
    local state = player.state
    if state.emote ~= Surrender.emote or state.device or state.weapon or state.ragdoll
        or (player.speed or 0) > Surrender.pace then return 0 end
    return state.wave >= Surrender.held and Surrender.held or 0
end

return Surrender
