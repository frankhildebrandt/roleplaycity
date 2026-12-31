local Range = require("tests.driving_range")
local Tuning = require("games.linden.vehicles.tuning")
local Setting = require("games.linden.vehicles.tuning.setting")
local Setup = require("games.linden.vehicles.dynamics.setup")
local Drive = require("games.linden.vehicles.drive")
local Suspension = require("games.linden.vehicles.suspension")
local models = require("games.linden.vehicles.catalog")

-- Every value has one spelling, values outside the range are refused, and the factory adds nothing to the code.
local spec = models[2]
local stock = Tuning.decode(spec, Tuning.stock)
assert(Tuning.encode(stock) == Tuning.stock)
for _, field in ipairs(Setting.fields) do
    assert(stock[field.key] == 0 and field.low <= 0 and field.high > 0 and field.show(field.high) ~= field.show(0))
    for _, value in ipairs({field.low < 0 and field.low or 1, field.low < 0 and -1 or 2, 1, field.high}) do
        local fit = Tuning.decode(spec, Tuning.stock)
        fit[field.key] = value
        local code = Tuning.encode(fit)
        assert(#code == Tuning.width and Tuning.trim(Tuning.pad(code)) == code)
        local read = assert(Tuning.decode(spec, code), field.key)
        assert(read[field.key] == value and Tuning.encode(read) == code)
        assert(not Tuning.decode(models[13], code), "A cycle has nothing to tune")
    end
    for _, value in ipairs({field.low - 1, field.high + 1}) do
        local fit = Tuning.decode(spec, Tuning.stock)
        fit[field.key] = value
        assert(not Tuning.decode(spec, Tuning.encode(fit)), field.key)
    end
end
assert(not Tuning.decode(spec, Tuning.pad(Tuning.stock)), "The factory has one spelling")

-- The fine tuning moves the numbers of the drive and leaves the bodywork alone.
local function setup(look) return Setup.read(Range.car(2, 0, look)) end
local plain, heavy = setup(), setup({heft = 100, stop = 50, hold = 20, balance = -50})
assert(math.abs(heavy.mass / plain.mass - 2) < 1e-9 and math.abs(heavy.brake / plain.brake - 3) < 1e-9)
assert(math.abs(heavy.front / plain.front - 1.2) < 1e-9 and math.abs(heavy.rear / plain.rear - 0.6) < 1e-9)
assert(Range.car(2, 0, {power = 50}).shape == Tuning.stock and Range.car(2, 0, {power = 50, motor = 1}).shape ~= Tuning.stock)
assert(Range.car(2, 0, {height = 50}).drop < 0)

local road = Range.new()
local function sprint(look) return Range.sprint(road, Range.car(2, 0, look), 25) end
assert(sprint({power = 60, hold = 40}) < sprint() and sprint({power = -40}) > sprint())
local function top(look)
    local car, best = Range.car(16, 0, look), 0
    Range.run(road, car, {forward = 1}, 60, function(c) best = math.max(best, c.speed) end)
    return best * 3.6
end
assert(math.abs(top({pace = -180}) - 100) < 3)
local fastest = top({pace = 90, power = 400, wind = -70, hold = 200, heft = -60})
assert(fastest > 300 and fastest < 378, "The packets cannot carry " .. fastest .. " km/h")

-- No corner of the ranges may break the simulation, on a bumpy road with full pedals and quick steering.
local bumps = Range.new({height = function(x, z) return 0.12 * math.sin(z / 7) + 0.05 * math.sin(x / 3) end})
local function finite(car, name)
    for _, key in ipairs({"x", "y", "z", "yaw", "speed", "rpm", "energy", "steer"}) do
        assert(car[key] == car[key] and math.abs(car[key]) < 1e6, name .. " " .. key)
    end
    assert(math.abs(car.speed) < 105, name .. " is too fast for the packets")
end
local function torture(kind, look, name)
    local car = Range.car(kind, 0, look)
    for i = 1, 60 * 12 do
        local phase = math.floor(i / 90)
        local last = car.speed
        Drive.tick(bumps, car, {forward = phase % 4 == 3 and -1 or 1, right = (phase % 3 - 1) * 0.8, run = phase % 5 == 4}, 1 / 60)
        if not car.tumbling then
            Suspension.step(bumps.world, car, 1 / 60, 1200, (car.speed - last) * 60, 0)
            assert(car.suspension.y == car.suspension.y and math.abs(car.suspension.pitch) < 1.2, name)
        end
        car.energy = 1
        finite(car, name)
        if math.abs(car.z) > 9000 or math.abs(car.x) > 9000 then car.x, car.z = 0, 0 end
    end
end
local corners = {{}, {}}
for _, field in ipairs(Setting.fields) do
    corners[1][field.key], corners[2][field.key] = field.low, field.high
    for _, kind in ipairs({2, 9, 16}) do
        for _, value in ipairs({field.low, field.high}) do torture(kind, {[field.key] = value}, field.key .. " " .. value) end
    end
end
for _, kind in ipairs({1, 2, 3, 5, 8, 9, 10, 16}) do
    for i, look in ipairs(corners) do torture(kind, look, "corner " .. i) end
    torture(kind, {power = 400, hold = 200, heft = -60, centre = 80, spring = 300, height = 120, pace = 90, wind = -70}, "rocket")
    torture(kind, {power = 400, hold = -70, balance = -50, heft = -60, spring = -60, delay = -90}, "slippery")
end
print("PASS tuning setting | one spelling, ranges, effect on the drive and every corner on a bumpy road")
