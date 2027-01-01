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

-- In flight the view climbs exactly with the figure and never cuts.
for frame = 1, 240 do
    local t = 9 + frame / 60
    glide:advance(t, 30, 0, 0.5 + 0.1 * frame, nil, true)
    assert(not glide.cut and glide.height == 0.5 + 0.1 * frame, "The view hops while climbing")
end
glide:advance(13.02, 30, 0, 24.5, nil, true)
glide:advance(13.04, 30, 0, 0.5)

-- Obstacles pull the view in at once and release it slowly.
assert(glide:reach("free", 1) == 1)
glide:advance(13.06, 30, 0, 0.5)
assert(glide:reach("free", 0.4) == 0.4)
glide:advance(13.08, 30, 0, 0.5)
local free = glide:reach("free", 1)
assert(free > 0.4 and free < 0.5)

-- A view that is zoomed in close leaves the head again once the wall behind it is gone.
local Camera = require("engine.client.camera")
local realClock, now, free = clock, 0, 1
clock = {now = function() return now end}
local world = {height = function() return 0 end, trace = function() return free end, solids = function() end}
local function watch(camera, seconds)
    for _ = 1, seconds * 60 do
        now = now + 1 / 60
        camera:place(world, {x = 0, z = 0})
    end
    return camera.inside
end
for _, zoom in ipairs {2, 2.2, 2.35, 3.45, 5.5} do
    local camera = Camera.new()
    camera.zoom, free = zoom, 1
    assert(not watch(camera, 1), "The view starts in the head")
    free = 0.05
    assert(watch(camera, 1), "The wall does not push the view into the head")
    free = 1
    assert(not watch(camera, 3), "The view stays in the head")
end
clock = realClock
