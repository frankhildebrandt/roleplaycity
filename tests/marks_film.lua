local matter = require("games.linden.scenery.marks.kinds").matter

-- Reconstruct the two ends exactly as the fragment shader does, before age and distance fading.
local function edge(mark, side)
    return math.min(1, mark.strength * math.exp(-side * mark.length * 0.5 * (mark.falloff or 0)))
end

-- Accelerate across the field boundary so the two adjoining segments differ in length.
local function dirt(route, moisture, rate)
    local car, made, roll = route(-660, 800, -math.pi / 2)
    roll(3, moisture)
    local start = #made + 1
    roll(1, moisture, 0, 0.071)
    car.speed = 20
    roll(1, moisture, 0, 0.071)
    local first, second = made[start], made[start + 2]
    assert(first.matter == matter.dirt and second.matter == matter.dirt and first.length < second.length)
    assert(math.abs(edge(first, 1) - edge(second, -1)) < 1e-6, "Discontinuous dirt film")
    assert(math.abs(first.falloff - rate) < 1e-6 and math.abs(second.falloff - rate) < 1e-6)
    return edge(first, 1), edge(second, -1)
end

-- Unequal wheel loads and slip also change the rate of water transfer on a dry road.
local function wet(route, load, spin)
    local car, made, roll = route(-108, 60, 0)
    car.suspension = {pitch = 0, roll = 0, y = 0, laden = 1000, wheels = {{}, {load = load}, {}, {load = load}}}
    car.spin = spin
    roll(2, 1)
    roll(2, 0)
    local first, second = made[1], made[3]
    assert(first.matter == matter.wet and second.matter == matter.wet)
    assert(math.abs(edge(first, 1) - edge(second, -1)) < 1e-6, "Discontinuous water film")
    return first.falloff
end

return function(route)
    dirt(route, 0, 0.42)
    dirt(route, 0.7, 1.008)
    local before, after = dirt(route, 1, 1.26)
    print(("marks | rinsed dirt at join %.6f -> %.6f"):format(before, after))
    local light, heavy, spin = wet(route, 1500, 0), wet(route, 3700, 0), wet(route, 1500, 3)
    assert(light < heavy and light < spin)
    print(("marks | water falloff per metre, light %.3f, heavy %.3f, spin %.3f"):format(light, heavy, spin))

    local car, made, roll = route(-108, 60, 0)
    roll(2, 1)
    car.spin = 7
    roll(2, 0)
    assert(made[1].matter == matter.wet and made[3].matter == matter.rubber and not made[3].falloff)
end
