-- Light from the surroundings fades in a corner, and clouds move their shadows over open ground.
local shader = require("engine.client.shader")
window.open(480, 320, "Surroundings test", true)
window.limit(0)
local renderer = Renderer.new(256, shader)
local corner, field = Geometry.new(), Geometry.new()
corner:box(0, -0.05, -4, 12, 0.1, 12, 0xb4b4b4)
corner:box(0, 1.5, -6, 12, 3, 0.2, 0xb4b4b4)
corner:upload()
field:box(0, -0.5, 0, 2400, 1, 2400, 0xb4b4b4)
field:upload()

local file = (arg[3] or "build") .. "/surroundings-" .. tostring(clock.now()):gsub("%.", "") .. ".raw"
local width, height

local function shot(geometry, time, camera)
    window.begin()
    renderer:beginShadow(0, -4, 0.3, 1, 0.25, 16)
    renderer:endShadow()
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    renderer:begin(camera[1], camera[2], camera[3], camera[4], camera[5], camera[6], 60, 0x4888ba, 0xeecf8a, time, 7000)
    renderer:draw(geometry, 0, 0, 0, 0, 0, 0)
    renderer:finish()
    renderer:endEffects()
    width, height = window.renderSize()
    assert(window.screenshot(file))
    window.finish()
    local stream = assert(io.open(file, "rb"))
    local pixels = assert(stream:read("*a"))
    stream:close()
    assert(os.remove(file))
    return pixels
end

-- Mean green of a band across the middle of the picture, between two shares of its height.
local function brightness(pixels, top, bottom)
    local total, count = 0, 0
    for y = math.floor(top * height), math.floor(bottom * height) do
        for x = math.floor(0.4 * width), math.floor(0.6 * width) do
            total, count = total + pixels:byte(4 * (y * width + x) + 2), count + 1
        end
    end
    return total / count
end

local function difference(a, b)
    local total = 0
    for i = 2, #a, 4 do total = total + math.abs(a:byte(i) - b:byte(i)) end
    return total / (#a / 4)
end

assert(renderer:effects(shader("post.fs")))
if not window.backend then
    print("SKIP surroundings | the reference renderer develops no film")
    return
end

-- The camera looks at the foot of the wall, which lies in the middle of the picture.
local seat = {0, 1.6, -1, 0, 0, -5.9}
renderer:atmosphere(0.3, 1, 0.25, 0, 0, 0, 0, 0)
renderer:film({hdr = true})
local plain = shot(corner, 0, seat)
renderer:film({hdr = true, occlusion = true})
local deep = shot(corner, 0, seat)
local foot = brightness(plain, 0.49, 0.53) - brightness(deep, 0.49, 0.53)
local floor = brightness(plain, 0.85, 0.95) - brightness(deep, 0.85, 0.95)
print(("Corner darker by %.2f, open floor by %.2f"):format(foot, floor))
assert(foot > 3 and foot > 4 * math.abs(floor), "The corner keeps the light of an open place")
assert(math.abs(floor) < 1.5, "Open ground lost light")
assert(shot(corner, 0, seat) == deep, "The shadow of the surroundings is not steady")
renderer:film({occlusion = true})
local efficient = shot(corner, 0, seat)
renderer:film({})
assert(shot(corner, 0, seat) == efficient, "The efficient renderer has no light to take away")

-- Seen from high above, the shadows drift with the clouds. A closed sky has no single shadows.
local above = {0, 500, 0, 0, 0, -1}
local function sky(clouds, shadows, time)
    renderer:film({hdr = true, clouds = shadows})
    renderer:atmosphere(0.3, 1, 0.25, 0, clouds, 0, 0, 0)
    return shot(field, time, above)
end
local clear, shaded = sky(0.3, false, 0), sky(0.3, true, 0)
local drifted = sky(0.3, true, 60)
print(("Clouds change %.2f, a minute later %.2f"):format(difference(clear, shaded), difference(shaded, drifted)))
assert(brightness(shaded, 0.05, 0.95) <= brightness(clear, 0.05, 0.95), "A cloud must not add light")
assert(difference(clear, shaded) > 2, "The clouds cast no shadow")
assert(difference(shaded, drifted) > 1, "The shadows stand still")
assert(difference(sky(0.3, false, 0), sky(0.3, false, 60)) < 0.01, "The ground changed without clouds")
assert(difference(sky(1, false, 0), sky(1, true, 0)) < 0.01, "A closed sky cast single shadows")
print("PASS surroundings", width, height)
