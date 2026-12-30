local Power = require("games.linden.vehicles.power")

return function(new, step, near)
    -- Below the kickdown the gearbox stays in the higher gear and shifts early.
    local part = 0.9
    local car = new(1, 13, 2)
    local p, radius = Power.spec(car), car.spec.radius
    local shaft = 30 * p.final / (math.pi * radius)
    near(p.torque(2375), 153)
    assert(p.torque(5900) < p.torque(3100))
    local force = p.torque(13 * shaft * 2.05) * 2.05 * 4.11 * 0.9 * part / radius
    near(step(car, part), 13 + (force / 1190 - 9.81 * 0.012) / 60)
    local taller = new(1, 13, 2)
    taller.spec = setmetatable({radius = 1.1 * radius}, {__index = taller.spec})
    assert(step(taller, part) < car.speed and taller.rpm < car.rpm)

    -- Torque is interrupted for the calibrated time. A snapshot mid-shift
    -- needs only the public vehicle fields to continue the same acceleration.
    local up = p.up * (0.72 + 0.28 * part) / (shaft * p.ratios[1])
    car = new(1, up + 0.01, 1)
    local before = car.speed
    assert(step(car, part, 0.01) < before and car.gear == 2 and car.rpm < p.up)
    near(car.shift, p.shiftTime - 0.01)
    local replica = new(1, car.speed, car.gear)
    replica.shift, replica.energy, replica.rpm = car.shift, car.energy, car.rpm
    step(car, part, car.shift)
    near(car.speed, before - p.shiftTime * 9.81 * 0.012)
    assert(step(car, part, 0.1) > before and not car.shift)
    for _ = 1, 28 do step(replica, part, 0.01) end
    assert(replica.gear == car.gear and not replica.shift)
    assert(math.abs(replica.speed-car.speed) < 0.001)
    assert(math.abs(replica.energy-car.energy) < 1e-7)

    -- The same road speed can retain either gear, depending on recent load.
    car, replica = new(1, 9.6, 1), new(1, 9.6, 1)
    step(car, 1)
    step(replica, 0.5)
    assert(car.gear == 1 and replica.gear == 2)
    step(replica, part, 3, false, 9.6 / part)
    assert(replica.gear == 2 and not replica.shift)
    step(replica, 1)
    assert(replica.gear == 1 and replica.shift, "No kickdown")
    replica.gear, replica.shift = 2, nil
    replica.speed = p.down / (shaft * p.ratios[2]) - 0.01
    step(replica, 1)
    assert(replica.gear == 1 and replica.shift)

    -- On a sustained climb the scooter must survive the torque interruption
    -- before selecting second. Otherwise it keeps falling back to first.
    for _, hill in ipairs({{0.12, 0.6, 1}, {0.16, 0.9, 2}}) do
        local slope, gas, expected = unpack(hill)
        local scooter = new(14)
        for tick = 1, 60 * 45 do
            step(scooter, gas, 1/60, false, 20, slope, -0.4 * scooter.speed^2)
            if tick > 60 * 10 then assert(scooter.gear == expected, "Gear hunting uphill") end
        end
    end

    -- A direction key is a brake first. The neutral pause works both ways.
    car = new(1, 4)
    for _, sign in ipairs({-1, 1}) do
        for _ = 1, 60 do
            if car.speed == 0 then break end
            assert(sign * step(car, sign) <= 0)
        end
        assert(car.gear == 0 and car.shift == 0.18)
        assert(step(car, sign, 0.17) == 0 and car.gear == 0)
        assert(sign * step(car, sign, 1) > 0 and car.gear == sign)
        near(car.rpm, math.max(p.idle, math.abs(car.speed) * shaft * p.ratios[sign]))
    end
    assert(step(car, 1, 1, true) == 0 and car.gear == 0 and car.rpm == p.idle)
    assert(step(car, -1) < 0)
end
