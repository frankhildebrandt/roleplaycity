local shader = require("engine.client.shader")
window.open(640, 480, "Postprocess test", true)
window.limit(0)
local renderer = Renderer.new(256, shader)
local chart = Geometry.new()

-- Equal angular stripe widths on two planes reveal depth-dependent blur.
local function stripes(depth, left)
    for i = 0, 23 do
        local color = i % 2 == 0 and 0xffffff or 0x121212
        chart:box((left + 0.02 * i) * depth, 1.3 + 0.16 * depth, -depth - 0.01,
                  0.02 * depth, 0.48 * depth, 0.02, color)
    end
end
stripes(2, -0.59)
stripes(8, 0.13)
chart:box(0, -0.05, -5, 15, 0.1, 15, 0xdcdcdc)
chart:box(0, 0.28, -4, 0.68, 0.56, 0.68, 0xc84444)
-- The 12 cm world near plane must clip the red marker and leave the green one.
chart:box(0, 1.3, -0.09, 0.005, 0.005, 0.002, 0xff0000)
chart:box(0, 1.3, -0.15, 0.006, 0.006, 0.002, 0x00ff00)
chart:upload()
renderer:atmosphere(0.9, 1, 0.25, 0, 0, 0, 0, 0)
-- Keep the regular shadow map empty so only screen-space hits can shadow the floor.
window.begin()
renderer:beginShadow(0, -4, 0.9, 1, 0.25, 16)
renderer:endShadow()
window.finish()

local file = (arg[3] or "build") .. "/postprocess-" .. tostring(clock.now()):gsub("%.", "") .. ".raw"
local width, height
local function frame(x, motion, blur, focus, rays, dt, pan, center)
    window.begin()
    if motion then renderer:beginEffects(motion, blur, focus, rays, dt or 1 / 60) end
    renderer:begin(x, 1.3, 0, x + (pan or 0), 1.3, -1, 60, 0x4888ba, 0xeecf8a, 0, 7000, center)
    renderer:draw(chart, 0, 0, 0, 0, 0, 0)
    renderer:finish()
    if motion then renderer:endEffects() end
    overlay.rect(6, 6, 12, 12, 0, 0xff00ff)
    width, height = window.renderSize()
    assert(window.screenshot(file))
    window.finish()
    local stream = assert(io.open(file, "rb"))
    local pixels = assert(stream:read("*a"))
    stream:close()
    assert(os.remove(file))
    assert(#pixels == 4 * width * height)
    local w, h = window.size()
    local hud = 4 * (math.floor(10 * height / h) * width + math.floor(10 * width / w)) + 1
    assert(pixels:sub(hud, hud + 2) == string.char(255, 0, 255), "HUD lost its logical position")
    return pixels
end

-- Compare the red channel in a normalized region of the physical framebuffer.
local function change(a, b, x0, x1, y0, y1)
    local total, count = 0, 0
    for y = math.floor(y0 * height), math.floor(y1 * height) do
        for x = math.floor(x0 * width), math.floor(x1 * width) do
            local i = 4 * (y * width + x) + 1
            total, count = total + math.abs(a:byte(i) - b:byte(i)), count + 1
        end
    end
    return total / count
end

local direct = frame(0)
local middle = 4 * (math.floor(height / 2) * width + math.floor(width / 2)) + 1
local red, green = direct:byte(middle, middle + 1)
assert(green > 2 * red, "Unexpected world near clip")
assert(frame(0, 1, 1, 2, 2) == direct, "Unconfigured renderer changed the world pass")
assert(renderer:effects(shader("post.fs")))
-- SDL GPU uses a single-sample depth texture and always keeps FXAA on.
local base = frame(0, 0, 0, 2, 0)
if window.backend then
    assert(change(base, direct, 0, 0.05, 0, 0.05) < 0.1, "FXAA changed a smooth background")
    assert(change(base, direct, 0.16, 0.38, 0.2, 0.5) > 0.1, "Expected filtered chart edges")
else
    assert(base == direct, "All effects off should use the original backbuffer")
end
local still = frame(0, 1, 0, 2, 0)
local function near(pixels) return change(still, pixels, 0.16, 0.38, 0.2, 0.5) end
local function far(pixels) return change(still, pixels, 0.62, 0.84, 0.2, 0.5) end
assert(near(frame(0, 1, 0, 2, 0)) < 0.05, "Stationary camera smeared the image")
window.begin()
assert(renderer:beginReflection(0))
renderer:begin(0.06, 1.3, 0, 0.06, 1.3, -1, 60, 0, 0, 0, 7000)
renderer:endReflection()
window.finish()
assert(near(frame(0, 1, 0, 2, 0)) < 0.05, "Reflection replaced the main camera history")
frame(-0.06, 1, 0, 2, 0)
local moving = frame(0, 1, 0, 2, 0)
assert(near(moving) > far(moving) + 1, "Translation should move the near plane faster")
frame(-0.06, 1, 0, 2, 0)
assert(near(frame(0, 1, 0, 2, 0, 1 / 25)) < near(moving), "Shutter ignored frame time")
frame(-0.06, 1, 0, 2, 0)
assert(near(frame(0, 1, 0, 2, 0, 0.25)) < 0.05, "Slow frame kept stale motion")
frame(3, 1, 0, 2, 0)
assert(near(frame(0, 1, 0, 2, 0)) < 0.05, "Camera cut kept stale motion")
frame(0, 1, 0, 2, 0, nil, 0.024)
local rotation = frame(0, 1, 0, 2, 0)
assert(near(rotation) > 1 and far(rotation) > 1, "Camera rotation must affect both charts")
frame(0, 1, 0, 2, 0, nil, 0.8)
assert(near(frame(0, 1, 0, 2, 0)) < 0.05, "Abrupt turn kept stale motion")
frame(0, 1, 0, 2, 0, nil, 0, window.size() * 0.515)
assert(near(frame(0, 1, 0, 2, 0)) > 1, "Off-axis projection was ignored")
frame(0.06, 1, 0, 2, 0)
frame(0.06, 0, 0, 2, 0)
assert(near(frame(0, 1, 0, 2, 0)) < 0.05, "Re-enabling motion reused an old camera")
frame(0.06, 1, 0, 2, 0)
window.begin()
renderer:studio(2, 1.3, 60, 320, 240)
renderer:finish()
window.finish()
assert(near(frame(0, 1, 0, 2, 0)) < 0.05, "Closing the studio reused an old camera")
local close, distant = frame(0, 0, 1, 2, 0), frame(0, 0, 1, 8, 0)
assert(near(close) < 0.05 and far(close) > 1, "Near focus did not preserve the front chart")
assert(far(distant) < 0.05 and near(distant) > 1, "Far focus did not preserve the rear chart")
for quality = 1, 3 do
    local shaded = frame(0, 0, 0, 2, quality)
    assert(change(still, shaded, 0.34, 0.46, 0.7, 0.86) > 0.1, "Missing contact shadow")
    assert(near(shaded) < 0.05 and far(shaded) < 0.05, "Flat surfaces shadowed themselves")
end
frame(0, 0.55, 0.45, 2, 2)
local all = frame(0.03, 0.55, 0.45, 2, 2)
assert(change(direct, all, 0, 0.05, 0, 0.05) < 0.1, "Postprocess changed the HUD or sky orientation")
assert(frame(0, 0, 0, 2, 0) == base, "Turning effects off did not restore the base image")
-- Collecting light develops the same picture, with and without the lens. The canvas keeps display values.
renderer:film({hdr = true})
local developed = frame(0, 0, 0, 2, 0)
if window.backend then
    assert(change(base, developed, 0, 0.99, 0, 0.99) < 0.6, "The film changed the tones of the scene")
    assert(change(still, frame(0, 0, 0, 2, 2), 0.34, 0.46, 0.7, 0.86) > 0.1, "The film lost its contact shadow")
    assert(far(frame(0, 0, 1, 2, 0)) > 1, "The film lost its focus blur")
end
-- A cone from above lights the air of the left half. Dry air and a surface in front of it show nothing.
renderer:film({hdr = true, shafts = true})
local function cone(haze, z)
    renderer:beam(-0.4, 3, z, 0, -1, 0, 4, 0.95, 0xffffff, 4, haze)
    return frame(0, 0, 0, 2, 0)
end
if window.backend then
    assert(change(developed, cone(1, -1.5), 0.3, 0.45, 0.3, 0.5) > 2, "The light cone is missing")
    assert(change(developed, cone(1, -1.5), 0.7, 0.9, 0.3, 0.5) < 0.01, "The light cone leaves its place")
end
assert(cone(0, -1.5) == developed, "Dry air must not show a light cone")
assert(frame(0, 0, 0, 2, 0) == developed, "A light cone must not outlive its frame")
renderer:film({hdr = true})
local neutral = {shadows = {0, 0, 0}, lights = {0, 0, 0}, saturation = 0, contrast = 0, exposure = 0}
local mood = {shadows = {0.04, 0, 0}, lights = {0.05, 0, 0}, saturation = 0.1, contrast = 0.1, exposure = 0.1}
renderer:grade(mood)
assert(frame(0, 0, 0, 2, 0) == developed, "A mood must not show while the grading is off")
renderer:film({hdr = true, grading = true})
if window.backend then assert(change(developed, frame(0, 0, 0, 2, 0), 0, 0.99, 0, 0.99) > 2, "The mood is missing") end
renderer:grade(neutral)
assert(change(developed, frame(0, 0, 0, 2, 0), 0, 0.99, 0, 0.99) < 0.01, "A neutral mood changed the picture")
-- The mood also decides how bright light spreads, even while the colours stay as they are.
renderer:film({hdr = true, bloom = true})
neutral.glow, neutral.threshold = 0, 0.2
renderer:grade(neutral)
local calm = frame(0, 0, 0, 2, 0)
neutral.glow = 0.5
renderer:grade(neutral)
if window.backend then assert(change(calm, frame(0, 0, 0, 2, 0), 0, 0.99, 0, 0.99) > 2, "The glow ignores its strength") end
neutral.threshold = 50
renderer:grade(neutral)
assert(change(calm, frame(0, 0, 0, 2, 0), 0, 0.99, 0, 0.99) < 0.1, "Light below the threshold spread")
renderer:film({hdr = true})
assert(change(direct, frame(0), 0, 0.99, 0, 0.99) < 0.01, "A scene without the lens must reach the canvas as display values")
renderer:film({})
assert(frame(0, 0, 0, 2, 0) == base, "The efficient renderer did not return to its own picture")
-- An intoxication alters a single frame. Without strength it leaves the picture alone, and the HUD never moves.
local seen = {roll = 0, double = 0, ripple = 0, phase = 0, fringe = 0, rim = 0, mist = 0, saturation = 0,
              red = 0, green = 0, blue = 0, zoom = 1}
local function altered(changes)
    local values = setmetatable(changes, {__index = seen})
    local picture = {}
    for name in pairs(seen) do picture[name] = values[name] end
    renderer:trance(picture)
    return frame(0, 0, 0, 2, 0)
end
assert(change(base, altered({}), 0, 0.99, 0, 0.99) < 0.6, "A trance without strength changed the picture")
for name, value in pairs({roll = 0.03, double = 0.012, ripple = 0.012, fringe = 0.03, rim = 0.4, mist = 0.15,
                          saturation = -0.8, red = 0.1, zoom = 0.9}) do
    assert(change(base, altered({[name] = value}), 0, 0.99, 0, 0.99) > 0.1, "Nothing to see of " .. name)
end
assert(frame(0, 0, 0, 2, 0) == base, "The trance outlived its frame")
renderer:film({hdr = true})
local before = width
window.resize(746, 510)
window.begin()
window.finish()
frame(0, 0.55, 0.45, 2, 1)
assert(width ~= before and not window.visible(), "Hidden resize failed")
print("PASS postprocess", width, height)
