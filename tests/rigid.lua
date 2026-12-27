local function advance(world, steps)
    for _ = 1, steps do world:step(1/120) end
end

local function near(value, expected, tolerance)
    assert(math.abs(value - expected) < (tolerance or 1e-8), value .. " should be near " .. expected)
end

-- Keep sub-millimetre offsets at the edges of the map.
local far = 7000.000123456
local w = Physics.new(-9.81)
w:box(0, 0, 20, 1, 20, far, -0.5, -far, 0, 0, 0, 1, 0.85, 0)
w:box(1, 5, 0.44, 1, 0.48, far, 2, -far, 0, 0, 0, 1, 0.85, 0)
advance(w, 30)
local x, y, z = w:state(1)
near(x, far)
near(y, 2 - 0.5 * 9.81 * 0.25^2, 0.015)
near(z, -far)
advance(w, 300)
local _, height, _, _, _, _, _, asleep = w:state(1)
near(height, 0.5, 0.02)
assert(asleep)

-- A gentle nudge rocks the box. A stronger one at the top tips it onto its side.
w:impulse(1, 1, 0, 0, far - 0.22, 0.96, -far)
assert(not select(8, w:state(1)))
advance(w, 300)
near(select(2, w:state(1)), 0.5, 0.02)
w:impulse(1, 7, 0, 0, far - 0.22, 0.96, -far)
advance(w, 500)
local left, low, _, qx, qy, qz, qw, still = w:state(1)
assert(left > far + 0.4 and still)
near(low, 0.22, 0.02)
near(1 - 2 * (qx^2 + qz^2), 0, 0.05)
near(qx^2 + qy^2 + qz^2 + qw^2, 1)

-- Holding an object suspends gravity and impulses. Releasing it restores both.
w:kinematic(1, true)
w:place(1, far, 2, -far, 0, 0, 0, 2)
w:impulse(1, 5, 0, 0, far, 2, -far)
advance(w, 150)
near(w:state(1), far)
near(select(2, w:state(1)), 2)
w:kinematic(1, false)
w:impulse(1, 5, 0, 0, far, 2, -far)
advance(w, 30)
near(w:state(1), far + 0.25)
assert(select(2, w:state(1)) < 1.8)

-- The moving box is yawed relative to the tilted support. Check the actual plane of contact.
local ramp = Physics.new(-9.81)
local a, b = math.sin(0.15), math.cos(0.15)
local c, d = math.sin(0.28), math.cos(0.28)
ramp:box(-1, 0, 12, 0.4, 8, -far, 1, far, 0, 0, a, b, 0.85, 0)
ramp:box(1, 5, 0.9, 0.5, 0.75, -far + 1, 2.5, far, -a*c, b*c, a*d, b*d, 0.85, 0)
advance(ramp, 500)
local rx, ry, _, _, _, _, _, resting = ramp:state(1)
assert(resting)
near(-math.sin(0.3) * (rx + far) + math.cos(0.3) * (ry - 1), 0.45, 0.02)
assert(ramp:remove(-1) and not ramp:remove(-1))
advance(ramp, 40)
assert(select(2, ramp:state(1)) < ry - 0.4)

-- A sleeping body must fall when its support is moved in a single step.
for _, mass in ipairs({0, 5}) do
    local stack = Physics.new(-9.81)
    stack:box(0, 0, 20, 1, 20, 0, -0.5, 0, 0, 0, 0, 1, 0.6, 0)
    stack:box(1, mass, 2, 0.75, 2, 0, 0.375, 0, 0, 0, 0, 1, 0.65, 0)
    stack:box(2, 2, 0.4, 0.75, 0.4, 0, 1.14, 0, 0, 0, 0, 1, 0.7, 0)
    advance(stack, 450)
    assert(select(8, stack:state(2)))
    if mass > 0 then stack:kinematic(1, true) end
    stack:place(1, 4, 0.375, 0, 0, 0, 0, 1)
    advance(stack, 100)
    near(select(2, stack:state(2)), 0.375, 0.02)
end

-- Rotate a non-cubic box by 90 degrees. A world Z torque now acts on the local X inertia.
local free = Physics.new(0)
free:box(1, 2, 2, 1, 0.5, 0, 0, 0, 0, 1, 0, 1, 0.3, 0)
free:impulse(1, 2, 0, 0, 0, 0.5, 0)
advance(free, 1)
local dx, _, _, i, _, k, r = free:state(1)
near(dx, 1/120)
near(i/r, 0.02, 0.0001)
near(k/r, -0.02, 0.0001)
free:place(1, 0, 0, 0, 0, 0, 0, 2)
advance(free, 20)
near(free:state(1), 0)
near(select(7, free:state(1)), 1)

-- A sliding body loses momentum to a rough floor.
local function slide(friction)
    local world = Physics.new(-9.81)
    world:box(1, 0, 20, 1, 20, 0, -0.5, 0, 0, 0, 0, 1, friction, 0)
    world:box(2, 1, 1, 0.25, 1, 0, 0.125, 0, 0, 0, 0, 1, friction, 0)
    world:velocity(2, 2, 0, 0)
    advance(world, 240)
    return world:state(2)
end
assert(slide(0) > 3.9 and slide(0.8) < 0.5)

-- A collision wakes the other body and transfers momentum according to restitution.
local function collide(restitution)
    local world = Physics.new(0)
    world:box(1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 1, 0.3, restitution)
    world:box(2, 1, 1, 1, 1, 2, 0, 0, 0, 0, 0, 1, 0.3, restitution)
    world:sleep(2, true)
    assert(select(8, world:state(2)))
    world:velocity(1, 3, 0, 0)
    advance(world, 100)
    return world:state(2)
end
assert(collide(0.8) > collide(0) + 0.4)

-- Failed calls leave the current body intact. Removed IDs can safely be reused.
assert(not pcall(free.step, free, 0))
assert(not pcall(free.velocity, free, 1, math.huge, 0, 0))
assert(not pcall(free.place, free, 1, 0, 0, 0, 0, 0, 0, 0))
assert(not pcall(free.box, free, 1, 1, 1, 1, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0))
near(free:state(1), 0)
assert(free:remove(1) and not pcall(free.state, free, 1))
free:box(1, 1, 1, 1, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0)
near(free:state(1), 3)
