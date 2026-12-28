-- Strike the body and bumper just behind the end face, where a flat chamfer would be obvious.
local function ends(g, level, side, sign)
    local car = g.car
    local maxError = level == 0 and 0.005 or 0.012
    local z = sign < 0 and car.frontZ or car.rearZ
    for _, t in ipairs({0.22,0.42,0.66}) do
        local drop = 1-math.sqrt(1-(1-t)^2)
        local x = g:depth(1, side, car.belt-0.009, sign*(car.bodyZ-car.bevel*t))
        local bumper = g:depth(1, side, car.plateY, z-sign*0.112*t)
        assert(math.abs(x-car.stripeX+car.bevel*drop) < maxError, "Flat wing corner")
        assert(math.abs(bumper-car.stripeX-0.006+0.112*drop) < maxError, "Flat bumper corner")
    end
end

-- Sweep inside and outside the opening to bound the chord error of the arch.
local function arch(g, side, axle)
    local car = g.car
    local function hit(radius, angle)
        local y = car.radius+radius*math.sin(angle)
        local z = axle*car.axle+radius*math.cos(angle)
        return g:depth(1, side, y, z)
    end
    for i = 0, 36 do
        local angle = math.pi*i/36
        assert(hit(car.radius+0.052, angle) < car.track, "Angular wheel opening")
        assert(hit(car.radius+0.066, angle) > car.stripeX, "Missing arch lip")
    end
end

return function(g, level)
    local car = g.car
    assert(car.smooth > 180/car.archSteps and car.smooth < 90)
    for side = -1, 1, 2 do
        local function roof(drop)
            return g:depth(1, side, car.roofY-drop, car.roofZ)
        end
        local top, middle, base = roof(0.002), roof(0.03), roof(0.06)
        assert(top < middle and middle < base and middle-top > 1.5*(base-middle), "Flat roof bevel")
        for sign = -1, 1, 2 do
            ends(g, level, side, sign)
            if level == 0 then arch(g, side, sign) end
        end
    end
end
