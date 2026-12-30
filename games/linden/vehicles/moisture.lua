local Cells = require("games.linden.environment.cells")
local shelter = require("games.linden.vehicles.shelter")
-- Every client works out how wet a vehicle is. In the open it is as wet as the ground, which follows from the shared
-- clock. Under a roof it dries. The short transition hides the step at the entrance. Damp air alone leaves no drops.
local Moisture = {soaking = 20, drying = 45, damp = 0.1}

local function goal(world, car)
    local climate = world.environment
    if not climate or not climate.weather or shelter(world, car) then return 0 end
    return math.max(0, Cells.at(climate, car.x, car.z)[4] - Moisture.damp) / (1 - Moisture.damp)
end

function Moisture.advance(world, car)
    local seconds, last = world.environment and world.environment.seconds or 0, car.moisture
    local target = goal(world, car)
    if not last or math.abs(seconds - last.seconds) > 5 then
        last = {amount = target}
        car.moisture = last
    else
        local step = math.max(0, seconds - last.seconds)
        last.amount = math.max(last.amount - step / Moisture.drying,
                               math.min(last.amount + step / Moisture.soaking, target))
    end
    last.seconds = seconds
    return last.amount
end

return Moisture
