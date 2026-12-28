local Chassis = require("games.linden.vehicles.chassis")
local Custom = require("games.linden.vehicles.custom")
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

function Parts.wheels(renderer, cache, car, pitch, roll, fit, metal)
    local s, tangent = car.spec, math.tan(car.steer)
    cache.rim = cache.rim or mesh(Custom.wheel, s.radius, 0, fit.rim+1, metal)
    for side = -1, 1, 2 do
        local u = side*s.track
        local turn = math.atan(tangent / (1 - u*tangent/(2*s.axle)))
        mount(renderer, car, cache.rim, pitch, roll, u, s.radius, s.axle, 0, car.wheel)
        mount(renderer, car, cache.rim, pitch, roll, u, s.radius, -s.axle, turn, car.wheel)
    end
end

function Parts.cycle(renderer, cache, car, pitch, roll, level, paint, accent, lit)
    local s = car.spec
    cache.bar = cache.bar or mesh(s.handlebar, level, paint, accent)
    mount(renderer, car, cache.bar, pitch, roll, 0, s.handleY, s.handleZ, car.steer, 0)
    if lit then
        cache.lamp = cache.lamp or mesh(s.headlight)
        mount(renderer, car, cache.lamp, pitch, roll, 0, s.handleY, s.handleZ, car.steer, 0)
    end
    cache.front = cache.front or mesh(s.wheel, level, true)
    cache.rear = cache.rear or mesh(s.wheel, level, false)
    mount(renderer, car, cache.front, pitch, roll, 0, s.radius, -s.axle, car.steer, car.wheel)
    mount(renderer, car, cache.rear, pitch, roll, 0, s.radius, s.axle, 0, car.wheel)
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
