local Rain = require("games.linden.scenery.rain")

-- Tell whether something keeps the rain off a vehicle. A parked one asks only once.
return function(world, car)
    local seen = car.shelter
    if not seen or (car.x - seen.x)^2 + (car.z - seen.z)^2 > 0.6^2 then
        seen = {x = car.x, z = car.z, covered = Rain.surface(world, car.x, car.z) > car.y + 1.2}
        car.shelter = seen
    end
    return seen.covered
end
