local Power = require("games.linden.vehicles.power")
local kwh = 3600000

return function(new, step, near)
    -- Idle, fuel cut on overrun, and the extra work of climbing at constant speed.
    for _, id in ipairs({1, 4, 8, 14}) do
        local car = new(id)
        local p = Power.spec(car)
        step(car, 0, 10)
        near((1 - car.energy) * p.capacity, p.idleFuel / 360)
        car.speed = 9
        local before = car.energy
        assert(step(car, 0) < 9 and car.rpm > p.idle * 1.35 and car.energy == before)
        step(car, 1, 0.5)
        assert(car.energy < before)
    end
    local flat, uphill = new(1, 14, 2), new(1, 14, 2)
    near(step(flat, 1, 4, false, 14), 14)
    near(step(uphill, 1, 4, false, 14, 0.08), 14)
    local height = 14 * 4 * 0.08 / math.sqrt(1 + 0.08^2)
    near((flat.energy - uphill.energy) * 43, 1190 * 9.81 * height / 8e6)

    -- Regenerative braking must never recover more than the mechanical work
    -- removed from the wheels, or make a full battery brake more weakly.
    for _, id in ipairs({3, 5, 13}) do
        local car = new(id)
        local p = Power.spec(car)
        local joules = p.capacity * kwh
        local speed = car.spec.limit
        step(car, 0, 5)
        assert(car.energy == 1 and car.rpm == 0)
        step(car, 1, 10)
        local spent = (1 - car.energy) * joules
        assert(spent > 0.5 * p.mass * speed^2)
        car.energy = 0.5
        local coast = step(car, 0)
        local recovery = (car.energy - 0.5) * joules
        assert(recovery > 0 and recovery < 0.5 * p.mass * (speed^2 - coast^2))
        local full = new(id, speed)
        car.speed, car.energy = speed, 0.5
        near(step(full, 1, 1/60, true), step(car, 1, 1/60, true))
        assert(full.energy == 1 and car.energy > 0.5)
        near((car.energy - 0.5) * joules, 0.7 * p.regen / 60)
        assert(step(car, 0, 5, true) == 0 and (car.energy - 0.5) * joules < spent)
        local stopped = car.energy
        step(car, 0, 2, true, 20, -0.2, 300)
        assert(car.energy == stopped and car.speed == 0)
        car.speed = -1
        step(car, 0, 0.1)
        assert(car.energy > stopped)
    end

    -- The empty state persists until refuelling or charging, even while rolling.
    for _, id in ipairs({1, 3, 8, 13, 14}) do
        local car = new(id, 4)
        car.energy = 1e-12
        step(car, 1)
        local before = car.speed
        assert(before < 4 and car.energy == 0, "One last full impulse from an empty tank")
        assert(step(car, 1, 0.25) < before and car.energy == 0)
        assert(step(car, -1, 2) == 0 and step(car, 1, 2) == 0 and car.rpm == 0)
        car.energy = 0.3
        assert(step(car, 1) > 0 and car.energy < 0.3)
    end
    local bike = new(12)
    bike.energy = 0
    assert(step(bike, 1, 20) > 0 and bike.energy == 1)
end
