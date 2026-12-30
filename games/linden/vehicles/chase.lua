local Dynamics = require("games.linden.vehicles.dynamics")
local Feel = require("games.linden.vehicles.dynamics.feel")
local abs, atan2, max, min = math.abs, math.atan2, math.max, math.min
local Chase = {}

-- Look partly where a sliding car is going instead of where its nose points. Returns an angle to the right.
function Chase.swing(car)
    if not car.vx or car.spec.cycle then return 0 end
    local ahead, aside = Dynamics.velocity(car)
    local share = 0.55 * max(0, min(1, (ahead - 4) / 8))
    return share * max(-1, min(1, atan2(aside, max(1, ahead))))
end

-- Speed opens the view in degrees and lets the camera fall back in metres. Nitrous oxide adds to both.
function Chase.pull(car)
    local pace, rush = min(1, abs(car.speed) / Feel.governor), car.rush or 0
    return 15 * pace^1.4 + 5 * rush, 0.9 * pace + 0.5 * rush
end

return Chase
