local Chassis = require("games.linden.vehicles.chassis")
-- The light in the saloon of a vehicle that names the places of its "saloon" lamps.
local Saloon = {}

-- It burns after sunset while somebody drives with the ignition on.
function Saloon.lit(car, climate)
    return car.spec.saloon and car.driver and not car.off and climate and climate.sun and climate.sun[2] < 0.03 or false
end

-- The sheets carry this light in their colours. These lamps only reach the people between them and the road outside.
function Saloon.light(renderer, car)
    local ride = car.tumbling and car or car.suspension
    local pitch, roll = ride and ride.pitch or 0, ride and ride.roll or 0
    for _, place in ipairs(car.spec.saloon) do
        local x, y, z = Chassis.mount(car, pitch, roll, unpack(place))
        renderer:movingLight(x, y, z, 3.8, 0xffdcab, 1.1)
    end
end

return Saloon
