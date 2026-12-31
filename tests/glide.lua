local Glide = require("engine.client.glide")

-- Climb steps of 18 cm like on a stair. The view rises evenly instead of hopping, and never falls far behind.
local glide, last, steepest = Glide.new(), nil, 0
for frame = 0, 240 do
    local t = frame / 60
    local ground = 0.18 * math.floor(t * 5)
    glide:advance(t, 0, -1.8 * t, ground)
    if last then steepest = math.max(steepest, math.abs(glide.height - last)) end
    assert(math.abs(glide.height - ground) < 0.3)
    last = glide.height
end
assert(steepest < 0.03, "The view hops over a step")

-- A lift ride to another storey, a teleport and a long pause cut at once.
glide:advance(4.02, 0, -7.2, last + 3)
assert(glide.cut and glide.height == last + 3)
glide:advance(4.04, 30, 0, 0)
assert(glide.cut and glide.height == 0)
glide:advance(9, 30, 0, 0.5)
assert(glide.cut and glide.height == 0.5)

-- Obstacles pull the view in at once and release it slowly.
assert(glide:reach(1) == 1)
glide:advance(9.02, 30, 0, 0.5)
assert(glide:reach(0.4) == 0.4)
glide:advance(9.04, 30, 0, 0.5)
local free = glide:reach(1)
assert(free > 0.4 and free < 0.5)
