local shelter = require("games.linden.vehicles.shelter")
-- The share of the snow that a vehicle has lost. A drive blows it off, and it takes a while to gather again. Every client
-- works it out alone. Somebody who comes later finds a parked vehicle as white as the ground around it.
local Snowy = {losing = 25, gathering = 900, least = 0.02}

function Snowy.bare(world, car)
    local seconds, last = world.environment.seconds, car.bare
    local free = (car.driver or shelter(world, car)) and 1 or Snowy.least
    if not last or math.abs(seconds - last.seconds) > 5 then
        last = {share = free}
        car.bare = last
    else
        local step = math.max(0, seconds - last.seconds)
        last.share = math.max(last.share - step / Snowy.gathering, math.min(last.share + step / Snowy.losing, free))
    end
    last.seconds = seconds
    return last.share
end

return Snowy
