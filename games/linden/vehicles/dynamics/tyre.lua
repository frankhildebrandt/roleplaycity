local Feel = require("games.linden.vehicles.dynamics.feel")
local abs, atan, atan2, max, min, sin, sqrt = math.abs, math.atan, math.atan2, math.max, math.min, math.sin, math.sqrt
local peak = 0.135      -- slip angle in radians at which a tyre holds best
local Tyre = {peak = peak}

-- Grip rises to its peak and then falls to about four fifths, so a slide can be held and caught again.
function Tyre.hold(slip)
    return sin(1.4 * atan(2.07 * slip / peak))
end

-- Return the forces of one axle along and across its wheels in newtons. Both share one circle of friction. Neither may
-- turn the motion of the mass it carries around within the step, which also keeps a standing car still. Against the
-- direction of travel the circle is wider, so that a car stops as hard as its driver expects.
function Tyre.axle(limit, along, across, drive, brake, locked, mass, inertia, dt)
    local direction, rest = along < 0 and -1 or 1, abs(along) * mass / dt
    local forward, side = 0, limit
    if locked then
        forward, side = -direction * min(0.8 * limit, rest), Feel.slide * limit
    else
        local stopping = Feel.bite * limit
        forward = max(-limit, min(limit, drive)) - direction * min(brake, 0.95 * stopping, rest)
        side = limit * sqrt(max(0.1, 1 - (forward / (forward * direction < 0 and stopping or limit))^2))
    end
    local force = side * Tyre.hold(atan2(across, abs(along) + 0.1))
    local bound = abs(across) * inertia / dt
    return forward, -max(-bound, min(bound, force))
end

return Tyre
