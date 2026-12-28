local Power = require("games.linden.vehicles.power")

return function(new, step, near)
    -- Positive wind pushes towards the nose, positive grade towards the rear.
    for _, id in ipairs({1, 3, 8, 9, 12, 13}) do
        local mass = Power.spec(new(id)).mass
        for _, sign in ipairs({-1, 1}) do
            local function velocity(grade, wind)
                return step(new(id, sign, sign), sign, 1/60, false, 20, grade, wind)
            end
            local flat = velocity(0, 0)
            near(velocity(0, 120) - flat, 120 / (60 * mass))
            near(velocity(0, -120) - flat, -120 / (60 * mass))
            near(velocity(0.1, 0) - flat, -9.81 * 0.1 / (60 * math.sqrt(1.01)))
            near(velocity(-0.1, 0) - flat, 9.81 * 0.1 / (60 * math.sqrt(1.01)))
        end
        local car = new(id)
        assert(step(car, 0, 1, false, 20, -0.2, 200) == 0)
        assert(step(car, 1, 1, true, 20, 0.2, -200) == 0)
    end

    -- The governor honours analogue throttle and changing road limits without
    -- cutting the speed instantaneously or making a tuned car faster at the top.
    local car = new(1)
    near(step(car, 0.5, 6, false, 14), 7)
    near(step(car, 1, 10), 20)
    assert(step(car, 1, 1/60, false, 6) > 19)
    near(step(car, 1, 4, false, 6), 6)
    for tier = 0, 2 do
        car = new(1)
        car.fit.motor, car.fit.brakes = tier, tier
        near(step(car, 1, 0.5), 2.1 * (1 + 0.16 * tier))
        near(step(car, 1, 10), 20)
        near(step(car, 1, 0.5, true), 20 - 0.5 * (10 * (1 + 0.14 * tier) + 9.81 * 0.012))
    end

    -- Increasing damage reduces wheel force. A total loss remains at rest even
    -- under throttle on a downhill slope until the damage is cleared.
    for _, id in ipairs({1, 3, 8, 12, 13}) do
        local last = math.huge
        for _, damage in ipairs({0, 0.5, 0.9, 0.999}) do
            car = new(id)
            car.damage = damage
            local v = step(car, 1, 0.5)
            assert(v > 0 and v < last)
            last = v
        end
        local stored = car.energy
        car.damage, car.shift = 1, 0.1
        assert(step(car, 1, 1, false, 20, -0.3, 500) == 0)
        assert(car.energy == stored and car.rpm == 0 and car.gear == 0 and not car.shift)
        car.damage = 0
        assert(step(car, -1) < 0)
    end
end
