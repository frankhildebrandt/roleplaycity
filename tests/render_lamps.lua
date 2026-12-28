local shader = require("engine.client.shader")

window.open(320, 200, "Lampen", true)
window.limit(0)
local renderer = Renderer.new(256, shader)

-- Every second lamp of the row stands in the open.
local function row(count)
    for i = 1, count do renderer:light(3 * i, 3, 0, 6, 0xffc882, 1, i % 2 == 0) end
end

local function car(frame)
    renderer:movingLight(0.2 * frame, 1, 4, 7, 0xffedcd, 1)
end

-- Count the lamps that ask for a depth cube while the lamps shine for some frames.
local function cubes(frames, submit)
    local count = 0
    for frame = 1, frames do
        window.begin()
        submit(frame)
        renderer:illuminate(0, 2, 0)
        local _, _, _, reach = renderer:beginLamp()
        if reach > 0 then
            renderer:endLamp()
            count = count + 1
        end
        window.finish()
    end
    return count
end

local function cost(submit)
    local frames, started = 200, clock.now()
    for frame = 1, frames do
        window.begin()
        submit(frame)
        renderer:illuminate(0, 2, 0)
        window.finish()
    end
    window.syncGPU()
    return (clock.now() - started) * 1000 / frames
end

assert(cubes(20, function() row(3) end) == 3, "A fixed lamp needs its cube once")
assert(cubes(20, function(frame) car(frame) row(5) end) == 2, "A moving lamp keeps the others waiting")
assert(cubes(200, function() row(400) end) == 139, "The nearest lamps must fill the atlas once")
assert(cubes(4, function() end) == 0, "Leaving the last lit area must clear all places")
assert(cubes(8, function(frame) if frame == 1 or frame >= 4 then row(1) end end) == 2,
       "Re-entering the same area must refresh its shadow")
print(("PASS lamps | 400 lamps %.3f ms, with a car %.3f ms per frame"):format(
    cost(function() row(400) end), cost(function(frame) car(frame) row(400) end)))
