package.path = "./?.lua;./?/init.lua;" .. package.path

local Power = require("games.linden.vehicles.power")
local models = require("games.linden.vehicles.catalog")
local Tuning = require("games.linden.vehicles.tuning")
local masses = {1190, 1120, 1860, 1710, 2290, 2240, 1850, 6480, 8920, 1260, 1480, 90, 97, 178, 272, 1420, 5150, 1610, 1365, 1290}
local kinds = {"petrol", "petrol", "electric", "diesel", "electric", "diesel", "petrol",
               "diesel", "diesel", "petrol", "petrol", "pedal", "electric", "petrol", "petrol", "petrol", "diesel", "petrol", "petrol", "petrol"}

-- Cars drive in vehicles/dynamics. Here they run along a line with a fixed grip to compare all engines alike.
local function new(kind, speed, gear)
    local model = models[kind]
    local spec = model.cycle and model or setmetatable({acceleration = 4.2, limit = 20}, {__index = model})
    local car = {kind = kind, spec = spec, speed = speed or 0, gear = gear}
    Tuning.apply(car, Tuning.stock)
    return car
end

local function near(a, b)
    assert(math.abs(a-b) < 1e-8, ("Expected %.12g, got %.12g"):format(b, a))
end

local function step(car, gas, dt, brake, limit, grade, wind)
    local before = car.speed
    local speed = Power.step(car, gas, brake, limit or 20, dt or 1/60, grade, wind)
    assert(car.speed == before, "Power committed motion before collision resolution")
    assert(car.energy >= 0 and car.energy <= 1)
    car.speed = speed
    return speed
end

-- A common straight with a quadratic air load exercises every garage ID.
assert(#models == #masses)
for id, model in ipairs(models) do
    local car = new(id)
    local p = Power.spec(car)
    assert(p == Power.spec(new(id)) and p.kind == kinds[id] and p.mass == masses[id])
    assert(not pcall(function() p.mass = 1 end) and not pcall(function() p.ratios[1] = 0 end))
    assert(p.mass == masses[id] and p.ratios[1] > 0 and (p.capacity == 0) == (id == 12))
    assert(p.torque(p.idle) > 0 and p.torque(p.redline) == 0)
    for i = 2, p.gears do
        assert(p.ratios[i] < p.ratios[i-1])
        assert(p.up * 0.72 * p.ratios[i] / p.ratios[i-1] > p.down, "No shift hysteresis")
    end
    for tick = 1, 900 do
        local v = step(car, 1, 1/60, false, 25, 0, -0.4*car.speed^2)
        assert(v > 0 and v <= car.spec.limit and car.gear >= 1 and car.gear <= p.gears, model.name)
        local rpm = v * 30 * p.final * p.ratios[car.gear] / (math.pi * car.spec.radius)
        near(car.rpm, math.max(p.idle, rpm))
    end
    assert(car.speed > 0.9 * math.min(25, car.spec.limit), model.name)
    -- The supersport cars run this fast in its first gear.
    if p.idle > 0 then assert(car.gear >= ((id == 16 or id > 17) and 1 or 2)) else assert(car.gear == 1 and not car.shift) end
    assert((car.energy == 1) == (id == 12))
    assert(step(car, 1, 4, true) == 0 and car.gear == 0 and not car.shift)
    assert(step(car, -1, 4) == -1.3 and car.gear == -1)
end

require("tests.vehicle_power_gears")(new, step, near)
require("tests.vehicle_power_energy")(new, step, near)
require("tests.vehicle_power_road")(new, step, near)
print("PASS power | 15 profiles, shifting, energy, wind, grade and damage")
