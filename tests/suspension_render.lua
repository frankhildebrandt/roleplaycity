local Chassis = require("games.linden.vehicles.chassis")
local Suspension = require("games.linden.vehicles.suspension")
local Tuning = require("games.linden.vehicles.tuning")
local render = require("games.linden.vehicles.render")
local slope = require("games.linden.vehicles.slope")
local abs = math.abs

local function ignore() end
local function geometry()
    return {box = ignore, tube = ignore, triangle = ignore, oval = ignore, upload = ignore,
            windscreen = ignore, smooth = ignore, triangles = function() return 0 end}
end

local function wheels(slots, car)
    local s, radius = car.suspension, car.spec.radius
    for _, wheel in ipairs(s.wheels) do
        local expected = wheel.y + radius*math.cos(s.pitch)*math.cos(s.roll)
        local match = false
        for _, part in ipairs(slots) do
            if abs(part.x-car.x-wheel.x) < 0.1 and abs(part.z-car.z-wheel.z) < 0.1 and abs(part.y-expected) < 0.08 then
                assert(abs(part.y-expected) < 0.001, car.spec.name .. " tyre missed the road")
                match = true
            end
        end
        assert(match, car.spec.name .. " missing individual wheel")
    end
end

-- A single state must drive the colour, reflection and shadow passes, even
-- when the driver, custom rims and a damage layer all use the same car.
local function passes(car, mass)
    local bump, samples, hooks = 0, 0, 0
    local world = {}
    function world:height(x, z)
        samples = samples + 1
        return 7 + (x <= 700 and z < 0 and bump or 0)
    end
    car.x, car.id, car.model, car.roof, car.crank, car.driver = 700, 1, 1, 0.3, 0.7, 1
    Tuning.apply(car, Tuning.stock)
    if car.kind ~= 1 and not car.spec.cycle then
        car.fit.rim = 2
        Tuning.apply(car, Tuning.encode(car.fit))
    end
    local fleet = {list = {car}, world = world}
    local camera = {eye = {x = 700, y = 8, z = 7}, yaw = 0}
    local s = Suspension.step(world, car, 0, mass)
    bump = 0.115
    Suspension.step(world, car, 1/60, mass, 2, 1)
    local y, speed, pitch, roll = s.y, s.vertical, slope(fleet, car)
    assert(samples == 8 and y > car.y)
    function fleet.drawDamage(renderer, vehicle, tilt, bank, level, shadow)
        assert(vehicle == car and pitch == tilt and roll == bank)
        assert(level == ((shadow or camera.reflected) and 1 or 0))
        assert(renderer[1].y == Chassis.bodyY(car))
        hooks = hooks + 1
    end
    local function draw(shadow, reflected)
        local slots = {contacts = 0}
        slots.weathered = ignore
        function slots:draw(_, x, h, z) self[#self+1] = {x = x, y = h, z = z} end
        function slots:contact() self.contacts = self.contacts+1 end
        camera.reflected = reflected
        render(fleet, slots, camera, shadow)
        wheels(slots, car)
        return slots.contacts
    end
    assert(draw(true) == #s.wheels and draw(false, true) == #s.wheels and draw(false) == 0)
    assert(hooks == 3 and samples == 8 and s.y == y and s.vertical == speed and s.pitch == pitch and s.roll == roll)
    camera.eye.y, camera.eye.z = y, 17
    assert(draw(true) == 0 and draw(false, true) == 0 and draw(false) == 0)
    camera.eye.z = 7
    bump = -0.25
    Suspension.step(world, car, 1/60, mass)
    pitch, roll = slope(fleet, car)
    assert(draw(true) < #s.wheels, "A lifted wheel cast a contact shadow")
end

local function run(vehicle, masses)
    for kind, mass in ipairs(masses) do passes(vehicle(kind), mass) end
    local car = vehicle(1)
    local hill = {height = function(_, x, z) return 7-0.1*x-0.05*z end}
    car.yaw = math.pi/2
    local s = Suspension.step(hill, car, 0, masses[1])
    assert(abs(s.pitch-math.atan(0.1)) < 1e-8 and abs(s.roll-math.atan(0.05)) < 1e-8)
    car.x, car.y = 100, -3
    local landed = Suspension.step(hill, car, 1/60, masses[1])
    assert(abs(landed.y-car.y) < 1e-8 and abs(landed.vertical) < 1e-8)
end

return function(...)
    local previous = Geometry
    Geometry = {new = geometry}
    local ok, failure = pcall(run, ...)
    Geometry = previous
    assert(ok, failure)
end
