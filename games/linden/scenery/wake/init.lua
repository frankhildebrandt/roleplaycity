local wheels = require("games.linden.scenery.wake.wheels")
local tyres = require("games.linden.scenery.wake.tyres")
local Exhaust = require("games.linden.scenery.wake.exhaust")
local breath = require("games.linden.scenery.wake.breath")
local Cells = require("games.linden.environment.cells")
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

-- Only sample individual wheels near a shower or its drying trail. Allow for
-- tyres beyond the drawing radius of the car centres.
local function sharedWeather(climate, eye, fronts)
    if fronts == false or not climate.cells or #climate.cells == 0 then return climate.weather end
    for _, cell in ipairs(climate.cells) do
        local x, z = Cells.place(cell, math.min(climate.seconds, cell.stop))
        local dx, dz = x - eye.x, z - eye.z
        local behind = (dx * cell.vx + dz * cell.vz) / (cell.vx^2 + cell.vz^2)
        local lag = math.max(0, math.min(Cells.drying, behind))
        if (dx - lag * cell.vx)^2 + (dz - lag * cell.vz)^2 < (cell.radius + 2 * Wake.reach)^2 then return false end
    end
    return climate.base
end

-- Spray, dust, smoke and exhaust of the vehicles around the camera and the breath of people in the cold. Every client
-- finds them itself from what it already knows.
function Wake:update(renderer, world, actors, avatars, eye, time, fronts)
    local fleet, climate = world.vehicles, world.environment
    local dt = math.min(0.1, math.max(0, time - (self.time or time)))
    self.time = time
    if not climate or dt == 0 then return end
    self:breathe(renderer, actors, avatars, eye, Winter.cold(climate), dt)
    if not fleet then return end
    local shared
    local moisture, chill, lamps = climate.weather[4] or 0, Exhaust.chill(climate), climate.lamps or 0
    local cars = {}
    for id, car in pairs(fleet.list) do
        if (car.driver or car.speed ~= 0) and (car.x - eye.x)^2 + (car.z - eye.z)^2 < Wake.reach^2 then
            cars[id] = self.cars[id] or {}
            if not car.tumbling then
                if shared == nil and car.speed ~= 0 then shared = sharedWeather(climate, eye, fronts) end
                wheels(cars[id], renderer, fleet, car, climate, shared, car.driver and lamps or 0, dt)
                tyres(cars[id], renderer, fleet, car, moisture, car.driver and lamps or 0, dt)
            end
            Exhaust.puff(cars[id], renderer, fleet, car, chill, lamps, dt)
        end
    end
    self.cars = cars
end

return Wake
