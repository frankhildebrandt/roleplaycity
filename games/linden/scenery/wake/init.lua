local wheels = require("games.linden.scenery.wake.wheels")
local Exhaust = require("games.linden.scenery.wake.exhaust")
local Wake = {reach = 75}
Wake.__index = Wake

function Wake.new()
    return setmetatable({cars = {}}, Wake)
end

-- Spray, dust and exhaust of the vehicles around the camera. Every client finds them itself from what it already knows.
function Wake:update(renderer, world, eye, time)
    local fleet, climate = world.vehicles, world.environment
    local dt = math.min(0.1, math.max(0, time - (self.time or time)))
    self.time = time
    if not fleet or not climate or dt == 0 then return end
    local moisture, chill, lamps = climate.weather[4] or 0, Exhaust.chill(climate), climate.lamps or 0
    local cars = {}
    for id, car in pairs(fleet.list) do
        if (car.driver or car.speed ~= 0) and (car.x - eye.x)^2 + (car.z - eye.z)^2 < Wake.reach^2 then
            cars[id] = self.cars[id] or {}
            wheels(cars[id], renderer, fleet, car, moisture, car.driver and lamps or 0, dt)
            Exhaust.puff(cars[id], renderer, fleet, car, chill, lamps, dt)
        end
    end
    self.cars = cars
end

return Wake
