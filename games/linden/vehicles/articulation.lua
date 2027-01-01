local Chassis = require("games.linden.vehicles.chassis")
local Custom = require("games.linden.vehicles.custom")
local Lenses = require("games.linden.vehicles.lenses")
local Wheels = require("games.linden.vehicles.wheels")
local Parts = {}

local function mesh(make, ...)
    local g = Geometry.new()
    make(g, ...)
    g:upload()
    return g
end

-- Keep local X as the axle, including for the crank and the handlebars' front wheel.
local function mount(renderer, car, shape, pitch, roll, u, v, w, steer, spin)
    local x, y, z = Chassis.mount(car, pitch, roll, u, v, w)
    renderer:draw(shape, x, y, z, Chassis.swing(car.yaw - steer, pitch, roll, spin))
end

-- Only the near stage has open rims that show the brakes behind them.
function Parts.wheels(renderer, cache, car, pitch, roll, level, tint)
    local rim, radius = Custom.rim(car.kind, car.fit.rim+1), car.spec.radius
    cache.rim = cache.rim or mesh(Custom.wheel, rim, radius, level, tint)
    if level == 0 and not rim.solid then
        cache.caliper = cache.caliper or mesh(Custom.caliper, radius, rim.bore, rim.caliper)
    end
    Wheels.draw(renderer, cache.rim, cache.caliper, car, pitch, roll)
end

-- The headlight and the indicators that turn with the handlebars.
local function steered(g, spec, signal)
    spec.headlight(g)
    if spec.barIndicator then Lenses.turn(g, spec.barIndicator, signal, {-1, 1}) end
end

-- An occupied cycle also names the indicators that are lit.
function Parts.cycle(renderer, cache, car, pitch, roll, level, paint, accent, signal)
    local s = car.spec
    cache.bar = cache.bar or mesh(s.handlebar, level, paint, accent)
    mount(renderer, car, cache.bar, pitch, roll, 0, s.handleY, s.handleZ, car.steer, 0)
    if signal then
        cache.lamps = cache.lamps or {}
        cache.lamps[signal] = cache.lamps[signal] or mesh(steered, s, signal)
        mount(renderer, car, cache.lamps[signal], pitch, roll, 0, s.handleY, s.handleZ, car.steer, 0)
    end
    cache.front = cache.front or mesh(s.wheel, level, true)
    cache.rear = cache.rear or mesh(s.wheel, level, false)
    local x, y, z = Chassis.hub(car, pitch, roll, 0, -s.axle)
    renderer:draw(cache.front, x, y, z, Chassis.swing(car.yaw-car.steer, pitch, roll, car.wheel))
    x, y, z = Chassis.hub(car, pitch, roll, 0, s.axle)
    renderer:draw(cache.rear, x, y, z, Chassis.swing(car.yaw, pitch, roll, car.wheel))
    if not s.crank or level == 2 then return end
    cache.crank = cache.crank or mesh(s.crank, level)
    cache.pedal = cache.pedal or mesh(s.pedal, level)
    mount(renderer, car, cache.crank, pitch, roll, 0, s.crankY, s.crankZ, 0, car.crank)
    for side = -1, 1, 2 do
        local y = s.crankY + side*s.crankRadius*math.cos(car.crank)
        local z = s.crankZ + side*s.crankRadius*math.sin(car.crank)
        mount(renderer, car, cache.pedal, pitch, roll, side*s.pedalX, y, z, 0, 0)
    end
end

Parts.mesh = mesh
return Parts
