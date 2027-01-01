local Walk = require("tests.camera_walk")
local _, view = Walk.world()

-- The largest move in one frame at 60 frames per second. The view used to jump by 0.3 to 3.35 m on most of these walks.
local limits = {flick = 0.38, door_high = 0.25, door_run = 0.6, aim = 0.7}
local usual, steady = 0.2, 0.05

-- Walk through the furnished flat. The view follows without a jump and the picture never reaches into a wall.
for _, route in ipairs(Walk.routes) do
    local walks = {Walk.measure(view, route, 60), Walk.measure(view, route, 30), Walk.measure(view, route, 120)}
    local wide = Walk.measure(view, route, 60, nil, 88)
    for i, walk in ipairs({walks[1], walks[2], walks[3], wide}) do
        assert(walk.obstructed == 0, ("%s %d: the picture is %s"):format(route.name, i, walk.reason or ""))
    end
    print(("camera %-14s largest move %.2f m, 30/s %.2f, 120/s %.2f, above 0.1 m %d, head %d, distance %.2f m"):format(
        route.name, walks[1].largest, walks[2].largest, walks[3].largest, walks[1].jumps, walks[1].heads, walks[1].distance))
    assert(walks[1].largest < (limits[route.name] or usual), route.name .. ": the view jumps")
    assert(walks[1].heads <= 2, route.name .. ": the view keeps slipping into the head")
end

-- A figure that stands still while the view rests against a wall must not make the picture tremble.
local still = Walk.measure(view, {name = "rest", at = {0, 0}, spin = 0, seconds = 3, pitch = 0.342}, 60)
assert(still.largest < steady, "The resting view trembles")
