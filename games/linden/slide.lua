local Shore = require("games.linden.diving.shore")
local Slide = {pace = 3}

-- The way uphill if somebody stands on ground that is too steep to carry them.
function Slide.slope(world, player)
    local state = player.state
    if (state.floor or 0) == 0 and not state.lift then return world:incline(player.x, player.z) end
end

-- Steep ground carries nobody, whether they walk, stand or lie. Both hands are needed, so a load stays behind, and an
-- unconscious body stops at the waterline. The body keeps to the ground all the way down. Returns whether it slid.
function Slide.step(world, player, dt, radius)
    local nx, nz = Slide.slope(world, player)
    if not nx then return false end
    local state = player.state
    if state.carry then world.props:leave(player) end
    local layer = state.ragdoll and world or Shore.layer(world, player, world:height(player.x, player.z))
    layer:move(player, -nx * Slide.pace * dt, -nz * Slide.pace * dt, radius)
    return true
end

return Slide
