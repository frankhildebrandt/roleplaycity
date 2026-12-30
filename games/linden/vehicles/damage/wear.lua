local Zones = require("games.linden.vehicles.damage.zones")
local max = math.max
local none = {power = 1, grip = 1, pull = 0, drag = 0}

-- What the dents do to the drive. The radiator and the engine sit behind the nose, bent suspension arms behind the
-- flanks. The pull is a steering angle in radians to the right.
return function(car)
    local damage, dents = car.damage or 0, car.dents or 0
    if damage == 0 and dents == 0 then return none end
    local front = Zones.read(dents, Zones.front) / 15
    local left, right = Zones.read(dents, Zones.left) / 15, Zones.read(dents, Zones.right) / 15
    return {
        power = damage >= 1 and 0 or (1 - 0.55 * damage^2) * (1 - 0.25 * front),
        grip = 1 - 0.14 * max(left, right),
        pull = 0.022 * (right - left),
        drag = 0.22 * front + 0.08 * max(left, right),
    }
end
