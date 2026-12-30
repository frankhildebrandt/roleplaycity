-- A joint in a floor is thinner than a pixel after a few metres. It has to grow paler with the distance and never fall
-- apart into dots, with every kind of edge smoothing.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
window.open(900, 560, "Joint test", true)
window.limit(0)
if not window.backend then
    print("SKIP joints | the reference renderer leaves them out")
    return
end
local renderer = Renderer.new(1024, shader)
assert(renderer:effects(shader("post.fs")))

-- A long joint runs across the view at this distance, turned a little so that it crosses the rows of pixels.
local function floor(distance)
    local geometry = Geometry.new()
    geometry:box(0, -0.1, -40, 200, 0.2, 200, 0xc8c0b0)
    if distance then geometry:joint(0, 0.004, -distance, 60, 0.014, 0.7, 2) end
    geometry:upload()
    return geometry
end

local function shot(geometry)
    for i = 1, 8 do
        renderer:atmosphere(0.3, 0.8, 0.6, 0, 0, 0, 0, 0)
        window.begin()
        renderer:beginEffects(0, 0, 2, 0, 1 / 60)
        renderer:begin(0, 1.6, 0, 0, 1.3, -1, 50, 0x4888ba, 0xeecf8a, 0, 7000)
        renderer:draw(geometry, 0, 0, 0, 0, 0, 0)
        renderer:finish()
        renderer:endEffects()
        if i < 8 then window.finish() end
    end
    return Picture.take()
end

-- How much light the joint takes from each column of the picture, and the mean and spread of that.
local function shade(plain, drawn)
    local sums, total = {}, 0
    for x = math.floor(0.3 * plain.width), math.floor(0.7 * plain.width) do
        local sum = 0
        for y = math.floor(0.3 * plain.height), plain.height - 1 do
            local at = 4 * (y * plain.width + x) + 2
            sum = sum + plain.pixels:byte(at) - drawn.pixels:byte(at)
        end
        sums[#sums + 1], total = sum, total + sum
    end
    local mean, spread = total / #sums, 0
    for _, sum in ipairs(sums) do spread = spread + (sum - mean) ^ 2 end
    return mean, math.sqrt(spread / #sums) / math.max(mean, 0.001)
end

local empty = floor()
for _, smoothing in ipairs({0, 1, 3}) do
    renderer:antialias(smoothing)
    local plain, last = shot(empty), math.huge
    for _, distance in ipairs({2.5, 6, 12}) do
        local mean, spread = shade(plain, shot(floor(distance)))
        print(("joints with smoothing %d at %4.1f m take %5.1f per column, spread %.2f"):format(smoothing, distance, mean, spread))
        assert(mean > (distance < 3 and 60 or distance < 7 and 8 or 1), "The joint is missing")
        assert(mean < last, "The joint does not grow paler")
        assert(spread < 0.45, "The joint falls apart into dots")
        last = mean
    end
end
print("PASS joints")
