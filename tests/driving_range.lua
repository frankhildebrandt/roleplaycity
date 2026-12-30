local Drive = require("games.linden.vehicles.drive")
local Tuning = require("games.linden.vehicles.tuning")
local World = require("engine.world")
local models = require("games.linden.vehicles.catalog")
local tick = 1 / 60
local Range = {}

-- An endless road without obstacles. It is flat and dry unless it gets a height(x, z) or weather.
function Range.new(options)
    local world = World.new({size = 48, extent = 400, generate = function() end})
    if options and options.height then world.height = function(_, x, z) return options.height(x, z) end end
    world.environment = options and options.weather and {weather = options.weather, base = options.weather, seconds = 0}
    return {world = world, list = {}, loose = {}, ajar = {}}
end

function Range.fit(kind, look)
    local fit = Tuning.decode(models[kind], Tuning.stock)
    for key, value in pairs(look or {}) do fit[key] = value end
    return assert(Tuning.encode(fit))
end

function Range.car(kind, speed, look)
    local car = {id = 1, kind = kind, model = 1, spec = models[kind], x = 0, y = 0, z = 0, yaw = 0, speed = speed or 0, steer = 0,
                 wheel = 0, energy = 1, damage = 0, dents = 0, gear = 0, rpm = 0, boost = 0, nitro = 1, crank = 0, roof = 0}
    Tuning.apply(car, Range.fit(kind, look))
    return car
end

-- Hold the pedals for some seconds, or until "done" says so. Returns the time that has passed. Stay on the map.
function Range.run(range, car, move, seconds, done)
    for i = 1, seconds * 60 do
        Drive.step(range, car, move, tick)
        if done and done(car) then return i * tick end
        if math.abs(car.z) > 9000 then car.z = 0 end
    end
    return not done and seconds or nil
end

function Range.sprint(range, car, speed, move)
    return Range.run(range, car, move or {forward = 1}, 60, function(c) return c.speed >= speed end)
end

-- Metres from a speed to a standstill.
function Range.stop(range, car)
    local way = 0
    while car.speed > 0.05 do
        local z = car.z
        Drive.step(range, car, {forward = -1}, tick)
        way = way + math.abs(car.z - z)
        assert(way < 400, "The brakes do not stop the car")
    end
    return way
end

-- The side force in g while the car holds a speed in a full right turn.
function Range.corner(range, car, speed)
    local best = 0
    for i = 1, 240 do
        Drive.step(range, car, {right = 1, forward = car.speed < speed and 0.8 or 0}, tick)
        if i > 90 then best = math.max(best, math.abs(car.turn * car.speed) / 9.81) end
    end
    return best
end

return Range
