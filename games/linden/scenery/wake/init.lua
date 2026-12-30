local wheels = require("games.linden.scenery.wake.wheels")
local tyres = require("games.linden.scenery.wake.tyres")
local Exhaust = require("games.linden.scenery.wake.exhaust")
local breath = require("games.linden.scenery.wake.breath")
local Winter = require("games.linden.environment.winter")
local Wake = {reach = 75, breath = 16}
Wake.__index = Wake

function Wake.new()
    return setmetatable({cars = {}, people = {}}, Wake)
end

function Wake:breathe(renderer, actors, avatars, eye, cold, dt)
    local people = {}
    for id, actor in pairs(actors) do
        if (actor.x - eye.x)^2 + (actor.z - eye.z)^2 < Wake.breath^2 then
            people[id] = breath(self.people, renderer, id, actor, avatars[id], cold, dt)
        end
    end
    self.people = people
end

-- Spray, dust, smoke and exhaust of the vehicles around the camera and the breath of people in the cold. Every client
-- finds them itself from what it already knows.
function Wake:update(renderer, world, actors, avatars, eye, time)
    local fleet, climate = world.vehicles, world.environment
    local dt = math.min(0.1, math.max(0, time - (self.time or time)))
    self.time = time
    if not climate or dt == 0 then return end
    self:breathe(renderer, actors, avatars, eye, Winter.cold(climate), dt)
    if not fleet then return end
    local moisture, chill, lamps = climate.weather[4] or 0, Exhaust.chill(climate), climate.lamps or 0
    local cars = {}
    for id, car in pairs(fleet.list) do
        if (car.driver or car.speed ~= 0) and (car.x - eye.x)^2 + (car.z - eye.z)^2 < Wake.reach^2 then
            cars[id] = self.cars[id] or {}
            if not car.tumbling then
                wheels(cars[id], renderer, fleet, car, moisture, climate.snow or 0, car.driver and lamps or 0, dt)
                tyres(cars[id], renderer, fleet, car, moisture, car.driver and lamps or 0, dt)
            end
            Exhaust.puff(cars[id], renderer, fleet, car, chill, lamps, dt)
        end
    end
    self.cars = cars
end

return Wake
