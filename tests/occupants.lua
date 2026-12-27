local Occupants = require("engine.world.occupants")
local radius = 0.32
local crowd = Occupants.new(radius)

local function actor(x, z)
    return {x = x, z = z, yaw = 0, state = {}}
end

local function ground(player, x)
    return (player.floorY or 0) + (player.slope or 0)*x + (player.state.lift or 0)
end

local a, b = actor(-1, 0), actor(0, 0)
crowd:begin({[4] = a, [128] = b}, ground)
assert(not crowd:occupied(a, a.x, a.z, 0))
assert(not crowd:blocked(a, -0.64, 0))
assert(crowd:blocked(a, -0.63, 0))
assert(crowd:occupied(a, -0.59, 0, 0) and not crowd:occupied(a, -0.59, 0, 0, 0.25))
assert(crowd:occupied(a, -0.73, 0, 0, 0.45))

-- A glancing step can have two clear endpoints but cross the other body.
a.x, a.z = -0.05, 0.639
assert(not crowd:occupied(a, 0.05, a.z, 0) and crowd:blocked(a, 0.05, a.z))
a.z = 0.64
assert(not crowd:blocked(a, 0.05, a.z))
a.x, a.z = -2, -2
assert(crowd:blocked(a, 2, 2))
assert(not crowd:occupied(a, 2, 2, 0))

-- Overlap recovery cannot turn into a shortcut through this player or a third.
a.x, a.z = 0, 0
assert(not crowd:blocked(a, -0.1, 0) and crowd:occupied(a, -0.1, 0, 0))
a.x = -0.1
assert(not crowd:blocked(a, -0.2, 0) and not crowd:blocked(a, -0.1, 0.1))
assert(crowd:blocked(a, -0.05, 0) and crowd:blocked(a, 0.9, 0))
local c = actor(-0.80, 0)
crowd:update(c)
assert(crowd:blocked(a, -0.2, 0))
crowd:remove(c)
assert(not crowd:blocked(a, -0.2, 0))

-- Two walkers in a one-person passage cannot swap sides or push each other.
a.x, b.x = -1.05, 1.05
local function walk(player, dx, dz)
    if not crowd:blocked(player, player.x + dx, player.z) then player.x = player.x + dx end
    if not crowd:blocked(player, player.x, player.z + dz) then player.z = player.z + dz end
    crowd:update(player)
end
for _ = 1, 30 do
    crowd:begin({a, b}, ground)
    walk(a, 0.09, 0)
    walk(b, -0.09, 0)
    assert(b.x - a.x >= 2*radius)
end
assert(b.x - a.x < 2*radius + 0.09)
local wall = b.x
for _ = 1, 18 do walk(a, 0.07, 0.06) end
assert(a.x > b.x and a.z > 1 and b.x == wall and b.z == 0)

-- A narrow two-person passage just fits both walkers. The second axis uses the accepted first step.
a.x, a.z, b.x, b.z = -1, -radius, 1, radius
crowd:begin({a, b}, ground)
for _ = 1, 20 do
    walk(a, 0.09, 0)
    walk(b, -0.09, 0)
end
assert(a.x > 0.7 and b.x < -0.7)
a.x, a.z, b.x, b.z = -0.5, -0.5, 0, 0
crowd:begin({a, b}, ground)
walk(a, 0.04, 0.06)
assert(a.x > -0.5 and a.z == -0.5)

-- Physical heights, including lift and the proposed step on a ramp, decide contact.
a.x, a.z, b.x = -0.71, 0, 0
a.state.floor, b.state.floor = 3, 0
crowd:begin({a, b}, ground)
assert(crowd:blocked(a, -0.61, 0))
assert(crowd:occupied(a, 0, 0, 1.79) and crowd:occupied(a, 0, 0, -1.79))
assert(not crowd:occupied(a, 0, 0, 1.80) and not crowd:occupied(a, 0.45, 0, 1.75))
for _, level in ipairs({-3, 3}) do
    b.floorY = level
    crowd:update(b)
    assert(not crowd:blocked(a, 0.71, 0) and not crowd:occupied(a, 0, 0, 0))
end
b.floorY, b.state.lift = -3, 3.2
crowd:update(b)
assert(crowd:blocked(a, -0.61, 0))
a.floorY, a.slope = 2.2, 0
assert(not crowd:blocked(a, 0, 0))
a.slope = 1.4
assert(crowd:blocked(a, -0.6, 0))
a.x, a.floorY, a.slope = -1, 2.2, 2
assert(crowd:blocked(a, 1, 0), "Missed a mid-step contact on a slope")

-- A seat lowers the head and extends the shins in the direction of view.
b = actor(0, 0)
b.state.sitting = true
crowd:begin({b}, ground)
assert(crowd:occupied(a, 0, -0.85, 0) and not crowd:occupied(a, 0, 0.85, 0))
assert(not crowd:occupied(a, 0, -0.85, 0.7))
assert(crowd:occupied(a, 0, 0, 1.35) and not crowd:occupied(a, 0, 0, 1.45))
b.yaw = math.pi/2
crowd:update(b)
assert(crowd:occupied(a, -0.85, 0, 0) and not crowd:occupied(a, 0, -0.85, 0))

-- Rotated beds and fallen actors cover both ends of the body, at different heights.
b.state.sitting, b.state.bed = false, 1
crowd:update(b)
assert(crowd:occupied(a, -1.05, 0, 0) and crowd:occupied(a, 1.05, 0, 0))
assert(not crowd:occupied(a, 0, 0.7, 0) and not crowd:occupied(a, 0, 0, 1.4))
assert(crowd:occupied(a, 0, 0, 0.7) and not crowd:occupied(a, 0, 0, -1.2))
b.state.bed, b.state.ragdoll = nil, true
crowd:update(b)
assert(crowd:occupied(a, -1.05, 0, 0) and crowd:occupied(a, 1.05, 0, 0))
assert(not crowd:occupied(a, 0, 0, 0.7))

-- A driver still needs space to exit. Creation, replacement and departure take effect immediately.
a, b = actor(-1, 0), actor(0, 0)
b.managed = true
crowd:begin({a, b}, ground)
assert(not crowd:blocked(a, 0, 0) and not crowd:blocked(b, -1, 0))
assert(not crowd:occupied(a, 0, 0, 0) and crowd:occupied(b, -1, 0, 0))
b.created = true
crowd:update(b)
assert(crowd:blocked(a, 0, 0))
b.state.car = 1
crowd:update(b)
assert(not crowd:blocked(a, 0, 0) and not crowd:blocked(b, -1, 0))
assert(crowd:occupied(b, -1, 0, 0))
b.state.car, b.x = nil, 2
crowd:update(b)
assert(crowd:occupied(a, 2, 0, 0))
crowd:begin({a}, ground)
assert(not crowd:occupied(a, 2, 0, 0))
crowd:remove(a)
assert(not crowd:occupied(b, -1, 0, 0))

-- Cross a cell boundary and keep a neighbour in the old cell. Only close actors require floor samples.
local samples = 0
crowd:begin({}, function(player)
    samples = samples + 1
    return player.floorY or 0
end)
a, b = actor(-7000.1, -0.01), actor(-7000.1, -1.2)
crowd:update(a)
crowd:update(b)
assert(not crowd:occupied(c, 7000, 0, 0) and samples == 0)
assert(crowd:occupied(c, a.x, 0.5, 0) and crowd:occupied(c, a.x, 0.5, 0) and samples == 1)
a.z = 2.8
crowd:update(a)
assert(not crowd:occupied(c, a.x, 0.5, 0) and crowd:occupied(c, a.x, 3.2, 0))
assert(crowd:occupied(c, b.x, b.z, 0))
a.floorY = 3
crowd:update(a)
assert(not crowd:occupied(c, a.x, 3.2, 0))
