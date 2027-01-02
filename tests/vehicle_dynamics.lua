local Damage = require("games.linden.vehicles.damage.wear")
local Power = require("games.linden.vehicles.power")
local Range = require("tests.driving_range")
local Setup = require("games.linden.vehicles.dynamics.setup")
local models = require("games.linden.vehicles.catalog")
local road, kmh = Range.new(), 1 / 3.6
local cars = {1, 2, 3, 4, 5, 6, 7, 10, 11, 16, 18, 19, 20}
local gas = {forward = 1}

local function hundred(kind, look) return Range.sprint(road, Range.car(kind, 0, look), 100 * kmh) end
local function braking(kind, look) return Range.stop(road, Range.car(kind, 100 * kmh, look)) end
local function top(kind, look, unleashed)
    local car = Range.car(kind, 45, look)
    car.unleashed = unleashed
    Range.run(road, car, gas, 45)
    return car.speed / kmh
end

-- Every car takes off like its weight and power say, stops within a real distance and leans on its tyres in a bend.
local quickest = {}
for _, kind in ipairs(cars) do
    local time, way = hundred(kind), braking(kind)
    local bend = Range.corner(road, Range.car(kind, 22), 22)
    assert(time > 2.4 and time < 10, kind .. " takes " .. time .. " s to 100 km/h")
    assert(way > 18 and way < 28, kind .. " stops after " .. way .. " m")
    assert(bend > 0.85 and bend < 1.35, kind .. " corners with " .. bend .. " g")
    quickest[kind] = time
end
assert(quickest[16] < quickest[10] and quickest[10] < quickest[1] and quickest[1] < quickest[6])
assert(not hundred(8) and not hundred(9), "Lorry and bus reach 100 km/h")

-- The super sports car would do far more than 280 km/h. Only without the limiter it does.
local held, free = top(16), top(16, nil, true)
assert(held > 276 and held < 281 and free > 340, held .. " / " .. free)
local wild = {motor = 2, chip = 2, charger = 4, exhaust = 2, gearbox = 2, nitro = 3}
assert(top(16, wild) < 281)
assert(top(8) < 97 and top(9) < 97)

-- A limiter that comes back brings a faster car down gently instead of stopping it.
local car = Range.car(16, 90)
Range.run(road, car, gas, 0.1)
assert(car.speed > 85)
Range.run(road, car, gas, 8)
assert(car.speed / kmh < 281)

-- Each part does what the workshop promises.
local stock = {time = hundred(2), top = top(2), way = braking(2), bend = Range.corner(road, Range.car(2, 50), 50)}
for _, look in ipairs({{motor = 2}, {chip = 2}, {charger = 1}, {charger = 2}, {charger = 3}, {charger = 4}, {exhaust = 2}}) do
    local name = next(look)
    assert(hundred(2, look) < stock.time - 0.1 and top(2, look) > stock.top + 2, name .. " brings no power")
end
assert(hundred(2, {gearbox = 2}) < stock.time - 0.1)
assert(hundred(2, {gearing = 1}) < stock.time and top(2, {gearing = 1}) < stock.top - 4)
local strong = {motor = 2, chip = 2, charger = 4, exhaust = 2}
local long = {motor = 2, chip = 2, charger = 4, exhaust = 2, gearing = 2}
assert(top(2, long) > top(2, strong) + 5, "A strong engine does not use the long axle")
assert(braking(2, {brakes = 2}) < 0.95 * stock.way and braking(2, {brakes = 2, tyres = 2}) < braking(2, {brakes = 2}) - 0.5)
for _, look in ipairs({{tyres = 2}, {spoiler = 4}, {kit = 2}}) do
    assert(Range.corner(road, Range.car(2, 50, look), 50) > stock.bend + 0.03, next(look) .. " brings no grip")
end
assert(top(2, {spoiler = 4}) < stock.top - 2, "The big wing costs no top speed")

-- A turbo builds up slowly, a compressor answers at once.
local function pressure(charger)
    local one = Range.car(2, 20, {charger = charger})
    one.rpm = 4000
    Range.run(road, one, gas, 0.25)
    return one.boost
end
assert(pressure(3) > 2 * pressure(2) and pressure(1) > pressure(2))

-- Nitrous oxide pushes for a few seconds, then the bottle fills up again.
local plain, boosted = Range.car(2, 25), Range.car(2, 25, {nitro = 1})
Range.run(road, plain, {forward = 1, control = true}, 3)
Range.run(road, boosted, {forward = 1, control = true}, 3)
assert(boosted.speed > plain.speed + 3 and boosted.burning and boosted.nitro < 0.3 and not plain.burning)
Range.run(road, boosted, {forward = 1, control = true}, 3)
assert(boosted.nitro < 0.02)
Range.run(road, boosted, gas, 30)
assert(boosted.nitro > 0.38 and not boosted.burning)

-- The handbrake swings the tail round, and the car catches itself afterwards.
car = Range.car(10, 22)
Range.run(road, car, {right = 1, run = true}, 0.8)
local _, aside = require("games.linden.vehicles.dynamics").velocity(car)
assert(math.abs(aside) > 4, "The tail stays in line")
Range.run(road, car, gas, 3)
_, aside = require("games.linden.vehicles.dynamics").velocity(car)
assert(math.abs(aside) < 1 and car.speed > 10, "The slide ends in a spin")

-- At speed the same key turns the wheels less, and nobody spins from full lock alone.
for _, kind in ipairs(cars) do
    car = Range.car(kind, 45)
    Range.run(road, car, {forward = 1, right = 1}, 2)
    _, aside = require("games.linden.vehicles.dynamics").velocity(car)
    assert(car.steer < 0.3 and math.abs(aside) < 0.5 * car.speed, kind .. " spins on the motorway")
end

-- Rain lengthens the way to a stop, wet tyres win some of it back and semi-slicks lose more.
local rain = Range.new({weather = {1, 1, 0.3, 1, 0}})
local function wet(look) return Range.stop(rain, Range.car(2, 100 * kmh, look)) end
assert(wet() > stock.way + 2 and wet({tyres = 3}) < wet() and wet({tyres = 2}) > wet() + 2)
assert(Range.corner(rain, Range.car(2, 22), 22) < 0.87 * Range.corner(road, Range.car(2, 22), 22))

-- A parked car stays on a hill, a climb costs speed.
local hill = Range.new({height = function(_, z) return -0.12 * z end})
car = Range.car(6)
Range.run(hill, car, nil, 5)
assert(car.z == 0 and car.speed == 0, "The car rolls away")
assert(Range.sprint(hill, Range.car(6), 80 * kmh) > Range.sprint(road, Range.car(6), 80 * kmh) + 0.8)

-- Dents cost power and grip, bent arms pull to one side and a wreck stays where it is.
local bent = {damage = 0.7, dents = 0}
assert(Damage(bent).power < 0.8 and Damage({damage = 0, dents = 0}).power == 1)
car = Range.car(2)
car.damage = 0.7
assert(Range.sprint(road, car, 100 * kmh) > stock.time + 1)
car = Range.car(2)
car.damage = 1
Range.run(road, car, gas, 2)
assert(car.speed == 0 and car.rpm == 0)

-- Added weight counts.
assert(Setup.read(Range.car(2, 0, {charger = 4})).mass == Power.spec(Range.car(2)).mass + 48)
assert(Setup.read(Range.car(2, 0, {kit = 3})).mass == Power.spec(Range.car(2)).mass - 85)

-- Two machines that start from the same numbers arrive at the same place.
local a, b = Range.car(11, 10), Range.car(11, 10)
for i = 1, 600 do
    local move = {forward = i % 200 < 150 and 1 or -1, right = math.sin(i / 40), run = i % 170 < 20}
    Range.run(road, a, move, 1 / 60)
    Range.run(road, b, move, 1 / 60)
end
assert(a.x == b.x and a.z == b.z and a.yaw == b.yaw)
assert(#models == 20)
print("PASS vehicle_dynamics | launch, limiter, brakes, bends, parts, handbrake, rain, hills and damage")
