local swing = require("games.linden.influence").swing
local tau = 2 * math.pi
local picture = {}

-- Show the effect to the affected player only. The calm variant keeps the colours and drops everything that moves,
-- bends or doubles the picture. The zoom hides the rim that a tilted or rippled picture would leave empty.
return function(renderer, player, time, graphics)
    local influence = player.influence
    if not influence then return end
    local sight, weight = influence.kind.sight, influence.weight
    local tint, moving = sight.tint, graphics.calm and 0 or weight
    local beat = tau * time / sight.period
    picture.roll = moving * sight.roll * swing(beat)
    picture.double = moving * sight.double * (0.7 + 0.3 * swing(0.83 * beat))
    picture.ripple, picture.phase = moving * sight.ripple, beat % tau
    picture.fringe = moving * sight.fringe
    picture.zoom = 1 - moving * (2.2 * sight.roll + 2 * sight.ripple + sight.double)
    picture.rim, picture.mist, picture.saturation = weight * sight.rim, weight * sight.mist, weight * sight.saturation
    picture.red, picture.green, picture.blue = weight * tint[1], weight * tint[2], weight * tint[3]
    renderer:trance(picture)
end
