local feet = require("games.linden.scenery.marks.feet")
local tyres = require("games.linden.scenery.marks.tyres")
local Marks = {reach = 26}
Marks.__index = Marks

function Marks.new()
    return setmetatable({people = {}, cars = {}}, Marks)
end

local function near(eye, at, reach)
    return (at.x - eye.x)^2 + (at.z - eye.z)^2 < reach^2
end

-- Every client finds the steps and wheels around its camera itself. Nothing travels over the network.
function Marks:update(renderer, world, actors, avatars, eye, time)
    local moisture = world.environment and world.environment.weather and world.environment.weather[4] or 0
    local snow = world.environment and (world.environment.snow or 0) > 0.25
    local people, cars = {}, {}
    for id, actor in pairs(actors) do
        local motion = avatars[id] and avatars[id].motion
        if motion and near(eye, actor, Marks.reach) then
            local track = self.people[id]
            if not track or track.motion ~= motion then track = {motion = motion, wet = 0} end
            people[id] = track
            feet(track, renderer, world, actor, avatars[id], moisture, snow, time)
        end
    end
    for id, car in pairs(world.vehicles and world.vehicles.list or {}) do
        local track = self.cars[id]
        if track and (track.car ~= car or track.spec ~= car.spec) then track = nil end
        if (track or car.speed ~= 0) and not car.tumbling and near(eye, car, 1.5 * Marks.reach) then
            cars[id] = track or {car = car, spec = car.spec, speed = car.speed, time = time}
            tyres(cars[id], renderer, world.vehicles, car, moisture, snow, time)
        end
    end
    self.people, self.cars = people, cars
end

return Marks
